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
IUSE="asan chat clang debug examples ffmpeg freeimage fuse isolated-gfx libuv
	log-performance mediainfo qt6 readline +sync test tsan ubsan udev"
REQUIRED_USE="
	clang? ( ${LLVM_REQUIRED_USE} )
	examples? ( readline )
	ffmpeg? ( freeimage )
	isolated-gfx? ( freeimage )
	?? ( asan tsan )
"
# Only tests/unit is run here: it is offline and account-free. tests/integration
# needs a real mega.nz account via $MEGA_EMAIL/$MEGA_PWD, downloads fixtures from
# MEGA's artifactory, and is destructive, so it is built but never executed.
RESTRICT="!test? ( test )"

# dev-db/sqlite is unconditional on purpose: sdklib_variables.cmake hardcodes
# USE_SQLITE=1 and links sqlite3 whatever we pass, so a USE flag would lie.
RDEPEND="
	dev-libs/crypto++:=
	dev-libs/libpcre:3[cxx]
	dev-libs/openssl:0=
	net-misc/curl
	dev-libs/icu:=
	net-libs/http-parser:=
	dev-libs/libutf8proc:=
	>=dev-libs/zxcvbn-c-2.6
	dev-db/sqlite:3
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
	readline? ( sys-libs/readline )
	qt6? ( dev-qt/qtbase:6= )
	udev? ( virtual/libudev:= )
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
			asan? ( llvm-runtimes/compiler-rt-sanitizers:${LLVM_SLOT}[asan] )
			tsan? ( llvm-runtimes/compiler-rt-sanitizers:${LLVM_SLOT}[tsan] )
			ubsan? ( llvm-runtimes/compiler-rt-sanitizers:${LLVM_SLOT}[ubsan] )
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
		# ENABLE_{CHAT,SYNC,LOG_PERFORMANCE} land in SDKlib's PUBLIC compile
		# definitions and ENABLE_ISOLATED_GFX in the installed config.h, so
		# consumers (megasync) must be built to match whatever we pick here.
		-DENABLE_CHAT=$(usex chat)
		-DENABLE_SYNC=$(usex sync)
		-DENABLE_LOG_PERFORMANCE=$(usex log-performance)
		-DENABLE_ISOLATED_GFX=$(usex isolated-gfx)
		-DENABLE_DRIVE_NOTIFICATIONS=$(usex udev)
		# Kept separate rather than under one flag: -fsanitize=address and
		# -fsanitize=thread are rejected together by both gcc and clang (one
		# shadow-memory layout per process), hence the ?? in REQUIRED_USE.
		-DENABLE_ASAN=$(usex asan)
		-DENABLE_TSAN=$(usex tsan)
		-DENABLE_UBSAN=$(usex ubsan)
		-DENABLE_SDKLIB_EXAMPLES=$(usex examples)
		-DENABLE_SDKLIB_TESTS=$(usex test)
		-DENABLE_SDKLIB_WERROR=no
		-DENABLE_QT_BINDINGS=$(usex qt6)
		-DENABLE_MEDIA_FILE_METADATA=$(usex mediainfo)
		-DUSE_FREEIMAGE=$(usex freeimage)
		# USE_FFMPEG is the actual option; it defaults to ON and makes
		# find_package(FFMPEG) REQUIRED, so it must be passed either way.
		# HAVE_FFMPEG (config.h) is a consequence of it, not an input.
		-DUSE_FFMPEG=$(usex ffmpeg)
		-DUSE_LIBUV=$(usex libuv)
		# Upstream defaults this to ON, but nothing in the tree can satisfy it:
		# the SDK wants pdfium's raw C API (<fpdfview.h>, FPDF_*) found via
		# pkg-config, and dev-qt/qtwebengine[pdfium] only builds QtPdf
		# (QPdfDocument) with pdfium vendored statically inside chromium —
		# no pdfium.pc, no headers.
		# TODO: package or vendor pdfium so PDF thumbnails can be enabled.
		# See plans/2026-08-03-meganz-sdk-pdfium-deferred.md
		-DUSE_PDFIUM=no
		-DUSE_READLINE=$(usex readline)
		-DWITH_FUSE=$(usex fuse)
		# ENABLE_JAVA_BINDINGS is deliberately left off: bindings/java has no
		# install() rules, so it would build SWIG/JNI output nothing consumes.
	)
	cmake_src_configure
}

src_test() {
	# Nothing calls add_test(), so ctest (and cmake_src_test) would find no
	# tests at all; run the unit binary directly.
	"${BUILD_DIR}"/tests/unit/test_unit || die "unit tests failed"
}

src_install() {
	cmake_src_install
	rm -rf "${ED}"/usr/include/mega/{osx,win32,wincurl,wp8}

	# tools/gfxworker has no install() rules of its own — upstream expects the
	# consumer to install it. megasync looks for it beside its own binary, as
	# mega-desktop-app-gfxworker (PlatformImplementation.cpp), so land it there.
	if use isolated-gfx ; then
		newbin "${BUILD_DIR}"/tools/gfxworker/gfxworker \
			mega-desktop-app-gfxworker
	fi

	insinto /usr/share/mega/cmake
	doins cmake/modules/*.cmake
}
