# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=poetry
PYTHON_COMPAT=( python3_{11..14} )
inherit distutils-r1

MY_PN="pySigma"
MY_P="${MY_PN}-${PV}"

DESCRIPTION="Sigma detection rule parsing, processing and conversion library"
HOMEPAGE="https://github.com/SigmaHQ/pySigma
	https://pypi.org/project/pysigma/"
# Poetry's default sdist drops tests/ - the PyPI tarball carries only the
# sigma/ tree, LICENSE, README and pyproject.toml. Fetch the GitHub tag so the
# test suite is actually available.
SRC_URI="https://github.com/SigmaHQ/${MY_PN}/archive/refs/tags/v${PV}.tar.gz
	-> ${MY_P}.gh.tar.gz"
S="${WORKDIR}/${MY_P}"

LICENSE="LGPL-2.1"
SLOT="0"
KEYWORDS="~amd64"

# types-pyyaml and diskcache-stubs are upstream dependencies too, but they are
# PEP 561 stub packages consumed only by mypy - nothing imports them at
# runtime, so they are omitted here per Gentoo convention.
RDEPEND="
	>=dev-python/diskcache-5.6.3[${PYTHON_USEDEP}]
	>=dev-python/jinja2-3.1.6[${PYTHON_USEDEP}]
	>=dev-python/jq-1.6[${PYTHON_USEDEP}]
	>=dev-python/packaging-26.0[${PYTHON_USEDEP}]
	>=dev-python/pyparsing-3.2.5[${PYTHON_USEDEP}]
	>=dev-python/pyyaml-6.0.3[${PYTHON_USEDEP}]
	>=dev-python/requests-2.32.5[${PYTHON_USEDEP}]
	>=dev-python/typing-extensions-4.15.0[${PYTHON_USEDEP}]
"

# Nothing here needs a pytest plugin; upstream's pytest-cov/pytest-mypy dev
# dependencies are not wanted for a package build.
EPYTEST_PLUGINS=()
distutils_enable_tests pytest

# Upstream missed the "online" marker on these three: they reach pypi.org or
# raw.githubusercontent.com indirectly, via SigmaPlugin.is_compatible() and
# SigmaPluginDirectory.default_plugin_directory().
EPYTEST_DESELECT=(
	tests/test_plugins.py::test_sigma_plugin_version_compatible
	tests/test_plugins.py::test_sigma_plugin_directory_default
	tests/test_plugins.py::test_sigma_plugin_directory_get_plugins_compatible
)

python_test() {
	# Upstream marks every test that reaches out to the MITRE ATT&CK data set
	# or the pySigma plugin directory with the "online" marker. None of those
	# can work under FEATURES=network-sandbox.
	epytest -m "not online"
}
