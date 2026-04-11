# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Electron is built on top of Chromium and Node.js.
# Building from source requires:
#   - ~50 GB disk space (source + build artifacts)
#   - ~16 GB RAM (or swap) for linking
#   - Several hours of compile time
#   - Google's depot_tools (gclient, gn, ninja)
#   - Python 3, Node.js, clang
#
# This ebuild is a work-in-progress skeleton. For a working binary
# package, use dev-util/electron-bin instead.
#
# Reference implementations:
#   - AUR: electron (builds from source via electron-build-tools)
#   - 12101111/overlay: dev-util/electron (Gentoo overlay)
#   - oiledmachine-overlay: dev-util/electron (Gentoo overlay)
#   - Gentoo wiki: https://wiki.gentoo.org/wiki/Project:Chromium/Electron

CHROMIUM_V="134.0.6998.182"
NODE_V="22.14.0"

PYTHON_COMPAT=( python3_{12..14} )
inherit check-reqs flag-o-matic ninja-utils python-any-r1 toolchain-funcs

DESCRIPTION="Cross-platform application development framework"
HOMEPAGE="https://www.electronjs.org/"

# Electron source is fetched via depot_tools/gclient, not a tarball.
# The SRC_URI points to the electron source tag; the actual chromium
# + node source is fetched during src_unpack via gclient sync.
SRC_URI=""
# TODO: Pre-package source as a tarball to avoid network access during build

LICENSE="MIT BSD chromium-licenses"
SLOT="0"
KEYWORDS=""  # No KEYWORDS until build is verified
IUSE="cups pulseaudio vaapi wayland"

# Build requirements
CHECKREQS_DISK_BUILD="50G"
CHECKREQS_MEMORY="8G"

BDEPEND="
	${PYTHON_DEPS}
	>=dev-build/gn-0.2
	>=dev-build/ninja-1.7.2
	>=dev-lang/node-${NODE_V}
	dev-vcs/git
	sys-apps/pciutils
	virtual/pkgconfig
"

RDEPEND="
	app-accessibility/at-spi2-core
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	sys-libs/glibc
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libdrm
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	pulseaudio? ( media-libs/libpulse )
	vaapi? ( media-libs/libva )
	wayland? ( dev-libs/wayland )
"

DEPEND="${RDEPEND}"

pkg_pretend() {
	check-reqs_pkg_pretend
}

pkg_setup() {
	check-reqs_pkg_setup
	python-any-r1_pkg_setup
}

src_unpack() {
	die "Source build not yet implemented. Use dev-util/electron-bin for now."

	# TODO: Implement gclient-based fetch or pre-packaged tarball
	# The general approach:
	#   1. Set up depot_tools
	#   2. Create .gclient config pointing to electron v${PV}
	#   3. Run gclient sync --with_branch_heads --with_tags
	#   4. Apply Gentoo-specific patches
}

src_configure() {
	die "Source build not yet implemented."

	# TODO: Generate GN args for the build
	# Key GN args:
	#   is_component_build = false
	#   is_official_build = true
	#   use_sysroot = false
	#   use_custom_libcxx = false
	#   use_system_harfbuzz = true
	#   use_system_freetype = true
	#   use_cups = $(usex cups true false)
	#   use_pulseaudio = $(usex pulseaudio true false)
	#   use_vaapi = $(usex vaapi true false)
	#   use_ozone = $(usex wayland true false)
}

src_compile() {
	die "Source build not yet implemented."

	# TODO: ninja -C out/Release electron
}

src_install() {
	die "Source build not yet implemented."

	# TODO: Install built electron to /usr/lib/electron/
	# and create /usr/bin/electron symlink
}
