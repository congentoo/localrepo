# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ELECTRON_SLOT=42

inherit desktop wrapper xdg

DESCRIPTION="Desktop client for Zulip team chat (from source, system Electron)"
HOMEPAGE="https://zulip.com/ https://github.com/zulip/zulip-desktop"
# Two distfiles: upstream JS source + our offline-ready vendored node_modules.
# The node_modules tarball is regenerated per version bump on a networked dev
# machine (NOT in the sandbox); recipe:
#   git clone --depth 1 --branch v${PV} https://github.com/zulip/zulip-desktop
#   cd zulip-desktop
#   corepack pnpm@11.9.0 install --frozen-lockfile --node-linker=hoisted --ignore-scripts
#   tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner \
#       -cf - node_modules | xz -T0 > ${P}-node_modules.tar.xz
# (full write-up: plans/2026-07-15-zulip-desktop-from-source.md, Task 2)
SRC_URI="
	https://github.com/zulip/zulip-desktop/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	https://github.com/congentoo/zulip-desktop-dist/releases/download/v${PV}/${P}-node_modules.tar.xz
"

S="${WORKDIR}/${P}"

# zulip-desktop itself is Apache-2.0; the rest is the union of the vendored
# node_modules licenses (the electron-vite bundle in out/ plus gatemaker/uuid).
# Regenerate this set with scripts/zulip-desktop-vendor.sh's license scan.
LICENSE="0BSD Apache-2.0 BSD BSD-2 BlueOak-1.0.0 CC-BY-3.0 CC-BY-4.0 CC0-1.0 ISC MIT MIT-0 MPL-2.0 PSF-2.4 Unicode-DFS-2016 WTFPL-2"
SLOT="0"
KEYWORDS="~amd64"
# node_modules tarball is our own artifact, not on the Gentoo mirrors.
RESTRICT="mirror"

# System Electron 42 supplies the runtime. gatemaker + uuid are the only
# externalized node deps; everything else is bundled into out/ by electron-vite.
RDEPEND="dev-util/electron-bin:${ELECTRON_SLOT}"
# node only — pnpm/electron are never invoked in-sandbox (deps pre-vendored).
BDEPEND="net-libs/nodejs"

src_unpack() {
	unpack "${P}.tar.gz"
	# Drop the vendored node_modules into the source tree.
	cd "${S}" || die
	unpack "${P}-node_modules.tar.xz"
}

src_compile() {
	# Bundle main/preload/renderer into out/. Fully offline: no install-electron,
	# no network, no Electron binary needed at build time (verified upstream).
	node_modules/.bin/electron-vite build || die "electron-vite build failed"
}

src_install() {
	local dest="/usr/lib/${PN}"
	insinto "${dest}"
	doins package.json
	doins -r out
	# Ship only the runtime node deps under node_modules/ so node resolves them:
	# gatemaker is externalized and pulls uuid. (@electron/remote is bundled into
	# out/; fs-xattr is darwin-only, unused here.)
	insinto "${dest}/node_modules"
	doins -r node_modules/gatemaker
	doins -r node_modules/uuid

	# Launch under system Electron 42; electron reads package.json -> out/main.
	make_wrapper "${PN}" "electron-${ELECTRON_SLOT} ${dest}"

	newicon -s 512 build/zulip.png "${PN}.png"
	make_desktop_entry "${PN}" "Zulip" "${PN}" "Network;InstantMessaging;Chat;"
}
