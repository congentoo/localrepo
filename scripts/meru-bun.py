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

    Workspace entries are 1-tuples (["@meru/app@workspace:packages/app"]) and are
    skipped -- they live in the source tree, not the registry. The same
    name@version can appear under several node_modules paths; dedupe here so
    SRC_URI lists each tarball once.
    """
    seen = set()

    for entry in lock["packages"].values():
        if len(entry) < 4:
            continue

        package_id, _registry, meta, _integrity = entry[0], entry[1], entry[2], entry[3]

        if "@workspace:" in package_id or "@npm:" in package_id:
            continue

        if not is_wanted(meta):
            continue

        name, version = split_id(package_id)

        if (name, version) in seen:
            continue

        seen.add((name, version))

        yield name, version


def build_srcuri(lock):
    """Render the tab-indented BUN_TARBALLS body, sorted for a stable diff."""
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
    for name, version in packages:
        lines.append(f"\t{tarball_url(name, version)}")
        lines.append(f"\t\t-> {distname(name, version)}")

    return "\n".join(lines), len(packages)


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

    body, count = build_srcuri(lock)

    Path(args.srcuri_out).write_text(body + "\n")

    print(f"wrote {count} tarball entries to {args.srcuri_out}")

    patched = lock.get("patchedDependencies") or {}
    print(f"patchedDependencies ({len(patched)}): {', '.join(sorted(patched))}")


if __name__ == "__main__":
    main()
