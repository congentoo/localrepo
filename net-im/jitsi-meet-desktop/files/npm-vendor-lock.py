#!/usr/bin/env python3
# Rewrite package-lock.json so every npm-registry dependency resolves to a local
# file:// tarball in DISTDIR, letting `npm ci --offline` assemble node_modules
# from the individually-fetched SRC_URI distfiles (no network, no vendored
# node_modules tarball).
#
# The distfile name produced here MUST match the one the SRC_URI generator
# (scripts/jitsi-meet-desktop-npm.py, distname()) emits -- keep the two in sync.
#
# Usage: npm-vendor-lock.py <package-lock.json> <distdir>
import json
import os
import sys


def distname(url):
    """registry URL -> the SRC_URI distfile name (scope-prefixed basename)."""
    rest = url.split("registry.npmjs.org/", 1)[1]
    fullname, basename = rest.split("/-/", 1)  # basename = name-version.tgz
    if fullname.startswith("@"):
        scope = fullname[1:].split("/", 1)[0]
        return f"{scope}-{basename}"
    return basename


def main(lockfile, distdir):
    with open(lockfile) as f:
        lock = json.load(f)

    missing = []
    rewritten = 0
    for meta in lock.get("packages", {}).values():
        url = meta.get("resolved", "")
        if not url.startswith("http") or "registry.npmjs.org/" not in url:
            continue
        name = distname(url)
        path = os.path.join(distdir, name)
        if not os.path.exists(path):
            missing.append(name)
            continue
        meta["resolved"] = "file://" + path
        rewritten += 1

    if missing:
        sys.exit(
            f"npm-vendor-lock: {len(missing)} tarball(s) absent from {distdir}, "
            f"first few: {sorted(set(missing))[:5]}"
        )

    with open(lockfile, "w") as f:
        json.dump(lock, f)
    print(f"npm-vendor-lock: rewrote {rewritten} resolved entries to file://")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: npm-vendor-lock.py <package-lock.json> <distdir>")
    main(sys.argv[1], sys.argv[2])
