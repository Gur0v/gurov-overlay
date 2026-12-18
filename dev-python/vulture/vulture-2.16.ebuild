# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{11..14} )

inherit distutils-r1

DESCRIPTION="Find dead Python code"
HOMEPAGE="https://github.com/jendrikseipp/vulture"
SRC_URI="https://github.com/jendrikseipp/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

src_prepare() {
	# stop the release tooling dir from installing as a top-level "dev" package
	sed -i 's/exclude = \["tests", "tests.\*"\]/exclude = ["dev", "dev.*", "tests", "tests.*"]/' pyproject.toml || die
	distutils-r1_src_prepare
}

python_test() {
	# upstream addopts require pytest-cov
	epytest -o addopts=
}
