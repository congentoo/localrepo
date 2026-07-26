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
  * the pinned pnpm-CLI SRC_URI line (from package.json "packageManager"),
  * the ringrtc prebuilt SRC_URI line + RINGRTC_PV (the one native module whose
    prebuilt is NOT inside its npm tarball -- ringrtc's install script downloads
    it; under our offline --ignore-scripts build we carry it as its own distfile
    and place it in src_prepare), and
  * (optional) the merged CRATES/GIT_CRATES block for the native-from-source USE
    flags -- pass --libsignal-src / --sqlcipher-src pointing at those upstream
    checkouts and it runs pycargoebuild on each, unioning the crate sets the two
    flags share. Regenerates deterministically what was once hand-transcribed.

Usage:
  signal-desktop-pnpm.py --srcdir <checkout> [--srcuri-out FILE]
  signal-desktop-pnpm.py --srcdir <checkout> \\
      --libsignal-src <libsignal-checkout> --sqlcipher-src <node-sqlcipher-checkout> \\
      --native-crates-out crates.txt
"""
import argparse
import contextlib
import json
import os
import re
import subprocess
import sys
import tempfile
import urllib.request

FILESDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "..", "net-im", "signal-desktop", "files")
REGISTRY = "https://registry.npmjs.org/"
SYSTEM_DISTDIR = "/var/cache/distfiles"
RINGRTC_NPM = "@signalapp/ringrtc"

# The optional native-from-source USE flags (sqlcipher-source, libsignal-source)
# build these @signalapp modules from upstream Rust instead of the prebuilt .node
# shipped in their npm tarball. The ebuild vendors ONE combined CRATES/GIT_CRATES
# set -- both flags share ${CARGO_CRATE_URIS} -- so this regenerates the union of
# both, deterministically, instead of hand-transcribing pycargoebuild output on
# every bump (see plans/2026-07-17-signal-desktop-libsignal-source-recipe.md).
# name -> (npm package whose lock version pins the matching checkout tag,
#          Rust crate dir within that checkout to run pycargoebuild on)
NATIVE_SOURCES = {
    "libsignal": ("@signalapp/libsignal-client", "rust/bridge/node"),
    "sqlcipher": ("@signalapp/sqlcipher", "deps/extension"),
}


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


def seed_crate_distdir(path):
    """Prepare a writable DISTDIR for pycargoebuild's crate downloads.

    pycargoebuild fetches every crate (to read its license) into DISTDIR, which
    defaults to the root-owned system distdir -- unwritable for a normal user, so
    any crate the bump adds dies with "Permission denied". Point it at `path` and
    seed that with symlinks to the crates already cached system-wide, so a bump
    only downloads what is genuinely new. Same temp-DISTDIR dance the repo uses
    for `ebuild ... manifest`.
    """
    os.makedirs(path, exist_ok=True)
    if os.path.isdir(SYSTEM_DISTDIR):
        for entry in os.scandir(SYSTEM_DISTDIR):
            if entry.name.endswith(".crate"):
                link = os.path.join(path, entry.name)
                if not os.path.exists(link):
                    os.symlink(entry.path, link)
    return path


def run_pycargoebuild(cratedir, distdir):
    """Run pycargoebuild on a Rust crate dir, return the generated ebuild text.

    pycargoebuild reads the crate's Cargo.lock and emits the CRATES= / GIT_CRATES=
    blocks (fetching each crate to read its license -- an online step, same as the
    pnpm/ringrtc lookups). We only parse those two blocks back out; -o writes to a
    throwaway file we read and delete.

    The output path must NOT exist yet -- pycargoebuild (>=0.15) refuses to
    overwrite an existing file ("pass -f to overwrite it"), so this hands it a
    fresh name inside a temp *directory* rather than an mkstemp()-created file.
    """
    if not os.path.isdir(cratedir):
        sys.exit(f"crate dir not found: {cratedir}")
    with tempfile.TemporaryDirectory() as tmpdir:
        out = os.path.join(tmpdir, "generated.ebuild")
        try:
            subprocess.run(["pycargoebuild", "-d", distdir, "-o", out, cratedir],
                           check=True)
        except FileNotFoundError:
            sys.exit("pycargoebuild not found (emerge app-portage/pycargoebuild)")
        except subprocess.CalledProcessError as e:
            sys.exit(f"pycargoebuild failed on {cratedir}: exit {e.returncode}")
        with open(out) as f:
            return f.read()


def parse_crate_blocks(text):
    """pycargoebuild output text -> (set of `name@version`, {git_crate: spec})."""
    crates = set()
    m = re.search(r'^CRATES="\n(.*?)\n"', text, re.S | re.M)
    if m:
        crates = {ln.strip() for ln in m.group(1).splitlines() if ln.strip()}
    git = {}
    gm = re.search(r"declare -A GIT_CRATES=\(\n(.*?)\n\)", text, re.S)
    if gm:
        for ln in gm.group(1).splitlines():
            lm = re.match(r"\s*\[([^\]]+)\]='(.*)'\s*$", ln)
            if lm:
                git[lm.group(1)] = lm.group(2)
    return crates, git


def emit_native_crates(checkouts, distdir):
    """checkouts: {name: crate_dir}. Union CRATES and merge GIT_CRATES across all.

    Returns (block_string, n_crates, n_git). Dedups exact name@version (keeping
    differing versions of the same crate) and dies on a GIT_CRATES key that two
    sources pin to different specs.
    """
    all_crates = set()
    all_git = {}
    for name, cratedir in sorted(checkouts.items()):
        crates, git = parse_crate_blocks(run_pycargoebuild(cratedir, distdir))
        if not crates:
            sys.exit(f"{name}: pycargoebuild emitted no CRATES ({cratedir})")
        all_crates |= crates
        for key, spec in git.items():
            if all_git.get(key, spec) != spec:
                sys.exit(f"GIT_CRATES conflict for {key}: "
                         f"{all_git[key]} vs {spec}")
            all_git[key] = spec
    lines = ['CRATES="']
    lines += [f"\t{c}" for c in sorted(all_crates)]
    lines.append('"')
    lines.append("declare -A GIT_CRATES=(")
    lines += [f"\t[{k}]='{all_git[k]}'" for k in sorted(all_git)]
    lines.append(")")
    return "\n".join(lines), len(all_crates), len(all_git)


def native_lock_versions(pkgs):
    """Pull the npm versions of the native modules from the parsed lock packages,
    so the operator can confirm the provided checkouts match the ebuild's *_PV."""
    want = {npm: name for name, (npm, _) in NATIVE_SOURCES.items()}
    found = {}
    for name, version, _url in pkgs:
        if name in want:
            found[want[name]] = version
    return found


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--srcdir", required=True,
                    help="upstream checkout with pnpm-lock.yaml + package.json")
    ap.add_argument("--srcuri-out", help="write the PNPM_TARBALLS block here")
    ap.add_argument("--no-ringrtc", action="store_true",
                    help="skip the ringrtc registry lookup (offline)")
    ap.add_argument("--libsignal-src",
                    help="signalapp/libsignal checkout (regenerates the "
                         "USE=libsignal-source crates via pycargoebuild)")
    ap.add_argument("--sqlcipher-src",
                    help="signalapp/node-sqlcipher checkout (regenerates the "
                         "USE=sqlcipher-source crates via pycargoebuild)")
    ap.add_argument("--native-crates-out",
                    help="write the merged CRATES+GIT_CRATES block here")
    ap.add_argument("--crate-distdir",
                    help="writable DISTDIR for pycargoebuild's crate downloads "
                         "(default: a per-run temp dir, seeded with symlinks to "
                         f"the crates already cached in {SYSTEM_DISTDIR}). Pass a "
                         "persistent path to keep the downloads across re-runs.")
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

    # Regenerate the native-from-source crate union (sqlcipher-source +
    # libsignal-source share one CRATES/GIT_CRATES set). The lock versions below
    # are the *_PV the ebuild must carry -- confirm the provided checkouts sit on
    # those tags. BSSL_COMMIT (boring's google/boringssl pin) is not in the lock;
    # keep it in step with the recipe on a libsignal bump.
    checkouts = {}
    if args.libsignal_src:
        checkouts["libsignal"] = os.path.join(
            args.libsignal_src, NATIVE_SOURCES["libsignal"][1])
    if args.sqlcipher_src:
        checkouts["sqlcipher"] = os.path.join(
            args.sqlcipher_src, NATIVE_SOURCES["sqlcipher"][1])
    if checkouts:
        for name, ver in sorted(native_lock_versions(pkgs).items()):
            print(f"# lock pins {name}: {ver}")
        with contextlib.ExitStack() as stack:
            distdir = args.crate_distdir or stack.enter_context(
                tempfile.TemporaryDirectory(prefix="signal-crates-"))
            cblock, nc, ng = emit_native_crates(
                checkouts, seed_crate_distdir(distdir))
        if args.native_crates_out:
            with open(args.native_crates_out, "w") as f:
                f.write(cblock + "\n")
            print(f"wrote native CRATES+GIT_CRATES ({nc} crates, {ng} git-crates)"
                  f" to {args.native_crates_out}")
        else:
            print(f"\n{cblock}")


if __name__ == "__main__":
    main()
