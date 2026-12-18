# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

PYTHON_COMPAT=( python3_{11..14} )

inherit cmake python-single-r1

MY_PN="LIEF"

DESCRIPTION="Python library to parse, modify and abstract ELF, PE and Mach-O formats"
HOMEPAGE="https://lief.re/ https://github.com/lief-project/LIEF"
SRC_URI="https://github.com/lief-project/${MY_PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.gh.tar.gz"
S="${WORKDIR}/${MY_PN}-${PV}"

# Bundled from third-party/ and statically linked: mbedtls (Apache-2.0 or
# GPL-2+), frozen (Apache-2.0), tl-expected (CC0-1.0) and tcb-span (Boost-1.0).
# Gentoo has no mbedtls 4 and no packages for the other three. nanobind is
# bundled too: the bindings don't compile against nanobind 3.
LICENSE="Apache-2.0 CC0-1.0 Boost-1.0 || ( Apache-2.0 GPL-2+ )"
SLOT="0"
KEYWORDS="~amd64"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

DEPEND="
	${PYTHON_DEPS}
	dev-cpp/nlohmann_json
	dev-libs/spdlog
	dev-libs/utfcpp
"
RDEPEND="${PYTHON_DEPS}"
BDEPEND="${PYTHON_DEPS}"

src_configure() {
	local mycmakeargs=(
		-DBUILD_SHARED_LIBS=OFF
		-DLIEF_PYTHON_API=ON
		-DLIEF_C_API=OFF
		-DLIEF_EXAMPLES=OFF
		-DLIEF_TESTS=OFF
		-DLIEF_USE_CCACHE=OFF
		-DLIEF_INSTALL=OFF
		-DLIEF_USE_MELKOR=OFF
		-DLIEF_EXTERNAL_SPDLOG=ON
		-DLIEF_OPT_NLOHMANN_JSON_EXTERNAL=ON
		-DLIEF_OPT_UTFCPP_EXTERNAL=ON
		-DPython_EXECUTABLE="${PYTHON}"
	)

	cmake_src_configure
}

src_install() {
	python_domodule api/python/lief
	python_moduleinto lief
	python_domodule "${BUILD_DIR}"/api/python/_lief*.so
	python_optimize
}
