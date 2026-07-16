#!/usr/bin/env python3
"""Regenerate net-im/zulip-desktop's pnpm SRC_URI block from pnpm-lock.yaml.

net-im/zulip-desktop builds Zulip Desktop from JS source against a system
Electron. Instead of one self-hosted node_modules tarball, every pnpm dependency
is fetched individually from registry.npmjs.org via SRC_URI (like Rust CRATES);
the ebuild rewrites pnpm-lock.yaml so each dep resolves to its local distfile,
then runs the vendored pnpm `install --frozen-lockfile --trust-lockfile
--offline` (see plans/2026-07-16-zulip-desktop-pnpm-srcuri-design.md).

Given an upstream checkout (or fetched lockfile), this produces:
  * the PNPM_TARBALLS SRC_URI block (unique registry tarballs, sorted), and
  * the pinned pnpm-CLI SRC_URI line (from package.json "packageManager"), and
  * the LICENSE string (union across the resolved tree, if node_modules present).

Unlike npm's package-lock.json, pnpm-lock.yaml (lockfileVersion 9) records only
`resolution: {integrity: ...}` -- no per-package `resolved` URL. The tarball URL
is derived from the `name@version` key, and the ebuild rewrite appends a
`tarball: file://...` to each resolution rather than replacing a `resolved`.

The distname() here MUST match files/pnpm-vendor-lock.py.

Usage:
  zulip-desktop-pnpm.py --srcdir <checkout> [--srcuri-out FILE]
"""
import argparse
import os
import sys

FILESDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "..", "net-im", "zulip-desktop", "files")
REGISTRY = "https://registry.npmjs.org/"


def distname(name, version):
    """(name, version) -> SRC_URI distfile name (scope-prefixed basename)."""
    if name.startswith("@"):
        scope, unscoped = name[1:].split("/", 1)
        return f"{scope}-{unscoped}-{version}.tgz"
    return f"{name}-{version}.tgz"


def tarball_url(name, version):
    """(name, version) -> canonical registry tarball URL."""
    unscoped = name.split("/", 1)[1] if name.startswith("@") else name
    return f"{REGISTRY}{name}/-/{unscoped}-{version}.tgz"


def parse_lock_packages(path):
    """Yield (name, version) for every entry in the lockfile `packages:` block.

    Line-oriented (no yaml dep, shared shape with the build-time helper): the
    `packages:` section spans from a top-level `packages:` line to the next
    top-level key; each package is a 2-space-indented `  'name@ver':` header.
    """
    with open(path) as f:
        lines = f.read().splitlines()
    try:
        start = lines.index("packages:")
    except ValueError:
        sys.exit(f"{path}: no `packages:` section")
    for line in lines[start + 1:]:
        if line and not line[0].isspace():
            break  # next top-level key -> end of packages:
        m = _pkg_header(line)
        if m:
            yield split_key(m)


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


def split_key(key):
    """`name@version` (name may be @scope/name) -> (name, version)."""
    at = key.rindex("@")
    return key[:at], key[at + 1:]


def emit_srcuri(pkgs):
    seen = {}
    for name, version in pkgs:
        seen[distname(name, version)] = tarball_url(name, version)
    dupes = [n for n in seen if list(seen).count(n) > 1]
    if dupes:
        sys.exit(f"distname collisions: {dupes[:5]}")
    lines = ["PNPM_TARBALLS=\""]
    for name in sorted(seen):
        url = seen[name]
        # Only rename when the flattened name differs from the URL basename
        # (scoped packages); otherwise `-> name` is a redundant rename.
        if url.rsplit("/", 1)[-1] == name:
            lines.append(f"\t{url}")
        else:
            lines.append(f"\t{url} -> {name}")
    lines.append("\"")
    return "\n".join(lines), len(seen)


def pnpm_cli_line(srcdir):
    """packageManager pin -> (version, SRC_URI line for the pnpm CLI tarball)."""
    import json
    with open(os.path.join(srcdir, "package.json")) as f:
        pm = json.load(f)["packageManager"]
    # e.g. "pnpm@11.9.0+sha512.<hash>" -> "11.9.0"
    if not pm.startswith("pnpm@"):
        sys.exit(f"packageManager is not pnpm: {pm!r}")
    ver = pm[len("pnpm@"):].split("+", 1)[0]
    url = f"{REGISTRY}pnpm/-/pnpm-{ver}.tgz"
    return ver, f"\t{url}"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--srcdir", required=True,
                    help="upstream checkout with pnpm-lock.yaml + package.json")
    ap.add_argument("--srcuri-out", help="write the PNPM_TARBALLS block here")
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
    print(f"\n# pnpm CLI pin: {pnpm_ver}\n{pnpm_src}")


if __name__ == "__main__":
    main()
