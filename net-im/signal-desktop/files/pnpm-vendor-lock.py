#!/usr/bin/env python3
# Rewrite pnpm-lock.yaml so every registry dependency's resolution points at a
# local file:// tarball in DISTDIR, letting the vendored pnpm assemble
# node_modules from the individually-fetched SRC_URI distfiles offline:
#   pnpm install --frozen-lockfile --offline --node-linker=hoisted --ignore-scripts
# (no network, no self-hosted node_modules tarball).
#
# Signal's pnpm-workspace.yaml sets `lockfileIncludeTarballUrl: true`, so every
# package's inline `resolution` map ALREADY carries `tarball: https://.../x.tgz`
# (unlike zulip's integrity-only lock). So we REPLACE that tarball URL with a
# `file://<DISTDIR>/<distname>` one (rather than appending, which would create a
# duplicate `tarball:` key). If a resolution has integrity but no tarball, we
# append (keeps this generic across both lock styles).
#
# The distfile name produced here MUST match the SRC_URI generator
# (scripts/signal-desktop-pnpm.py, distname()) -- keep the two in sync.
#
# Usage: pnpm-vendor-lock.py <pnpm-lock.yaml> <distdir>
import os
import re
import sys


def distname(name, version):
    """(name, version) -> the SRC_URI distfile name (scope-prefixed basename)."""
    if name.startswith("@"):
        scope, unscoped = name[1:].split("/", 1)
        return f"{scope}-{unscoped}-{version}.tgz"
    return f"{name}-{version}.tgz"


def split_key(key):
    """`name@version` (name may be @scope/name) -> (name, version)."""
    at = key.rindex("@")
    return key[:at], key[at + 1:]


def pkg_header(line):
    """Return the bare package key if `line` is a `  <key>:` header, else None."""
    if not line.startswith("  ") or line[2] == " ":
        return None  # not exactly 2-space indent (deeper = a property line)
    body = line[2:]
    if not body.endswith(":"):
        return None
    key = body[:-1]
    if key.startswith("'") and key.endswith("'"):
        key = key[1:-1]
    return key


def main(lockfile, distdir):
    with open(lockfile) as f:
        lines = f.read().splitlines()

    try:
        start = lines.index("packages:")
    except ValueError:
        sys.exit(f"{lockfile}: no `packages:` section")

    missing = []
    rewritten = 0
    i = start + 1
    while i < len(lines):
        line = lines[i]
        if line and not line[0].isspace():
            break  # next top-level key -> end of packages:
        key = pkg_header(line)
        if key is None:
            i += 1
            continue
        # The resolution line is the first `    resolution: {...}` after the
        # header (pnpm emits it immediately following the key).
        j = i + 1
        while j < len(lines) and pkg_header(lines[j]) is None:
            res = lines[j].strip()
            if res.startswith("resolution: {") and res.endswith("}"):
                name, version = split_key(key)
                dn = distname(name, version)
                furl = "file://" + os.path.join(distdir, dn)
                if not os.path.exists(os.path.join(distdir, dn)):
                    missing.append(dn)
                else:
                    raw = lines[j].rstrip()
                    if re.search(r",?\s*tarball:\s*[^,}]+", raw):
                        # replace the existing tarball: URL in-place
                        lines[j] = re.sub(
                            r"tarball:\s*[^,}]+", f"tarball: {furl}", raw, count=1
                        )
                    else:
                        # integrity-only map: append a tarball: key
                        inner = raw[:-1].rstrip()  # drop trailing '}'
                        lines[j] = f"{inner}, tarball: {furl}}}"
                    rewritten += 1
                break
            j += 1
        i = j

    if missing:
        sys.exit(
            f"pnpm-vendor-lock: {len(missing)} tarball(s) absent from {distdir}, "
            f"first few: {sorted(set(missing))[:5]}"
        )

    with open(lockfile, "w") as f:
        f.write("\n".join(lines) + "\n")
    print(f"pnpm-vendor-lock: pointed {rewritten} resolutions at file://{distdir}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: pnpm-vendor-lock.py <pnpm-lock.yaml> <distdir>")
    main(sys.argv[1], sys.argv[2])
