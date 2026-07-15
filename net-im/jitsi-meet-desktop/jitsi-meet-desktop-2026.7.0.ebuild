# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ELECTRON_SLOT=43
PYTHON_COMPAT=( python3_{11..15} )
# For USE=clang only: slots whose clang can build the addon (needs C++20).
# LLVM_OPTIONAL keeps the slot USE flags / REQUIRED_USE / pkg_setup dormant
# unless USE=clang is actually selected.
LLVM_COMPAT=( {18..22} )
LLVM_OPTIONAL=1

inherit desktop llvm-r2 python-any-r1 wrapper xdg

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
# Both flags speed up @jitsi/robotjs's pixel-search kernels and are off by default,
# since those kernels aren't on this app's hot path (it uses robotjs for keys/shortcuts):
#   clang       - build the addon with LLVM/clang instead of gcc (~15-30% faster on
#                 the early-exit search loops via tighter instruction scheduling).
#   fast-color  - squared-distance colour matching: drops the per-pixel sqrt from every
#                 tolerant colour/bitmap search (~20-33% faster, and marginally more
#                 accurate). Edits vendored robotjs source; see the patch header.
IUSE="clang fast-color"
# clang needs exactly one LLVM slot picked (llvm-r2 provides the constraint).
REQUIRED_USE="clang? ( ${LLVM_REQUIRED_USE} )"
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
	clang? ( $(llvm_gen_dep 'llvm-core/clang:${LLVM_SLOT}') )
"

# robotjs is built from source below; nothing here is a shipped prebuilt binary.

PATCHES=(
	# Route the in-app Google sign-in to the system browser (its OAuth 403s in an
	# embedded Electron popup); the flow returns via the jitsi-meet:// callback
	# registered by the .desktop entry below. Upstream ships no workaround.
	"${FILESDIR}"/${P}-google-auth-external.patch
	# Build the @jitsi/robotjs addon warning-clean under GCC 14+ at -O2 (fixes a
	# real uninitialized-keycode bug in its UTF-8 typer, plus sign-compare and
	# maybe-uninitialized noise). Coupled to the vendored node_modules tarball.
	"${FILESDIR}"/${P}-robotjs-warnings.patch
)

pkg_setup() {
	python-any-r1_pkg_setup
	# Put the selected LLVM slot's clang on PATH for the addon build. Guarded by
	# USE=clang because LLVM_OPTIONAL leaves llvm-r2_pkg_setup unexported.
	use clang && llvm-r2_pkg_setup
}

src_unpack() {
	unpack "${P}.tar.gz"
	# Drop the vendored node_modules into the source tree.
	cd "${S}" || die
	unpack "${P}-node_modules.tar.xz"
}

src_prepare() {
	default

	# Optional squared-distance colour matching (drops the per-pixel sqrt); the
	# transform is algebraically equivalent, so it's opt-in only for the speedup.
	use fast-color && eapply "${FILESDIR}"/${P}-robotjs-squared-distance.patch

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
	#
	# node-gyp's own gyp flags carry no -O/-march (Gentoo's nodejs strips
	# upstream's baked-in -O3 so distro CFLAGS govern addon builds instead). Its
	# make generator appends the environment CC/CXX and CFLAGS/CXXFLAGS/LDFLAGS
	# after its own, so what we export here wins -- verified: the addon picks up
	# this compiler and these flags. Export them explicitly so the build is as
	# intended even if npm/node-gyp scrubs the inherited environment.
	#
	# -O3: benchmarked ~25% faster than the system -O2 on robotjs's pixel-search
	# kernels (last -O on the command line wins). USE=clang additionally swaps in
	# LLVM, ~15-30% faster again on the same early-exit loops.
	use clang && local -x CC=clang CXX=clang++
	local -x CFLAGS="${CFLAGS} -O3"
	local -x CXXFLAGS="${CXXFLAGS} -O3"
	local -x LDFLAGS="${LDFLAGS}"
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
