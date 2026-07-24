#!/usr/bin/env python3
"""Materialize node_modules from bun.lock and the pre-fetched DISTDIR tarballs.

No package manager runs. bun.lock's `packages` keys already are node_modules
paths ("foo" -> node_modules/foo, "parent/foo" ->
node_modules/parent/node_modules/foo), so every entry is extracted straight into
its slot. Workspace entries are symlinked to the in-tree packages/ dir, and
patchedDependencies are applied afterwards.

Deliberately does not shell out to bun: bun's tarball-resolution and cache
layout are undocumented and move between releases, whereas "extract to a hoisted
tree" is a contract it cannot break.

distname() and is_wanted() MUST stay identical to scripts/meru-bun.py.
Change one, change both.

Usage:
    bun-vendor-lock.py <bun.lock> <distdir> [--root .]
"""

import argparse
import base64
import hashlib
import json
import os
import re
import subprocess
import tarfile
from pathlib import Path

TARGET_OS = "linux"
TARGET_CPU = "x64"


def load_lock(path):
    """Parse bun.lock (JSONC: trailing commas are legal)."""
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", Path(path).read_text()))


def is_wanted(meta):
    """True if this package's os/cpu constraints admit linux-x64.

    Must match scripts/meru-bun.py: an entry the generator filtered out has no
    distfile, so extracting it would die on a missing file.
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
    """(name, version) -> SRC_URI distfile name (scope-prefixed basename)."""
    if name.startswith("@"):
        scope, unscoped = name[1:].split("/", 1)
        return f"{scope}-{unscoped}-{version}.tgz"

    return f"{name}-{version}.tgz"


def key_to_path(key, root):
    """Lockfile key -> the node_modules directory it names.

    'foo'              -> <root>/node_modules/foo
    '@babel/core'      -> <root>/node_modules/@babel/core
    'parent/foo'       -> <root>/node_modules/parent/node_modules/foo
    'parent/@a/b'      -> <root>/node_modules/parent/node_modules/@a/b

    Scoped names occupy two slash-separated segments, so the key is walked
    left to right rather than naively split.
    """
    segments = key.split("/")
    names = []
    index = 0

    while index < len(segments):
        if segments[index].startswith("@"):
            if index + 1 >= len(segments):
                raise ValueError(f"dangling scope in lockfile key: {key!r}")

            names.append(f"{segments[index]}/{segments[index + 1]}")
            index += 2
        else:
            names.append(segments[index])
            index += 1

    path = Path(root)
    for name in names:
        path = path / "node_modules" / name

    return path


def verify_integrity(tarball, integrity):
    """Check a distfile against the lockfile's 'sha512-<base64>' string."""
    if not integrity.startswith("sha512-"):
        raise ValueError(f"unsupported integrity {integrity!r} for {tarball}")

    expected = base64.b64decode(integrity[len("sha512-") :])
    digest = hashlib.sha512(tarball.read_bytes()).digest()

    if digest != expected:
        raise SystemExit(f"integrity mismatch for {tarball}")


def extract(tarball, destination):
    """Extract an npm tarball, stripping its leading 'package/' component."""
    destination.mkdir(parents=True, exist_ok=True)

    with tarfile.open(tarball, "r:gz") as archive:
        members = []
        for member in archive.getmembers():
            parts = member.name.split("/", 1)
            if len(parts) != 2 or not parts[1]:
                continue

            if member.name.startswith("/") or ".." in member.name.split("/"):
                raise SystemExit(f"unsafe path {member.name!r} in {tarball}")

            member.name = parts[1]
            members.append(member)

        archive.extractall(destination, members=members)


def link_workspaces(lock, root):
    """Symlink each workspace package into node_modules under its real name.

    bun.lock lists workspaces both as `workspaces` (path -> manifest) and as
    1-tuple `packages` entries ("@meru/app@workspace:packages/app"). The tuple
    carries the mapping we need: package name -> in-tree directory.
    """
    linked = 0

    for entry in lock["packages"].values():
        package_id, _meta, _integrity, kind = parse_entry(entry)

        if kind != "workspace":
            continue

        name, _, location = package_id.partition("@workspace:")
        if not location:
            continue

        target = Path(root) / location
        if not target.is_dir():
            raise SystemExit(f"workspace {name} missing at {target}")

        link = key_to_path(name, root)
        link.parent.mkdir(parents=True, exist_ok=True)

        if link.is_symlink() or link.exists():
            continue

        link.symlink_to(os.path.relpath(target, link.parent))
        linked += 1

    return linked


def apply_patches(lock, root, installed):
    """Apply bun's patchedDependencies to every extracted copy of each package.

    A patched name@version can be materialized at more than one node_modules
    path; each copy needs the patch, exactly as bun would do at install time.
    """
    patched = lock.get("patchedDependencies") or {}
    applied = 0

    for package_id, patch_relative in sorted(patched.items()):
        name, version = split_id(package_id)
        # Absolute: patch runs with cwd set to each install directory, so a
        # root-relative path would be resolved against the wrong directory.
        patch = (Path(root) / patch_relative).resolve()

        if not patch.is_file():
            raise SystemExit(f"patch not found: {patch}")

        destinations = installed.get((name, version))
        if not destinations:
            raise SystemExit(
                f"patchedDependencies names {package_id}, "
                "which was not installed -- lockfile and patches disagree"
            )

        for destination in destinations:
            subprocess.run(
                ["patch", "-p1", "--no-backup-if-mismatch", "-i", str(patch)],
                cwd=destination,
                check=True,
            )
            applied += 1

    return applied


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("lockfile", help="path to bun.lock")
    parser.add_argument("distdir", help="DISTDIR holding the dependency tarballs")
    parser.add_argument("--root", default=".", help="source tree root (default: cwd)")
    args = parser.parse_args()

    lock = load_lock(args.lockfile)
    distdir = Path(args.distdir)
    root = Path(args.root)

    installed = {}
    extracted = 0
    skipped = 0
    git_skipped = []

    for key, entry in lock["packages"].items():
        package_id, meta, integrity, kind = parse_entry(entry)

        if kind == "workspace":
            continue

        # Git dependencies have no registry tarball, so meru-bun.py never put
        # one in SRC_URI and there is nothing to extract. Left absent on
        # purpose -- see git_packages() in scripts/meru-bun.py.
        if kind == "git":
            git_skipped.append(package_id)
            continue

        if not is_wanted(meta):
            skipped += 1
            continue

        name, version = split_id(package_id)
        tarball = distdir / distname(name, version)

        if not tarball.is_file():
            raise SystemExit(f"missing distfile {tarball} for {package_id}")

        verify_integrity(tarball, integrity)

        destination = key_to_path(key, root)
        extract(tarball, destination)

        installed.setdefault((name, version), []).append(destination)
        extracted += 1

    linked = link_workspaces(lock, root)
    applied = apply_patches(lock, root, installed)

    print(
        f"extracted {extracted} packages "
        f"(skipped {skipped} foreign-platform, {len(git_skipped)} git), "
        f"linked {linked} workspaces, applied {applied} patches"
    )

    if git_skipped:
        print(f"git dependencies left absent: {', '.join(sorted(git_skipped))}")


if __name__ == "__main__":
    main()
