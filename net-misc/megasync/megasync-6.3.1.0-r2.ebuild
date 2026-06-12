# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MY_PN="MEGAsync"
if [[ -z ${PV%%*9999} ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/meganz/${MY_PN}.git"
	EGIT_SUBMODULES=( -src/MEGASync/mega )
else
	MY_PV="f5d9c8a"
	SRC_URI="
		mirror://githubcl/meganz/${MY_PN}/tar.gz/${MY_PV}
		-> ${P}.tar.gz
	"
	RESTRICT="primaryuri"
	KEYWORDS="~amd64"
	S="${WORKDIR}/${MY_PN}-${MY_PV}"
fi
VIRTUALX_REQUIRED="test"
inherit virtualx cmake xdg

DESCRIPTION="Easy automated syncing with MEGA Cloud Drive"
HOMEPAGE="https://github.com/meganz/MEGAsync"

LICENSE="EULA"
LICENSE_URL="https://raw.githubusercontent.com/meganz/MEGAsync/master/LICENCE.md"
SLOT="0"
IUSE="breakpad dolphin ffmpeg mediainfo nautilus nemo test thunar"
RESTRICT+=" !test? ( test )"

RDEPEND="
	>=net-misc/meganz-sdk-10.12.1-r1:=[ffmpeg?,libuv,mediainfo?,qt6,sqlite]
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets]
	dev-qt/qtsvg:6
	dev-qt/qtdeclarative:6[widgets]
	dev-qt/qtscxml:6
	nautilus? ( gnome-base/nautilus )
	breakpad? ( dev-util/breakpad )
	dolphin? ( kde-apps/dolphin )
	nemo? ( gnome-extra/nemo )
	thunar? ( xfce-base/thunar )
"
DEPEND="
	${RDEPEND}
	test? (
		>=dev-cpp/catch-3:0
		dev-cpp/trompeloeil
		dev-util/breakpad
	)
"
BDEPEND="
	dev-qt/qttools:6[linguist]
"
PATCHES=(
	"${FILESDIR}/${P}-cmake.patch"
	"${FILESDIR}/${P}-qt6.patch"
	"${FILESDIR}/${P}-qsslsocket-init-order.patch"
	"${FILESDIR}/${P}-tests-link.patch"
	"${FILESDIR}/${P}-tests-timestring.patch"
)

src_prepare() {
	sed -e \
		"s:\${CMAKE_CURRENT_LIST_DIR}/src/MEGASync/mega/cmake/modules:${EPREFIX}/usr/share/mega/cmake:" \
		-i CMakeLists.txt
	sed \
		-e "/MEGAShellExtDolphin/s:.*\(add_subdirectory\):$(usex dolphin '' '#')\1:" \
		-e "/MEGAShellExtNautilus/s:.*\(add_subdirectory\):$(usex nautilus '' '#')\1:" \
		-e "/MEGAShellExtThunar/s:.*\(add_subdirectory\):$(usex thunar '' '#')\1:" \
		-e "/MEGAShellExtNemo/s:.*\(add_subdirectory\):$(usex nemo '' '#')\1:" \
		-i src/CMakeLists.txt
	# install() DESTINATIONs spelled "${CMAKE_INSTALL_BINDIR}/../share/..."
	# trip CMP0177 dev-warnings on cmake >= 3.31; "bin/../" is a no-op with
	# the standard relative BINDIR, so drop it.
	sed -e 's:\${CMAKE_INSTALL_BINDIR}/\.\./::g' \
		-i src/MEGASync/gui/gui.cmake src/MEGASync/platform/platform.cmake \
		|| die
	ln -s ../../MEGASync/gui src/MEGAAutoTests/UnitTests/gui
	if use test; then
		# Test sources include <catch.hpp> / "catch/catch.hpp", a
		# Catch2-v2-style compat shim that upstream gets from vcpkg's
		# catch2 port; Gentoo's dev-cpp/catch does not install it.
		# 3rdparty/ is already on the UnitTests include path.
		mkdir -p src/MEGAAutoTests/3rdparty/catch || die
		echo '#include <catch2/catch_all.hpp>' \
			> src/MEGAAutoTests/3rdparty/catch.hpp || die
		cp src/MEGAAutoTests/3rdparty/catch.hpp \
			src/MEGAAutoTests/3rdparty/catch/catch.hpp || die
	fi
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DENABLE_DESKTOP_APP=yes
		-DENABLE_DESKTOP_UPDATE_GEN=no
		-DENABLE_DESKTOP_UPDATER=no
		-DENABLE_DESKTOP_APP_TESTS=$(usex test)
		-DENABLE_LINUX_EXT=yes
		-DUSE_BREAKPAD=$(usex breakpad)
	)
	cmake_src_configure
}

src_test() {
	virtx "${BUILD_DIR}"/src/MEGAAutoTests/UnitTests/UnitTests || die "UnitTests failed"
}
