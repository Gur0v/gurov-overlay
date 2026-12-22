# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit meson

DESCRIPTION="ShadowPlay style notifications for GPU Screen Recorder"
HOMEPAGE="https://git.dec05eba.com/gpu-screen-recorder-notification/about/"
SRC_URI="https://dec05eba.com/snapshot/${PN}.git.${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}"

# mgl and mglpp are the author's unreleased libraries, bundled in depends/.
LICENSE="GPL-3 MIT HPND public-domain"
SLOT="0"
KEYWORDS="~amd64"

# libdecor is picked up automatically when installed, so always require it.
# libglvnd is loaded with dlopen().
COMMON_DEPEND="
	dev-libs/glib:2
	dev-libs/wayland
	gui-libs/libdecor
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXrandr
	x11-libs/libXrender
	x11-libs/libxkbcommon
	x11-libs/pango
"
DEPEND="
	${COMMON_DEPEND}
	media-libs/libglvnd[X]
"
RDEPEND="${DEPEND}"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
"
