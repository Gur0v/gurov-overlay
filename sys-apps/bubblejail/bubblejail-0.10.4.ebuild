# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

inherit meson optfeature python-single-r1

DESCRIPTION="Bubblewrap-based sandboxing for desktop applications"
HOMEPAGE="https://github.com/igo95862/bubblejail"
SRC_URI="https://github.com/igo95862/${PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="!test? ( test )"

PYTHON_LIBS='
	dev-python/cattrs[${PYTHON_USEDEP}]
	dev-python/lxns[${PYTHON_USEDEP}]
	dev-python/pyxdg[${PYTHON_USEDEP}]
	dev-python/tomli-w[${PYTHON_USEDEP}]
'

RDEPEND="
	${PYTHON_DEPS}
	>=sys-apps/bubblewrap-0.5.0
	sys-apps/xdg-dbus-proxy
	sys-libs/libseccomp
	$(python_gen_cond_dep "${PYTHON_LIBS}
		dev-python/pyqt6[gui,widgets,\${PYTHON_USEDEP}]")
"
BDEPEND="
	app-text/scdoc
	$(python_gen_cond_dep "${PYTHON_LIBS}
		dev-python/jinja2[\${PYTHON_USEDEP}]")
"

src_configure() {
	local emesonargs=(
		# Upstream installs the Python package outside site-packages by
		# default and adds that directory to the launchers' sys.path.
		-Dpython.purelibdir="$(python_get_sitedir)"
	)
	meson_src_configure
}

src_test() {
	local -x PYTHONPATH=${S}/src
	"${EPYTHON}" -m unittest discover -s test -t . || die
}

src_install() {
	meson_src_install
	python_fix_shebang "${ED}"/usr/bin "${ED}"/usr/lib*/bubblejail
	python_optimize
}

pkg_postinst() {
	optfeature "registering sandboxed desktop entries" dev-util/desktop-file-utils
	optfeature "desktop notifications when a sandbox fails to start" x11-libs/libnotify
	optfeature "an alternative networking stack" app-containers/slirp4netns
}
