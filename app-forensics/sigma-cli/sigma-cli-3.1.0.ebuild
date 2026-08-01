# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=poetry
PYTHON_COMPAT=( python3_{11..14} )
inherit distutils-r1

DESCRIPTION="Sigma command line interface for rule conversion, checking and analysis"
HOMEPAGE="https://github.com/SigmaHQ/sigma-cli
	https://pypi.org/project/sigma-cli/"
# As with dev-python/pysigma, the PyPI sdist has no tests/ - use the GitHub tag.
SRC_URI="https://github.com/SigmaHQ/${PN}/archive/refs/tags/v${PV}.tar.gz
	-> ${P}.gh.tar.gz"

LICENSE="LGPL-2.1+"
SLOT="0"
KEYWORDS="~amd64"

# sigma-cli and pysigma both install into the same PEP 420 namespace package
# (sigma/), neither shipping an __init__.py, so they merge rather than collide.
RDEPEND="
	>=dev-python/click-8.3.1[${PYTHON_USEDEP}]
	>=dev-python/colorama-0.4.6[${PYTHON_USEDEP}]
	>=dev-python/prettytable-3.17.0[${PYTHON_USEDEP}]
	>=dev-python/pysigma-1.3.0[${PYTHON_USEDEP}]
	<dev-python/pysigma-2.0.0[${PYTHON_USEDEP}]
"

# No pytest plugin is needed once the coverage addopts are stripped below.
EPYTEST_PLUGINS=()
distutils_enable_tests pytest

src_prepare() {
	distutils-r1_src_prepare

	# Coverage is not wanted for a package build and dev-python/pytest-cov is
	# not pulled in as a test dependency.
	sed -e '/addopts/d' -i pyproject.toml || die
}

python_test() {
	# tests/test_plugin.py queries the online plugin directory and its
	# install/uninstall cases shell out to `pip` against the live site-packages.
	local EPYTEST_IGNORE=( tests/test_plugin.py )

	# These exercise the `analyze attack` and `check` commands, both of which
	# pull the MITRE ATT&CK / D3FEND data sets over the network through
	# sigma.data.mitre_attack. Upstream has no offline fixture or marker for
	# them, so they cannot run under FEATURES=network-sandbox.
	local EPYTEST_DESELECT=(
		tests/test_analyze.py::test_attack_generate
		tests/test_analyze.py::test_attack_generate_max_value
		tests/test_analyze.py::test_attack_generate_min_value
		tests/test_analyze.py::test_attack_generate_max_color
		tests/test_analyze.py::test_attack_generate_min_color
		tests/test_analyze.py::test_attack_generate_no_subtechniques
		tests/test_analyze.py::test_attack_invalid_rule
		tests/test_check.py::test_check_valid
		tests/test_check.py::test_check_stdin
		tests/test_check.py::test_check_cli_generates_junitxml
	)

	epytest
}
