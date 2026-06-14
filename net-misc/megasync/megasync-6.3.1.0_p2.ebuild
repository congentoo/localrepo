# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MY_PN="MEGAsync"
if [[ -z ${PV%%*9999} ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/IvanAnishchuk/${MY_PN}.git"
	EGIT_BRANCH="qt6-migration"
	EGIT_SUBMODULES=( -src/MEGASync/mega )
else
	MY_PV="v${PV}"
	SRC_URI="
		mirror://githubcl/IvanAnishchuk/${MY_PN}/tar.gz/${MY_PV}
		-> ${P}.tar.gz
	"
	KEYWORDS="~amd64"
	S="${WORKDIR}/${MY_PN}-${MY_PV#v}"
fi
VIRTUALX_REQUIRED="test"
inherit virtualx cmake xdg

DESCRIPTION="Easy automated syncing with MEGA Cloud Drive"
# Built from the IvanAnishchuk/MEGAsync fork (qt6-migration);
# upstream is https://github.com/meganz/MEGAsync
HOMEPAGE="https://github.com/IvanAnishchuk/MEGAsync"

LICENSE="MEGA-EULA"
LICENSE_URL="https://raw.githubusercontent.com/meganz/MEGAsync/master/LICENCE.md"
SLOT="0"
IUSE="breakpad dolphin ffmpeg mediainfo nautilus nemo test thunar"
# virtualx.eclass adds RESTRICT="!test? ( test )" via VIRTUALX_REQUIRED="test"

RDEPEND="
	>=net-misc/meganz-sdk-10.12.1_p1:=[ffmpeg?,libuv,mediainfo?,qt6,sqlite]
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

src_prepare() {
	# Redirect the (absent) SDK submodule cmake modules to the installed copy.
	sed -e \
		"s:\${CMAKE_CURRENT_LIST_DIR}/src/MEGASync/mega/cmake/modules:${EPREFIX}/usr/share/mega/cmake:" \
		-i CMakeLists.txt || die
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DENABLE_DESKTOP_APP=yes
		-DENABLE_DESKTOP_UPDATE_GEN=no
		-DENABLE_DESKTOP_UPDATER=no
		-DENABLE_DESKTOP_APP_TESTS=$(usex test)
		-DENABLE_LINUX_EXT=yes
		-DENABLE_EXT_DOLPHIN=$(usex dolphin ON OFF)
		-DENABLE_EXT_NAUTILUS=$(usex nautilus ON OFF)
		-DENABLE_EXT_THUNAR=$(usex thunar ON OFF)
		-DENABLE_EXT_NEMO=$(usex nemo ON OFF)
		-DUSE_BREAKPAD=$(usex breakpad)
	)
	cmake_src_configure
}

src_test() {
	virtx "${BUILD_DIR}"/src/MEGAAutoTests/UnitTests/UnitTests || die "UnitTests failed"
}
