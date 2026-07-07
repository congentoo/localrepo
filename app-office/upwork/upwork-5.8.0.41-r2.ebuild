# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop pax-utils unpacker xdg-utils

DESCRIPTION="Project collaboration and tracking software for upwork.com"
HOMEPAGE="https://www.upwork.com/"

# Mirrored to GitHub releases to avoid Upwork CDN's CloudFlare WAF.
# Use congentoo/upwork-dist to fetch and upload new versions:
#   ./upwork-check-version.py --aur --mirror
# CDN hash for this version (for reference / manual download):
UPWORK_HASH="f0de03505cc349f2"
SRC_URI="https://github.com/congentoo/upwork-dist/releases/download/v${PV}/${PN}_${PV}_amd64.deb"
S="${WORKDIR}"

LICENSE="Upwork-EULA"
SLOT="0"
KEYWORDS="~amd64"
IUSE="hidpi"
RESTRICT="bindist mirror"

# Upwork ships its own bundled Electron. Chromium dlopens GTK4 at runtime
# while the bundled Electron is linked against GTK3; on systems with both
# installed the two collide and GTK aborts ("GTK 2/3 symbols detected ...
# not supported"). The /usr/bin/upwork wrapper forces --gtk-version=3.
#
# The system-electron USE flag (run on dev-util/electron-bin:36 instead of
# the bundle) was removed in the 5.8.0.41-r2 revision: it never worked
# reliably (native-addon ABI pin + the same GTK conflict). See the news
# item and commit fabe340 for the archived implementation.
RDEPEND="x11-libs/libXScrnSaver"
BDEPEND="app-arch/dpkg"

QA_PREBUILT="*"

src_unpack() {
	unpack_deb "${A}"
}

src_install() {
	pax-mark m opt/Upwork/upwork

	insinto /opt
	doins -r opt/Upwork
	fperms 0755 /opt/Upwork/upwork
	fperms 0755 /opt/Upwork/chrome-sandbox
	fperms 0755 /opt/Upwork/chrome_crashpad_handler
	fperms 0755 /opt/Upwork/cmon

	# Wrapper forcing --gtk-version=3 (see the GTK note above). The raw
	# /opt/Upwork/upwork aborts on dual-GTK3/GTK4 systems; run `upwork`
	# (or the menu entry) rather than the binary directly.
	newbin "${FILESDIR}/upwork-bundled-wrapper.sh" upwork

	if use hidpi; then
		# Opt-in 2x HiDPI scaling: render at GDK_SCALE=2 then shrink text
		# back with GDK_DPI_SCALE=0.5. Not universal, but right for this
		# maintainer's display. Injected before the wrapper's exec line.
		sed -i '/^exec /i export GDK_SCALE=2 GDK_DPI_SCALE=0.5' \
			"${ED}/usr/bin/upwork" || die
	fi

	# Desktop integration
	domenu usr/share/applications/upwork.desktop
	doicon -s 128 usr/share/icons/hicolor/128x128/apps/upwork.png

	# Launch via the /usr/bin/upwork wrapper so --gtk-version=3 applies.
	sed -i \
		-e 's|Exec=/opt/Upwork/upwork|Exec=/usr/bin/upwork|' \
		-e 's|Categories=Utility;|Categories=GTK;Network;|' \
		"${ED}/usr/share/applications/upwork.desktop" || die
}

pkg_postinst() {
	xdg_icon_cache_update
	xdg_desktop_database_update

	elog "Run Upwork with: upwork"
	elog "(The /usr/bin/upwork wrapper passes --gtk-version=3; the raw"
	elog "/opt/Upwork/upwork aborts on systems with both GTK3 and GTK4"
	elog "installed.)"
}

pkg_postrm() {
	xdg_icon_cache_update
	xdg_desktop_database_update
}
