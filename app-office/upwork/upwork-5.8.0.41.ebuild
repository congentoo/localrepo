# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{10..14} )
inherit desktop python-any-r1 unpacker xdg-utils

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

# System electron to run the extracted app.asar.
# If not available, install from an overlay or create dev-util/electron.
# The app was built with Electron; check AUR upwork for compatible version.
RDEPEND="
	dev-util/electron
	x11-libs/libXScrnSaver
"
BDEPEND="
	${PYTHON_DEPS}
	app-arch/dpkg
"

S="${WORKDIR}"

# Binary prebuilt native addons from upstream — suppress QA warnings
QA_PREBUILT="
	usr/lib/upwork/uta_native.node
	usr/lib/upwork/cmon
"

src_unpack() {
	unpack_deb "${A}"
}

src_prepare() {
	default

	# Extract app.asar → app/ directory so we can patch main.js
	"${PYTHON}" "${FILESDIR}/extract-asar.py" \
		opt/Upwork/resources/app.asar "${T}/app" || die "asar extraction failed"

	pushd "${T}/app/out/main" > /dev/null || die

	# Remove precompiled bytecode — we use the .js source
	rm -f main.compiled.jsc

	# Fix native addon paths: upstream expects them next to the electron
	# binary (process.execPath); we install them to /usr/lib/upwork/.
	# Ref: AUR upwork PKGBUILD
	sed -i 's|(process.execPath),"uta_native.node"|("/usr/lib/upwork/uta_native.node"),"uta_native.node"|' main.js || die
	sed -i -E 's|join\([^,]+,"cmon"\)|join("/usr/lib/upwork/","cmon")|' main.js || die

	# Disable auto-updater — we manage versions via the ebuild
	sed -i 's|UpdateBinaryInitiate(|UpdateBinaryInitiate(a,b,c){}xxx(|' main.js || die

	popd > /dev/null || die
}

src_install() {
	# Wrapper script calling system electron
	newbin "${FILESDIR}/upwork-wrapper.sh" upwork

	# App directory and native modules
	insinto /usr/lib/upwork
	doins -r "${T}/app"

	exeinto /usr/lib/upwork
	doexe opt/Upwork/uta_native.node
	doexe opt/Upwork/cmon

	# Desktop integration
	domenu usr/share/applications/upwork.desktop
	doicon -s 128 usr/share/icons/hicolor/128x128/apps/upwork.png

	# Fix desktop file paths
	sed -i \
		-e 's|Exec=/opt/Upwork/upwork|Exec=/usr/bin/upwork|' \
		-e 's|Categories=Utility;|Categories=GTK;Network;|' \
		"${ED}/usr/share/applications/upwork.desktop" || die
}

pkg_postinst() {
	xdg_icon_cache_update
	xdg_desktop_database_update

	elog "Upwork requires 'dev-util/electron' to run."
	elog "If not available in your tree, install it from an overlay"
	elog "or create a binary electron package."
}

pkg_postrm() {
	xdg_icon_cache_update
	xdg_desktop_database_update
}
