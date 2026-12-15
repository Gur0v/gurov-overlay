# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

ECM_TEST=true
KFMIN=6.10
inherit ecm optfeature toolchain-funcs

DESCRIPTION="Audio effects and processing tools for PipeWire applications"
HOMEPAGE="https://github.com/wwmm/easyeffects"
SRC_URI="https://github.com/wwmm/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-cpp/tbb:=
	dev-libs/kirigami-addons:6
	dev-qt/qtbase:6[dbus,gui,network,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtgraphs:6
	>=kde-frameworks/kcolorscheme-${KFMIN}:6
	>=kde-frameworks/kconfig-${KFMIN}:6
	>=kde-frameworks/kconfigwidgets-${KFMIN}:6
	>=kde-frameworks/kcoreaddons-${KFMIN}:6
	>=kde-frameworks/ki18n-${KFMIN}:6
	>=kde-frameworks/kiconthemes-${KFMIN}:6
	>=kde-frameworks/kirigami-${KFMIN}:6
	>=kde-frameworks/qqc2-desktop-style-${KFMIN}:6
	media-libs/libbs2b
	>=media-libs/libebur128-1.2.6:=
	media-libs/libmysofa:=
	media-libs/libsndfile:=
	media-libs/libsoundtouch:=
	>=media-libs/lilv-0.24:=
	media-libs/rnnoise:=
	media-libs/speexdsp:=
	media-libs/webrtc-audio-processing:2=
	>=media-libs/zita-convolver-3.0.0:=
	>=media-video/pipewire-1.0.6:=[sound-server]
	sci-libs/fftw:3.0=
	sci-libs/gsl:=
"
DEPEND="${RDEPEND}
	dev-cpp/nlohmann_json
	media-libs/ladspa-sdk
"
BDEPEND="
	>=dev-build/cmake-3.28
	sys-devel/gettext
	virtual/pkgconfig
"

src_configure() {
	local libcxx=OFF
	[[ $(tc-get-cxx-stdlib) == libc++ ]] && libcxx=ON

	local mycmakeargs=(
		-DENABLE_LIBPORTAL=OFF
		-DENABLE_LIBCPP_WORKAROUNDS=${libcxx}
		-DENABLE_RNNOISE=ON
	)
	ecm_src_configure
}

pkg_postinst() {
	ecm_pkg_postinst

	optfeature_header "Install optional audio plugins:"
	optfeature "limiter, exciter and bass enhancer" media-plugins/calf
	optfeature "equalizer, compressor, delay and loudness" media-libs/lsp-plugins
	optfeature "maximizer" media-plugins/zam-plugins
	optfeature "bass loudness" media-plugins/mda-lv2
	optfeature "noise removal" 'media-sound/deep-filter[ladspa]'
}
