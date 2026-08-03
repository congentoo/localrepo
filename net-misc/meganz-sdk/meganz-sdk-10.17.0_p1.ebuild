# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {17..22} )
LLVM_OPTIONAL=1

inherit cmake flag-o-matic llvm-r2 toolchain-funcs
if [[ -z ${PV%%*9999} ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/IvanAnishchuk/megasdk.git"
	EGIT_BRANCH="qt6-migration"
	SLOT="0/99999"
else
	MY_PV="v${PV}"
	SRC_URI="
		mirror://githubcl/IvanAnishchuk/megasdk/tar.gz/${MY_PV}
		-> ${P}.tar.gz
	"
	KEYWORDS="~amd64"
	S="${WORKDIR}/megasdk-${MY_PV#v}"
	SLOT="0/$(( $(ver_cut 1)*10000 + $(ver_cut 2)*100 + $(ver_cut 3) ))"
fi

DESCRIPTION="MEGA C++ SDK"
# Canonical project; built from the IvanAnishchuk/megasdk fork (qt6-migration).
HOMEPAGE="https://github.com/meganz/sdk"

LICENSE="BSD-2"
IUSE="clang debug examples ffmpeg freeimage fuse inotify libuv mediainfo qt6 raw readline +sqlite test"
REQUIRED_USE="
	clang? ( ${LLVM_REQUIRED_USE} )
	examples? ( readline sqlite )
	ffmpeg? ( freeimage )
"
# tests require working mega.nz account and login details provided via $MEGA_EMAIL and $MEGA_PWD
# and they are dectructive
RESTRICT+=" test"

RDEPEND="
	dev-libs/crypto++:=
	dev-libs/libpcre:3[cxx]
	dev-libs/openssl:0=
	net-misc/curl
	dev-libs/icu:=
	net-libs/http-parser:=
	dev-libs/libutf8proc:=
	>=dev-libs/zxcvbn-c-2.6
	sqlite? ( dev-db/sqlite:3 )
	examples? (
		sys-libs/readline:0
	)
	fuse? ( sys-fs/fuse:3= )
	freeimage? ( media-libs/freeimage )
	libuv? ( dev-libs/libuv:= )
	dev-libs/libsodium:=
	mediainfo? (
		media-libs/libmediainfo
		media-libs/libzen:=
	)
	ffmpeg? ( media-video/ffmpeg:= )
	raw? ( media-libs/libraw )
	readline? ( sys-libs/readline )
	qt6? ( dev-qt/qtbase:6= )
"
DEPEND="
	${RDEPEND}
	test? ( dev-cpp/gtest )
"
BDEPEND="
	$(llvm_gen_dep '
		clang? (
			llvm-core/clang:${LLVM_SLOT}
			llvm-core/llvm:${LLVM_SLOT}
		)
	')
"

pkg_setup() {
	# LLVM_OPTIONAL is set, so the eclass does not export pkg_setup itself.
	use clang && llvm-r2_pkg_setup
}

src_configure() {
	if use clang ; then
		einfo "Enforcing the use of clang:${LLVM_SLOT} due to USE=clang ..."
		AR=llvm-ar
		CC=${CHOST}-clang-${LLVM_SLOT}
		CXX=${CHOST}-clang++-${LLVM_SLOT}
		NM=llvm-nm
		RANLIB=llvm-ranlib
		strip-unsupported-flags
	fi
	tc-export AR CC CXX NM RANLIB

	use debug || append-cppflags '-DNDEBUG'
	local mycmakeargs=(
		-DSDKLIB_STANDALONE=yes
		-DENABLE_LOG_PERFORMANCE=no
		-DENABLE_SDKLIB_EXAMPLES=$(usex examples)
		-DENABLE_SDKLIB_TESTS=$(usex test)
		-DENABLE_SDKLIB_WERROR=no
		-DENABLE_QT_BINDINGS=$(usex qt6)
		-DHAVE_LIBRAW=$(usex qt6 $(usex raw))
		-DENABLE_MEDIA_FILE_METADATA=$(usex mediainfo)
		-DUSE_FREEIMAGE=$(usex freeimage)
		-DENABLE_ISOLATED_GFX=no
		# USE_FFMPEG is the actual option; it defaults to ON and makes
		# find_package(FFMPEG) REQUIRED, so it must be passed either way.
		# HAVE_FFMPEG (config.h) is a consequence of it, not an input.
		-DUSE_FFMPEG=$(usex ffmpeg)
		-DUSE_LIBUV=$(usex libuv)
		-DUSE_PDFIUM=no
		-DUSE_READLINE=$(usex readline)
		-DWITH_FUSE=$(usex fuse)
		-DUSE_SQLITE=$(usex sqlite)
	)
	cmake_src_configure
}

src_test() {
	export MEGA_EMAIL MEGA_PWD MEGA_EMAIL_AUX="${MEGA_EMAIL}" MEGA_PWD_AUX="${MEGA_PWD}"
	default
}

src_install() {
	cmake_src_install
	rm -rf "${ED}"/usr/include/mega/{osx,win32,wincurl,wp8}

	insinto /usr/share/mega/cmake
	doins cmake/modules/*.cmake
}
