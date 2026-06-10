# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MAJOR="$(ver_cut 1)"

CMAKE_MAKEFILE_GENERATOR="emake"
LLVM_COMPAT=( {18..21} )
LLVM_OPTIONAL=1
PYTHON_COMPAT=( python3_{12..14} )

inherit check-reqs cmake flag-o-matic llvm-r1 python-any-r1 toolchain-funcs

DESCRIPTION="The Lean Theorem Prover"
HOMEPAGE="https://leanprover-community.github.io/
	https://github.com/leanprover/lean4/"

if [[ "${PV}" == *9999* ]] ; then
	inherit git-r3

	EGIT_REPO_URI="https://github.com/leanprover/${PN}${MAJOR}"
else
	SRC_URI="https://github.com/leanprover/${PN}${MAJOR}/archive/refs/tags/v${PV/_/-}.tar.gz
		-> ${P}.tar.gz"
	S="${WORKDIR}/${PN}${MAJOR}-${PV/_/-}"

	KEYWORDS="amd64"
fi

LICENSE="Apache-2.0"
SLOT="0/${MAJOR}"
IUSE="clang debug source"

RDEPEND="
	dev-libs/gmp:=
	dev-libs/libuv:=
	sci-mathematics/cadical
"
DEPEND="
	${RDEPEND}
"
BDEPEND="
	${PYTHON_DEPS}
	$(llvm_gen_dep '
		clang? (
			llvm-core/clang:${LLVM_SLOT}
			llvm-core/lld:${LLVM_SLOT}
			llvm-core/llvm:${LLVM_SLOT}
		)
	')
"

REQUIRED_USE="clang? ( ${LLVM_REQUIRED_USE} )"

CHECKREQS_DISK_BUILD="4G"
CHECKREQS_DISK_USR="2G"

# Built by lean's build tool.
QA_FLAGS_IGNORED="
usr/lib/lean/libInit_shared.so
usr/lib/lean/libleanshared_1.so
"

llvm_check_deps() {
	if use clang ; then
		has_version -b "llvm-core/clang:${LLVM_SLOT}" &&
		has_version -b "llvm-core/lld:${LLVM_SLOT}" &&
		has_version -b "llvm-core/llvm:${LLVM_SLOT}"
	fi
}

pkg_setup() {
	use clang && llvm-r1_pkg_setup
	python-any-r1_pkg_setup
}

src_prepare() {
	filter-lto

	sed -e "s|-O[23]|${CFLAGS}|g" -i ./src/CMakeLists.txt || die

	cmake_src_prepare
}

src_configure() {
	if use clang ; then
		local version_clang=$(clang --version 2>/dev/null \
			| grep -F -- 'clang version' | awk '{ print $3 }')
		[[ -n ${version_clang} ]] && version_clang=$(ver_cut 1 "${version_clang}")
		[[ -z ${version_clang} ]] && die "Failed to read clang version!"

		einfo "Enforcing the use of clang due to USE=clang ..."
		AR=llvm-ar
		CC=${CHOST}-clang-${version_clang}
		CXX=${CHOST}-clang++-${version_clang}
		NM=llvm-nm
		RANLIB=llvm-ranlib
		strip-unsupported-flags
	fi
	tc-export AR CC CXX NM RANLIB

	local CMAKE_BUILD_TYPE=""

	if use debug ; then
		CMAKE_BUILD_TYPE="Debug"
	else
		CMAKE_BUILD_TYPE="Release"
	fi

	local -a mycmakeargs=(
		-DCCACHE="OFF"
		-DGIT_HASH="OFF"

		-DUSE_MIMALLOC="OFF"
		-DINSTALL_LICENSE="OFF"
		-DINSTALL_CADICAL="OFF"

		-DLEAN_EXTRA_CXX_FLAGS="${CXXFLAGS}"
		-DLEAN_EXTRA_LINKER_FLAGS="${LDFLAGS}"
		-DLEAN_EXTRA_MAKE_OPTS="-s 262144"
		-DLEANC_EXTRA_FLAGS="${CFLAGS}"
	)
	cmake_src_configure
}

src_compile() {
	# Note: `ulimit -s 30000000` (~30 GB) causes ld.lld to abort with
	# std::system_error: Resource temporarily unavailable, because glibc uses
	# RLIMIT_STACK as the default stack size for new pthreads — each lld
	# worker thread then tries to mmap a 30 GB stack, which the kernel
	# rejects under memory pressure. `unlimited` makes glibc fall back to
	# the architecture default (~8 MB) for new threads while still allowing
	# the main thread to grow as needed for lean's deep recursion.
	ulimit -s unlimited || eerror "Failed to set required ulimit. Build may fail!"

	cmake_src_compile
}

src_install() {
	cmake_src_install

	if ! use source ; then
		rm -r "${ED}/usr/src" || die
	fi
}
