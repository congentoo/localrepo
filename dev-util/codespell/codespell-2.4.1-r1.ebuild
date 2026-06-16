# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# localrepo fork of dev-util/codespell-2.4.1::gentoo with python3_14 added to
# PYTHON_COMPAT. Upstream 2.4.1 is pure-python and runs on 3.14 fine; the
# gentoo ebuild simply hasn't been bumped. Without this, codespell forces its
# whole build/test dep closure onto python3_13. Drop this fork (and any
# leftover python3_13 pins in etc-portage) once ::gentoo ships a 3.14-capable
# codespell.
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{10..14} pypy3 pypy3_11 )
inherit distutils-r1 pypi

DESCRIPTION="Check text files for common misspellings"
HOMEPAGE="https://pypi.org/project/codespell
	https://github.com/codespell-project/codespell"

# Code licensed under GPL-2, dictionary licensed under CC-BY-SA-3.0
LICENSE="GPL-2 CC-BY-SA-3.0"
SLOT="0"
KEYWORDS="amd64"

BDEPEND="
	test? (
		dev-python/chardet[${PYTHON_USEDEP}]
	)
"

distutils_enable_tests pytest

src_prepare() {
	distutils-r1_src_prepare

	# Remove bundled dictionary
	sed -e '/addopts/d' -i pyproject.toml || die
}
