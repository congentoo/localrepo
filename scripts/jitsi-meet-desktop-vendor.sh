#!/bin/bash
# Regenerate the vendored node_modules distfile for net-im/jitsi-meet-desktop and
# (optionally) publish it as a GitHub release asset.
#
# net-im/jitsi-meet-desktop builds from TypeScript/JS source against a system
# Electron, with all npm dependencies vendored as one offline-ready node_modules
# tarball. That tarball is our own artifact (RESTRICT=mirror); this script
# reproduces it deterministically for a new upstream version so the checksum is
# stable given a fixed package-lock.json.
#
# Upstream is jitsi/jitsi-meet-electron (npm name jitsi-meet-electron); the
# Gentoo package is net-im/jitsi-meet-desktop. The tarball is the FULL tree
# (dev + runtime): esbuild and its plugins are devDependencies and run the build
# IN the portage sandbox. The ebuild prunes devDependencies at install time and
# compiles the one native addon (@jitsi/robotjs) from source.
#
# What it does:
#   1. Clone jitsi-meet-electron at tag v<version>.
#   2. npm ci --ignore-scripts  (reproducible from package-lock.json; skips
#      patch-package and the robotjs node-gyp-build install script).
#   3. Apply patch-package (patches/electron-reload+1.5.0.patch) explicitly,
#      since --ignore-scripts skipped the postinstall.
#   4. Feasibility gate: node esbuild.js builds build/ fully offline.
#   5. Pack node_modules into a deterministic ${P}-node_modules.tar.xz.
#   6. License scan across the vendored tree -> the ebuild's LICENSE string.
#   7. With --upload: create/refresh the GitHub release and upload the tarball.
#
# After this script, finish the ebuild the usual way (see the package plan
# plans/2026-07-15-jitsi-meet-desktop-from-source.md):
#   DISTDIR=<workdir>/dist ebuild net-im/jitsi-meet-desktop/jitsi-meet-desktop-<ver>.ebuild manifest
#   cd localrepo && pkgdev manifest --if-modified net-im/jitsi-meet-desktop
#   gemato create -p ebuild -c 100000000 -f -s -k 0xE27325A392D70FFB .
#
# Usage:
#   localrepo/scripts/jitsi-meet-desktop-vendor.sh <version> [--upload] [WORKDIR]
# e.g.
#   localrepo/scripts/jitsi-meet-desktop-vendor.sh 2026.7.0            # build only
#   localrepo/scripts/jitsi-meet-desktop-vendor.sh 2026.7.0 --upload   # build + publish

set -euo pipefail

PN=jitsi-meet-desktop
UPSTREAM_PN=jitsi-meet-electron
DIST_REPO=congentoo/jitsi-meet-desktop-dist
UPSTREAM=https://github.com/jitsi/jitsi-meet-electron.git

UPLOAD=0
POSITIONAL=()
for arg in "$@"; do
    case "$arg" in
        --upload) UPLOAD=1 ;;
        *) POSITIONAL+=("$arg") ;;
    esac
done

PV="${POSITIONAL[0]:-}"
WORKDIR="${POSITIONAL[1]:-$HOME/src/jitsi-build}"
if [[ -z "$PV" ]]; then
    echo "FAIL: version required. Usage: $0 <version> [--upload] [WORKDIR]" >&2
    exit 1
fi

P="${PN}-${PV}"
SRCDIR="$WORKDIR/${UPSTREAM_PN}"
TARBALL="$WORKDIR/${P}-node_modules.tar.xz"

mkdir -p "$WORKDIR"

# 1. Clean clone of the exact tag.
rm -rf "$SRCDIR"
git clone --depth 1 --branch "v${PV}" "$UPSTREAM" "$SRCDIR"
cd "$SRCDIR"

# 2. Reproducible, offline-ready install. --ignore-scripts skips patch-package
#    (run in step 3) and robotjs's node-gyp-build install (the ebuild compiles
#    robotjs from source in the sandbox).
echo ">>> npm ci --ignore-scripts (full tree, reproducible from package-lock.json)"
npm ci --ignore-scripts --no-audit --no-fund

# 3. Apply the upstream patch-package patches (electron-reload+1.5.0.patch).
if [[ -d patches ]]; then
    echo ">>> Applying patch-package patches"
    node_modules/.bin/patch-package
fi

# 4. Feasibility gate: the esbuild build must succeed fully offline (this is what
#    the ebuild's src_compile runs). Not shipped; just proves the tree builds.
echo ">>> Feasibility gate: node esbuild.js"
node esbuild.js
test -f build/main.js -a -f build/index.html -a -f build/app.js \
    || { echo "FAIL: esbuild did not produce build/{main.js,index.html,app.js}" >&2; exit 1; }
echo ">>> Build OK; discarding build/ (the ebuild rebuilds it in-sandbox)"
rm -rf build

# 5. Deterministic tarball (stable checksum given a fixed package-lock.json).
echo ">>> Packing $TARBALL"
tar --sort=name --mtime='@0' --owner=0 --group=0 --numeric-owner \
    -cf - node_modules | xz -T0 -6 >"$TARBALL"
ls -lh "$TARBALL"
sha512sum "$TARBALL"

# 6. Audit the vendored licenses and emit the Gentoo LICENSE string. Flattens
#    SPDX OR/AND expressions to atomic tokens, maps them to Gentoo license
#    names, and warns on any token not seen before (map it, then re-run).
echo ">>> License scan (paste into the ebuild's LICENSE)"
GENTOO_LICENSES="${GENTOO_LICENSES:-/var/db/repos/gentoo/licenses}" \
node <<'NODE'
const fs = require("fs"), path = require("path");
// Whole-expression -> Gentoo license, checked BEFORE the atomic split. Needed
// for expressions a naive whitespace split would mangle: multi-word names
// ("Public Domain") and SPDX "X WITH <exception>" forms.
const EXPR_MAP = {
  "Public Domain": "public-domain",
  "Apache-2.0 WITH LLVM-exception": "Apache-2.0-with-LLVM-exceptions",
};
// Atomic SPDX token -> Gentoo license-file name (identity unless listed here).
const MAP = {
  "BSD-3-Clause": "BSD", "BSD-2-Clause": "BSD-2",
  "WTFPL": "WTFPL-2", "Python-2.0": "PSF-2.4",
  "Apache 2.0": "Apache-2.0", "(MIT OR CC0-1.0)": "MIT",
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
// Whole-expression matches first; only unrecognised exprs fall through to the
// atomic split of "(A OR B)", "A AND B" forms.
const atoms = new Set();
for (const expr of spdx) {
  const e = expr.trim();
  if (EXPR_MAP[e]) { atoms.add(EXPR_MAP[e]); continue; }
  for (const t of e.replace(/[()]/g, " ").split(/\s+(?:OR|AND)\s+|\s+/i))
    if (t && t !== "OR" && t !== "AND") atoms.add(t);
}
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

# 7. Optionally publish as a release asset.
if [[ "$UPLOAD" == 1 ]]; then
    if ! gh repo view "$DIST_REPO" >/dev/null 2>&1; then
        echo ">>> Creating $DIST_REPO"
        gh repo create "$DIST_REPO" --public \
            --description "Distfiles for net-im/jitsi-meet-desktop (vendored node_modules)"
    fi
    if ! gh release view "v${PV}" --repo "$DIST_REPO" >/dev/null 2>&1; then
        echo ">>> Creating release v${PV}"
        gh release create "v${PV}" --repo "$DIST_REPO" \
            --title "v${PV}" \
            --notes "Vendored node_modules for jitsi-meet-desktop ${PV}. Generated by scripts/${0##*/}."
    fi
    echo ">>> Uploading tarball to $DIST_REPO v${PV}"
    gh release upload "v${PV}" "$TARBALL" --repo "$DIST_REPO" --clobber
fi

echo ">>> Done. Distfile: $TARBALL"
echo "    SRC_URI: https://github.com/${DIST_REPO}/releases/download/v${PV}/${P}-node_modules.tar.xz"
