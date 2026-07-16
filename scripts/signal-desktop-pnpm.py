#!/usr/bin/env python3
"""Regenerate net-im/signal-desktop's pnpm SRC_URI blocks from pnpm-lock.yaml.

net-im/signal-desktop builds Signal Desktop from source against a system
Electron. Instead of one self-hosted node_modules tarball, every pnpm dependency
is fetched individually from registry.npmjs.org via SRC_URI (like Rust CRATES);
the ebuild rewrites pnpm-lock.yaml so each dep resolves to its local distfile,
then runs the vendored pnpm `install --frozen-lockfile --offline --ignore-scripts`
(see plans/2026-07-16-signal-desktop-from-source-design.md).

Signal's pnpm-workspace.yaml sets `lockfileIncludeTarballUrl: true`, so each
package's `resolution` map already carries the canonical `tarball:` URL -- we
read those directly (all registry.npmjs.org for v8.19.0; the generator asserts
it). The build-time helper (files/pnpm-vendor-lock.py) REPLACES that URL with a
`file://` one; the distname() below MUST match that helper.

Given an upstream checkout (or fetched lockfile), this produces:
  * the PNPM_TARBALLS SRC_URI block (unique registry tarballs, sorted),
  * the pinned pnpm-CLI SRC_URI line (from package.json "packageManager"), and
  * the ringrtc prebuilt SRC_URI line + RINGRTC_PV (the one native module whose
    prebuilt is NOT inside its npm tarball -- ringrtc's install script downloads
    it; under our offline --ignore-scripts build we carry it as its own distfile
    and place it in src_prepare).

Usage:
  signal-desktop-pnpm.py --srcdir <checkout> [--srcuri-out FILE]
"""
import argparse
import json
import os
import re
import sys
import urllib.request

FILESDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "..", "net-im", "signal-desktop", "files")
REGISTRY = "https://registry.npmjs.org/"
RINGRTC_NPM = "@signalapp/ringrtc"


def distname(name, version):
    """(name, version) -> SRC_URI distfile name (scope-prefixed basename)."""
    if name.startswith("@"):
        scope, unscoped = name[1:].split("/", 1)
        return f"{scope}-{unscoped}-{version}.tgz"
    return f"{name}-{version}.tgz"


def split_key(key):
    """`name@version` (name may be @scope/name) -> (name, version)."""
    at = key.rindex("@")
    return key[:at], key[at + 1:]


def _pkg_header(line):
    """Return the bare package key if `line` is a `  <key>:` header, else None."""
    if not line.startswith("  ") or line[2] == " ":
        return None  # not exactly 2-space indent (deeper = a property)
    body = line[2:]
    if not body.endswith(":"):
        return None
    key = body[:-1]
    if key.startswith("'") and key.endswith("'"):
        key = key[1:-1]
    return key


def parse_lock_packages(path):
    """Yield (name, version, tarball_url) for every entry in `packages:`.

    Line-oriented (no yaml dep, shared shape with the build-time helper). Reads
    the inline `tarball:` URL from each package's `resolution` map (Signal's lock
    carries it thanks to lockfileIncludeTarballUrl). Dies if a package has no
    tarball URL (would need reconstruction / be a non-registry dep the offline
    build can't satisfy from a plain distfile).
    """
    with open(path) as f:
        lines = f.read().splitlines()
    try:
        start = lines.index("packages:")
    except ValueError:
        sys.exit(f"{path}: no `packages:` section")

    i = start + 1
    while i < len(lines):
        line = lines[i]
        if line and not line[0].isspace():
            break  # next top-level key -> end of packages:
        key = _pkg_header(line)
        if key is None:
            i += 1
            continue
        name, version = split_key(key)
        # resolution line immediately follows the header
        url = None
        j = i + 1
        while j < len(lines) and _pkg_header(lines[j]) is None:
            res = lines[j].strip()
            if res.startswith("resolution: {"):
                m = re.search(r"tarball:\s*([^,}]+)", res)
                if m:
                    url = m.group(1).strip()
                break
            j += 1
        if url is None:
            sys.exit(f"{key}: resolution has no tarball URL "
                     f"(non-registry dep or lockfileIncludeTarballUrl off?)")
        yield name, version, url
        i = j


def emit_srcuri(pkgs):
    """(name, version, url) tuples -> (PNPM_TARBALLS block string, count)."""
    seen = {}  # distname -> url
    for name, version, url in pkgs:
        dn = distname(name, version)
        if dn in seen and seen[dn] != url:
            sys.exit(f"distname collision: {dn} <- {seen[dn]} and {url}")
        seen[dn] = url
    lines = ["PNPM_TARBALLS=\""]
    for dn in sorted(seen):
        url = seen[dn]
        # Only rename when the flattened distname differs from the URL basename
        # (scoped packages); otherwise `-> name` is a redundant rename.
        if url.rsplit("/", 1)[-1] == dn:
            lines.append(f"\t{url}")
        else:
            lines.append(f"\t{url} -> {dn}")
    lines.append("\"")
    return "\n".join(lines), len(seen)


def pnpm_cli_line(srcdir):
    """packageManager pin -> (version, SRC_URI line for the pnpm CLI tarball)."""
    with open(os.path.join(srcdir, "package.json")) as f:
        pm = json.load(f)["packageManager"]
    # e.g. "pnpm@11.5.2" or "pnpm@11.9.0+sha512.<hash>" -> "11.5.2"
    if not pm.startswith("pnpm@"):
        sys.exit(f"packageManager is not pnpm: {pm!r}")
    ver = pm[len("pnpm@"):].split("+", 1)[0]
    url = f"{REGISTRY}pnpm/-/pnpm-{ver}.tgz"
    # URL basename already equals pnpm-<ver>.tgz -> no rename (RedundantUriRename).
    return ver, f"\t{url}"


def ringrtc_line(srcdir):
    """ringrtc version pinned in package.json -> (version, SRC_URI line, sha256).

    The prebuilt native lib is NOT in the ringrtc npm tarball; ringrtc's
    fetch-prebuild.js downloads it from config.prebuildUrl (sha =
    config.prebuildChecksum). We surface it as its own SRC_URI distfile so the
    offline --ignore-scripts build can place it in src_prepare.
    """
    with open(os.path.join(srcdir, "package.json")) as f:
        deps = json.load(f)
    merged = {**deps.get("dependencies", {}), **deps.get("devDependencies", {})}
    ver = merged.get(RINGRTC_NPM)
    if not ver:
        sys.exit(f"{RINGRTC_NPM} not found in package.json dependencies")
    ver = ver.lstrip("^~")
    with urllib.request.urlopen(f"{REGISTRY}{RINGRTC_NPM}", timeout=60) as r:
        meta = json.load(r)
    cfg = meta["versions"][ver]["config"]
    prebuild_url = cfg["prebuildUrl"].replace("${npm_package_version}", ver)
    sha256 = cfg["prebuildChecksum"]
    dn = f"signal-ringrtc-desktop-{ver}.tar.gz"
    return ver, f"\t{prebuild_url} -> {dn}", sha256


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--srcdir", required=True,
                    help="upstream checkout with pnpm-lock.yaml + package.json")
    ap.add_argument("--srcuri-out", help="write the PNPM_TARBALLS block here")
    ap.add_argument("--no-ringrtc", action="store_true",
                    help="skip the ringrtc registry lookup (offline)")
    args = ap.parse_args()

    lock = os.path.join(args.srcdir, "pnpm-lock.yaml")
    pkgs = list(parse_lock_packages(lock))
    if not pkgs:
        sys.exit(f"{lock}: parsed 0 packages -- format changed?")

    block, n = emit_srcuri(pkgs)
    pnpm_ver, pnpm_src = pnpm_cli_line(args.srcdir)

    if args.srcuri_out:
        with open(args.srcuri_out, "w") as f:
            f.write(block + "\n")
        print(f"wrote PNPM_TARBALLS block ({n} tarballs) to {args.srcuri_out}")
    else:
        print(block)
    print(f"\n# PNPM_PV: {pnpm_ver}\n{pnpm_src}")
    if not args.no_ringrtc:
        rr_ver, rr_src, rr_sha = ringrtc_line(args.srcdir)
        print(f"\n# RINGRTC_PV: {rr_ver}  (sha256 {rr_sha})\n{rr_src}")


if __name__ == "__main__":
    main()
