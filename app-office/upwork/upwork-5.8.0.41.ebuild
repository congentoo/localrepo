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

LICENSE="Upwork-EULA"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="bindist mirror"

# TODO: switch to system electron when dev-util/electron is available
# (see AUR upwork PKGBUILD for the system-electron approach)
RDEPEND="
	x11-libs/libXScrnSaver
"
BDEPEND="
	app-arch/dpkg
"

S="${WORKDIR}"

# Binary-only distribution — suppress QA checks on bundled binaries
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

	# Desktop integration
	domenu usr/share/applications/upwork.desktop
	doicon -s 128 usr/share/icons/hicolor/128x128/apps/upwork.png

	# Fix desktop file
	sed -i \
		-e 's|Categories=Utility;|Categories=GTK;Network;|' \
		"${ED}/usr/share/applications/upwork.desktop" || die
}

pkg_postinst() {
	xdg_icon_cache_update
	xdg_desktop_database_update
}

pkg_postrm() {
	xdg_icon_cache_update
	xdg_desktop_database_update
}
