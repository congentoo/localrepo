#!/usr/bin/env python3
"""Generate the BUN_TARBALLS SRC_URI block for mail-client/meru from bun.lock.

Every npm dependency becomes an individual registry distfile, so portage fetches
the whole dependency set and the build runs offline -- the same shape as the
jitsi/zulip/signal packages, over a bun lockfile instead of npm/pnpm.

distname() and is_wanted() MUST stay identical to the build-time helper in
mail-client/meru/files/bun-vendor-lock.py. Change one, change both.

Usage:
    meru-bun.py <path-to-upstream-checkout> --srcuri-out <file>
"""

import argparse
import json
import re
import sys
from pathlib import Path

REGISTRY = "https://registry.npmjs.org/"

# We key ~amd64 only. Native binding packages ship one tarball per platform;
# pulling the darwin/win32/arm/musl-arch set would add hundreds of unused MB to
# SRC_URI. Entries with no os/cpu constraint are portable and always kept.
TARGET_OS = "linux"
TARGET_CPU = "x64"


def load_lock(checkout):
    """Parse bun.lock (JSONC: trailing commas are legal, comments are not used)."""
    text = (Path(checkout) / "bun.lock").read_text()
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", text))


def is_wanted(meta):
    """True if this package's os/cpu constraints admit linux-x64.

    bun.lock stores os/cpu as plain strings ("linux", "x64", "none"), not lists.
    Absent means unconstrained. Both linux-x64-gnu and linux-x64-musl bindings
    are kept: filtering by name suffix would be guesswork, and the musl copies
    are a couple of MB.
    """
    if not isinstance(meta, dict):
        return True

    package_os = meta.get("os")
    if package_os is not None and package_os != TARGET_OS:
        return False

    package_cpu = meta.get("cpu")
    if package_cpu is not None and package_cpu != TARGET_CPU:
        return False

    return True


def parse_entry(entry):
    """bun.lock `packages` value -> (package_id, meta, integrity, kind).

    Three shapes exist, and they put `meta` at different indices -- reading a
    fixed index silently mis-parses the odd one out:

        registry  [id, registry, meta, integrity]        meta at 2
        git       [id, meta, resolved_dir, integrity]    meta at 1
        workspace [id]                                   no meta

    Anything else is a lockfile format change; raise rather than guess.
    """
    if len(entry) == 1:
        return entry[0], {}, None, "workspace"

    if len(entry) == 4:
        if isinstance(entry[1], dict):
            return entry[0], entry[1], entry[3], "git"

        if isinstance(entry[2], dict):
            return entry[0], entry[2], entry[3], "registry"

    raise SystemExit(
        f"unrecognized bun.lock entry shape for {entry[0]!r}: "
        f"{[type(field).__name__ for field in entry]}"
    )


def split_id(package_id):
    """'@babel/core@7.29.0' -> ('@babel/core', '7.29.0')."""
    name, _, version = package_id.rpartition("@")
    if not name or not version:
        raise ValueError(f"unparsable package id: {package_id!r}")

    return name, version


def distname(name, version):
    """(name, version) -> SRC_URI distfile name (scope-prefixed basename).

    Matches the convention used by zulip-desktop-pnpm.py.
    """
    if name.startswith("@"):
        scope, unscoped = name[1:].split("/", 1)
        return f"{scope}-{unscoped}-{version}.tgz"

    return f"{name}-{version}.tgz"


def tarball_url(name, version):
    """(name, version) -> canonical registry tarball URL."""
    unscoped = name.split("/", 1)[1] if name.startswith("@") else name

    return f"{REGISTRY}{name}/-/{unscoped}-{version}.tgz"


def registry_packages(lock):
    """Yield (name, version) once per distinct registry package in the lockfile.

    Workspace entries live in the source tree, and git entries have no registry
    tarball at all, so neither reaches SRC_URI. The same name@version can appear
    under several node_modules paths; dedupe here so SRC_URI lists each tarball
    once.
    """
    seen = set()

    for entry in lock["packages"].values():
        package_id, meta, _integrity, kind = parse_entry(entry)

        if kind != "registry":
            continue

        if not is_wanted(meta):
            continue

        name, version = split_id(package_id)

        if (name, version) in seen:
            continue

        seen.add((name, version))

        yield name, version


def git_packages(lock):
    """Yield the package ids of git/github dependencies.

    These cannot become distfiles: the registry has no tarball for them, and the
    lockfile's integrity hash covers bun's own pack of the checkout, so a GitHub
    archive would not match it. They are therefore left out of node_modules
    entirely. That is fine only while nothing the build actually runs imports
    them -- as of 3.56.3 the sole entry is @electron/node-gyp, pulled in by
    electron-builder's Windows packaging path, which we never invoke. If a bump
    adds one that matters, the build fails loudly on a missing module.
    """
    for entry in lock["packages"].values():
        package_id, _meta, _integrity, kind = parse_entry(entry)

        if kind == "git":
            yield package_id


def build_srcuri(lock):
    """Render the tab-indented BUN_TARBALLS body, sorted for a stable diff.

    The `-> name` rename is emitted only when the distfile name differs from the
    URL's own basename, which in practice means scoped packages (@babel/core ->
    babel-core-<ver>.tgz). Renaming an unscoped tarball to the name it already
    has is what pkgcheck flags as RedundantUriRename.
    """
    packages = sorted(registry_packages(lock))

    names = {}
    for name, version in packages:
        dist = distname(name, version)
        if dist in names:
            raise SystemExit(
                f"distfile name collision: {dist} claimed by "
                f"{names[dist]} and {name}@{version}"
            )
        names[dist] = f"{name}@{version}"

    lines = []
    renamed = 0
    for name, version in packages:
        url = tarball_url(name, version)
        dist = distname(name, version)

        lines.append(f"\t{url}")

        if dist != url.rsplit("/", 1)[1]:
            lines.append(f"\t\t-> {dist}")
            renamed += 1

    return "\n".join(lines), len(packages), renamed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", help="upstream meru checkout containing bun.lock")
    parser.add_argument(
        "--srcuri-out",
        required=True,
        help="write the BUN_TARBALLS body here",
    )
    args = parser.parse_args()

    lock = load_lock(args.checkout)

    if lock.get("lockfileVersion") != 1:
        print(
            f"warning: unexpected lockfileVersion {lock.get('lockfileVersion')} "
            "(expected 1) -- verify the entry format before trusting this output",
            file=sys.stderr,
        )

    body, count, renamed = build_srcuri(lock)

    Path(args.srcuri_out).write_text(body + "\n")

    print(
        f"wrote {count} tarball entries to {args.srcuri_out} "
        f"({renamed} scoped, needing a -> rename)"
    )

    patched = lock.get("patchedDependencies") or {}
    print(f"patchedDependencies ({len(patched)}): {', '.join(sorted(patched))}")

    git = sorted(git_packages(lock))
    if git:
        print(
            f"skipped {len(git)} git dependencies (no registry tarball): "
            f"{', '.join(git)}\n"
            "  -> confirm nothing the build runs imports these; "
            "see git_packages() for why they are dropped",
            file=sys.stderr,
        )


if __name__ == "__main__":
    main()
