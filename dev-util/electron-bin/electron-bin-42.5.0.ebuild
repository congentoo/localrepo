# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CHROMIUM_V="148.0.7778.271"
ELECTRON_MAJOR="$(ver_cut 1)"

inherit unpacker xdg-utils

DESCRIPTION="Cross-platform application development framework (binary)"
HOMEPAGE="https://www.electronjs.org/"
SRC_URI="
	https://github.com/electron/electron/releases/download/v${PV}/electron-v${PV}-linux-x64.zip
"

S="${WORKDIR}"

LICENSE="Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD BSD-2 Base64 Boost-1.0 CC-BY-3.0 CC-BY-4.0 Clear-BSD FFT2D FTL MIT"
# Slot by major version — multiple Electron versions can coexist.
# Apps depend on a specific slot (e.g. dev-util/electron-bin:36).
SLOT="${ELECTRON_MAJOR}"
KEYWORDS="~amd64"
RESTRICT="bindist mirror strip"

# Electron bundles most of its deps (Chromium, Node.js, etc.)
# These are the system libs it dynamically links against.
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
"
BDEPEND="app-arch/unzip"

# Bundled Chromium/Node.js binaries
QA_PREBUILT="*"

src_install() {
	local dest="/usr/lib/electron-${ELECTRON_MAJOR}"

	insinto "${dest}"
	doins -r .

	# Main binary
	fperms 0755 "${dest}/electron"
	fperms 0755 "${dest}/chrome_crashpad_handler"
	fperms 4755 "${dest}/chrome-sandbox"

	# Versioned symlink only (electron-36, electron-37, etc.)
	# No unversioned /usr/bin/electron — would collide between slots.
	dosym "${dest}/electron" "/usr/bin/electron-${ELECTRON_MAJOR}"
}

pkg_postinst() {
	xdg_desktop_database_update

	elog "Electron ${PV} (Chromium ${CHROMIUM_V}) installed."
	elog "  Binary: /usr/lib/electron-${ELECTRON_MAJOR}/electron"
	elog "  Symlink: /usr/bin/electron-${ELECTRON_MAJOR}"
	elog ""
	elog "To run an Electron app:"
	elog "  electron-${ELECTRON_MAJOR} /path/to/app.asar"
}

pkg_postrm() {
	xdg_desktop_database_update
}
