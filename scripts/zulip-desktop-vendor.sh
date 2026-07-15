#!/bin/bash
# Regenerate the vendored node_modules distfile for net-im/zulip-desktop and
# (optionally) publish it as a GitHub release asset.
#
# net-im/zulip-desktop builds from JS source against a system Electron, with all
# pnpm dependencies vendored as one offline-ready node_modules tarball. That
# tarball is our own artifact (RESTRICT=mirror); this script reproduces it
# deterministically for a new upstream version so the checksum is stable given a
# fixed pnpm-lock.yaml.
#
# What it does:
#   1. Clone zulip-desktop at tag v<version>.
#   2. pnpm install --frozen-lockfile --node-linker=hoisted --ignore-scripts
#      (flat, offline-ready node_modules; no postinstall, no Electron download).
#   3. Pack node_modules into a deterministic ${P}-node_modules.tar.xz.
#   4. With --upload: create/refresh the GitHub release and upload the tarball.
#
# The pnpm version is read from the checkout's package.json "packageManager"
# field, so a version bump that changes pnpm is handled automatically.
#
# After this script, finish the ebuild the usual way (see the package CLAUDE.md /
# plans/2026-07-15-zulip-desktop-from-source.md):
#   DISTDIR=<workdir>/dist ebuild net-im/zulip-desktop/zulip-desktop-<ver>.ebuild manifest
#   cd localrepo && pkgdev manifest --if-modified net-im/zulip-desktop
#   gemato create -p ebuild -c 100000000 -f -s -k 0xE27325A392D70FFB .
#
# Usage:
#   localrepo/scripts/zulip-desktop-vendor.sh <version> [--upload] [WORKDIR]
# e.g.
#   localrepo/scripts/zulip-desktop-vendor.sh 5.12.4            # build only
#   localrepo/scripts/zulip-desktop-vendor.sh 5.12.4 --upload   # build + publish

set -euo pipefail

PN=zulip-desktop
DIST_REPO=congentoo/zulip-desktop-dist
UPSTREAM=https://github.com/zulip/zulip-desktop.git

UPLOAD=0
POSITIONAL=()
for arg in "$@"; do
    case "$arg" in
        --upload) UPLOAD=1 ;;
        *) POSITIONAL+=("$arg") ;;
    esac
done

PV="${POSITIONAL[0]:-}"
WORKDIR="${POSITIONAL[1]:-$HOME/src/zulip-build}"
if [[ -z "$PV" ]]; then
    echo "FAIL: version required. Usage: $0 <version> [--upload] [WORKDIR]" >&2
    exit 1
fi

P="${PN}-${PV}"
SRCDIR="$WORKDIR/zulip-desktop"
TARBALL="$WORKDIR/${P}-node_modules.tar.xz"

mkdir -p "$WORKDIR"

# 1. Clean clone of the exact tag.
rm -rf "$SRCDIR"
git clone --depth 1 --branch "v${PV}" "$UPSTREAM" "$SRCDIR"
cd "$SRCDIR"

# 2. Offline-ready install with the pnpm the project pins.
PNPM_SPEC="$(node -e 'process.stdout.write(require("./package.json").packageManager.split("+")[0])')"
echo ">>> Installing deps with $PNPM_SPEC (frozen, hoisted, no scripts)"
corepack "$PNPM_SPEC" install --frozen-lockfile --node-linker=hoisted --ignore-scripts

# 3. Deterministic tarball (stable checksum given a fixed pnpm-lock.yaml).
echo ">>> Packing $TARBALL"
tar --sort=name --mtime='@0' --owner=0 --group=0 --numeric-owner \
    -cf - node_modules | xz -T0 -6 >"$TARBALL"
ls -lh "$TARBALL"
sha512sum "$TARBALL"

# 3b. Audit the vendored licenses and emit the Gentoo LICENSE string. Flattens
#     SPDX OR/AND expressions to atomic tokens, maps them to Gentoo license
#     names, and warns on any token not seen before (map it, then re-run).
echo ">>> License scan (paste into the ebuild's LICENSE)"
GENTOO_LICENSES="${GENTOO_LICENSES:-/var/db/repos/gentoo/licenses}" \
node <<'NODE'
const fs = require("fs"), path = require("path");
// SPDX -> Gentoo license-file name (identity unless listed here).
const MAP = {
  "BSD-3-Clause": "BSD", "BSD-2-Clause": "BSD-2",
  "WTFPL": "WTFPL-2", "Python-2.0": "PSF-2.4",
};
const licDir = process.env.GENTOO_LICENSES;
const spdx = new Set();
const readLic = (pj) => {
  if (typeof pj.license === "string") return [pj.license];
  if (pj.license && pj.license.type) return [pj.license.type];
  if (Array.isArray(pj.licenses)) return pj.licenses.map((l) => l.type || l).filter(Boolean);
  return [];
};
const walk = (dir) => {
  let ents; try { ents = fs.readdirSync(dir, { withFileTypes: true }); } catch { return; }
  for (const e of ents) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) {
      const pj = path.join(p, "package.json");
      if (fs.existsSync(pj)) { try { readLic(JSON.parse(fs.readFileSync(pj, "utf8"))).forEach((l) => spdx.add(l)); } catch {} }
      walk(p);
    }
  }
};
walk("node_modules");
// Flatten "(A OR B)", "A AND B" -> atomic tokens.
const atoms = new Set();
for (const expr of spdx)
  for (const t of expr.replace(/[()]/g, " ").split(/\s+(?:OR|AND)\s+|\s+/i))
    if (t && t !== "OR" && t !== "AND") atoms.add(t);
const gentoo = new Set(), unmapped = [];
for (const a of atoms) {
  const g = MAP[a] || a;
  if (licDir && !fs.existsSync(path.join(licDir, g))) unmapped.push(`${a} -> ${g}`);
  gentoo.add(g);
}
console.log('LICENSE="' + [...gentoo].sort().join(" ") + '"');
if (unmapped.length) {
  console.error("WARN: no Gentoo license file for: " + unmapped.join(", "));
  console.error("      add a SPDX->Gentoo mapping in this script and re-run.");
}
NODE

# 4. Optionally publish as a release asset.
if [[ "$UPLOAD" == 1 ]]; then
    if ! gh repo view "$DIST_REPO" >/dev/null 2>&1; then
        echo ">>> Creating $DIST_REPO"
        gh repo create "$DIST_REPO" --public \
            --description "Distfiles for net-im/zulip-desktop (vendored node_modules)"
    fi
    if ! gh release view "v${PV}" --repo "$DIST_REPO" >/dev/null 2>&1; then
        echo ">>> Creating release v${PV}"
        gh release create "v${PV}" --repo "$DIST_REPO" \
            --title "v${PV}" \
            --notes "Vendored node_modules for zulip-desktop ${PV}. Generated by scripts/${0##*/}."
    fi
    echo ">>> Uploading tarball to $DIST_REPO v${PV}"
    gh release upload "v${PV}" "$TARBALL" --repo "$DIST_REPO" --clobber
fi

echo ">>> Done. Distfile: $TARBALL"
echo "    SRC_URI: https://github.com/${DIST_REPO}/releases/download/v${PV}/${P}-node_modules.tar.xz"
