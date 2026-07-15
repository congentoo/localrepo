# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ELECTRON_SLOT=43
PYTHON_COMPAT=( python3_{11..15} )

inherit desktop python-any-r1 wrapper xdg

DESCRIPTION="Jitsi Meet desktop client (from source, system Electron)"
HOMEPAGE="https://jitsi.org/ https://github.com/jitsi/jitsi-meet-electron"
# Two distfiles: upstream TS/JS source + our offline-ready vendored node_modules.
# The node_modules tarball is regenerated per version bump on a networked machine
# (NOT in the sandbox) with scripts/jitsi-meet-desktop-vendor.sh, which also emits
# the LICENSE string below. Recipe in short:
#   git clone --depth 1 --branch v${PV} https://github.com/jitsi/jitsi-meet-electron
#   npm ci --ignore-scripts && node_modules/.bin/patch-package
#   tar ... node_modules | xz > ${P}-node_modules.tar.xz
# (full write-up: plans/2026-07-15-jitsi-meet-desktop-from-source.md)
SRC_URI="
	https://github.com/jitsi/jitsi-meet-electron/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	https://github.com/congentoo/jitsi-meet-desktop-dist/releases/download/v${PV}/${P}-node_modules.tar.xz
"

# The source archive unpacks to the upstream package name, not ${P}.
S="${WORKDIR}/jitsi-meet-electron-${PV}"

# jitsi-meet-electron itself is Apache-2.0; the rest is the union of the vendored
# node_modules licenses. Regenerate with scripts/jitsi-meet-desktop-vendor.sh's
# license scan on every bump.
LICENSE="0BSD AFL-2.1 Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD BSD-2 BlueOak-1.0.0 CC-BY-3.0 CC-BY-4.0 CC0-1.0 ISC MIT PSF-2.4 WTFPL-2 public-domain"
SLOT="0"
KEYWORDS="~amd64"
# node_modules tarball is our own artifact, not on the Gentoo mirrors.
RESTRICT="mirror"

# System Electron 43 supplies the runtime. The @jitsi/robotjs N-API addon is
# compiled from source (see src_compile) and links these at build and run time.
RDEPEND="
	dev-util/electron-bin:${ELECTRON_SLOT}
	media-libs/libpng:=
	virtual/zlib:=
	x11-libs/libX11
	x11-libs/libXtst
"
DEPEND="${RDEPEND}"
# node + npm (npm drives the bundled node-gyp to build robotjs); python runs gyp
# (python-any-r1 provides it and puts ${PYTHON} in PATH via pkg_setup). Electron
# and the JS deps are pre-vendored, so no network install in-sandbox.
BDEPEND="
	net-libs/nodejs[npm]
	${PYTHON_DEPS}
"

# robotjs is built from source below; nothing here is a shipped prebuilt binary.

PATCHES=(
	# Route the in-app Google sign-in to the system browser (its OAuth 403s in an
	# embedded Electron popup); the flow returns via the jitsi-meet:// callback
	# registered by the .desktop entry below. Upstream ships no workaround.
	"${FILESDIR}"/${P}-google-auth-external.patch
)

src_unpack() {
	unpack "${P}.tar.gz"
	# Drop the vendored node_modules into the source tree.
	cd "${S}" || die
	unpack "${P}-node_modules.tar.xz"
}

src_prepare() {
	default

	local robotjs="node_modules/@jitsi/robotjs"
	# Compile @jitsi/robotjs from source (src_compile); drop upstream's prebuilt
	# binaries so node-gyp-build resolves the freshly built build/Release/*.node.
	rm -rf "${robotjs}"/prebuilds || die

	# robotjs's xdisplay.c calls strdup() but never includes <string.h>, so with
	# GCC 14+ (implicit function declarations are errors) the addon fails to
	# build. Add the missing include and define _GNU_SOURCE so glibc exposes
	# strdup regardless of the compiler's default -std.
	sed -i '/#include <stdlib.h>/a #include <string.h> /* for strdup() */' \
		"${robotjs}"/src/xdisplay.c || die
	sed -i "s/'target_name': 'robotjs',/'target_name': 'robotjs',\n    'defines': [ '_GNU_SOURCE' ],/" \
		"${robotjs}"/binding.gyp || die
}

src_compile() {
	# Bundle main/preload/renderer into build/. Fully offline: esbuild needs no
	# network and no Electron binary (verified upstream).
	node esbuild.js || die "esbuild build failed"

	einfo "Building the @jitsi/robotjs N-API addon from source"
	# Pure N-API v3 module: compiling against the system Node headers yields a
	# binary that loads under Electron ${ELECTRON_SLOT} unmodified. Point node-gyp
	# at the installed headers and keep npm fully offline (no header download, no
	# registry) so the sandbox needs no network.
	local -x npm_config_nodedir="${EPREFIX}/usr"
	local -x npm_config_python="${PYTHON}"
	local -x npm_config_offline="true"
	local -x npm_config_cache="${T}/npm-cache"
	local -x npm_config_update_notifier="false"
	npm rebuild --foreground-scripts @jitsi/robotjs \
		|| die "robotjs native build failed"
}

src_install() {
	# esbuild already bundled every devDependency into build/; ship only the
	# runtime closure (the four esbuild externals) under node_modules/.
	local -x npm_config_offline="true"
	local -x npm_config_cache="${T}/npm-cache"
	npm prune --omit=dev --no-audit --no-fund || die "npm prune failed"
	# npm's .bin/ holds symlinks into now-pruned devDeps; electron requires
	# modules by name, so drop them to avoid dangling-symlink QA failures.
	rm -rf node_modules/.bin || die

	local dest="/usr/lib/${PN}"
	insinto "${dest}"
	doins package.json
	doins -r build
	doins -r resources
	doins -r node_modules

	# Launch under system Electron 43; electron reads package.json -> build/main.js.
	make_wrapper "${PN}" "electron-${ELECTRON_SLOT} ${dest}"

	newicon -s 512 resources/icon.png "${PN}.png"
	# %u + the jitsi-meet:// scheme handler let the browser hand OAuth callbacks
	# (and jitsi-meet:// links) back to the app.
	make_desktop_entry "${PN} %u" "Jitsi Meet" "${PN}" \
		"Network;VideoConference;AudioVideo;Audio;Video;" \
		"MimeType=x-scheme-handler/jitsi-meet;"
}
