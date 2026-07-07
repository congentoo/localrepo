# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{10..14} )
inherit desktop pax-utils python-any-r1 unpacker xdg-utils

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
IUSE="system-electron"
RESTRICT="bindist mirror"

# Upwork 5.8.0.41 bundles Electron 36.3.2 (NODE_MODULE_VERSION 135).
# When using system electron, we need slot 36 for native module compat.
# Tested: 36.3.2 and 36.4.0 work; 39+ and 41+ fail (ABI mismatch).
# NOTE: On systems with both GTK3 and GTK4 installed, Chromium's GTK4
# dlopen conflicts with the linked GTK3. Pass --gtk-version=3 to fix.
RDEPEND="
	system-electron? ( dev-util/electron-bin:36 )
	x11-libs/libXScrnSaver
"
BDEPEND="
	system-electron? ( ${PYTHON_DEPS} )
	app-arch/dpkg
"

S="${WORKDIR}"

QA_PREBUILT="*"

src_unpack() {
	unpack_deb "${A}"
}

src_prepare() {
	default

	if use system-electron; then
		# Extract app.asar so we can patch main.js for system paths.
		# Uses a minimal Python asar extractor (no npm/node needed).
		"${PYTHON}" "${FILESDIR}/extract-asar.py" \
			opt/Upwork/resources/app.asar "${T}/app" || die "asar extraction failed"

		pushd "${T}/app/out/main" > /dev/null || die

		# Remove precompiled V8 bytecode — we use the .js source
		rm -f main.compiled.jsc

		# Fix native addon paths: upstream resolves relative to
		# process.execPath (the electron binary); we install addons
		# to /usr/lib/upwork/ instead.
		# Ref: AUR upwork PKGBUILD, tested with Electron 36.3.2+
		sed -i \
			's|(process.execPath),"uta_native.node"|("/usr/lib/upwork/uta_native.node"),"uta_native.node"|' \
			main.js || die
		sed -i -E \
			's|join\([^,]+,"cmon"\)|join("/usr/lib/upwork/","cmon")|' \
			main.js || die

		# Disable auto-updater — versions managed via the ebuild
		sed -i \
			's|UpdateBinaryInitiate(|UpdateBinaryInitiate(a,b,c){}xxx(|' \
			main.js || die

		popd > /dev/null || die
	fi
}

src_install() {
	if use system-electron; then
		# Wrapper script calling system electron-36
		newbin "${FILESDIR}/upwork-wrapper.sh" upwork

		# Extracted app directory
		insinto /usr/lib/upwork
		doins -r "${T}/app"

		# Native addons (must match Electron's NODE_MODULE_VERSION)
		exeinto /usr/lib/upwork
		doexe opt/Upwork/uta_native.node
		doexe opt/Upwork/cmon
	else
		# Bundled: install everything to /opt/Upwork/ as-is
		pax-mark m opt/Upwork/upwork

		insinto /opt
		doins -r opt/Upwork
		fperms 0755 /opt/Upwork/upwork
		fperms 0755 /opt/Upwork/chrome-sandbox
		fperms 0755 /opt/Upwork/chrome_crashpad_handler
		fperms 0755 /opt/Upwork/cmon

		# Wrapper forcing --gtk-version=3 (see the GTK note above). The
		# raw /opt/Upwork/upwork aborts on dual-GTK3/GTK4 systems; run
		# `upwork` (or the menu entry) rather than the binary directly.
		newbin "${FILESDIR}/upwork-bundled-wrapper.sh" upwork
	fi

	# Desktop integration
	domenu usr/share/applications/upwork.desktop
	doicon -s 128 usr/share/icons/hicolor/128x128/apps/upwork.png

	# Fix desktop file — always launch via the /usr/bin/upwork wrapper so
	# the --gtk-version=3 workaround applies to both USE paths.
	local exec_path="/usr/bin/upwork"
	sed -i \
		-e "s|Exec=/opt/Upwork/upwork|Exec=${exec_path}|" \
		-e 's|Categories=Utility;|Categories=GTK;Network;|' \
		"${ED}/usr/share/applications/upwork.desktop" || die
}

pkg_postinst() {
	xdg_icon_cache_update
	xdg_desktop_database_update

	if use system-electron; then
		elog "Upwork is using system Electron (electron-36)."
		elog "Run with: upwork"
	else
		elog "Upwork is using its bundled Electron."
		elog "Run with: upwork  (the /usr/bin/upwork wrapper passes"
		elog "--gtk-version=3; the raw /opt/Upwork/upwork aborts on"
		elog "systems that have both GTK3 and GTK4 installed)."
		elog "To use system Electron instead, enable USE=system-electron"
		elog "and install dev-util/electron-bin:36."
	fi
}

pkg_postrm() {
	xdg_icon_cache_update
	xdg_desktop_database_update
}
