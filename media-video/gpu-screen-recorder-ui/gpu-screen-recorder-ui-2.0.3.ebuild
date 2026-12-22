# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit fcaps meson optfeature xdg

DESCRIPTION="ShadowPlay style overlay for GPU Screen Recorder"
HOMEPAGE="https://git.dec05eba.com/gpu-screen-recorder-ui/about/"
SRC_URI="https://dec05eba.com/snapshot/${PN}.git.${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}"

# mgl and mglpp are the author's unreleased libraries, bundled in depends/.
# The rest covers picojson, the Wayland protocols and the controller icons.
LICENSE="GPL-3 BSD-2 MIT HPND CC-BY-SA-3.0 CC-BY-4.0 CC0-1.0 public-domain"
SLOT="0"
KEYWORDS="~amd64"

# libdecor is picked up automatically when installed, so always require it.
# libglvnd is also loaded with dlopen().
COMMON_DEPEND="
	dev-libs/glib:2
	dev-libs/wayland
	gui-libs/libdecor
	media-libs/libglvnd[X]
	media-libs/libpulse
	media-libs/libva:=
	>=media-video/ffmpeg-6.1:=[vaapi]
	sys-apps/dbus
	x11-libs/libdrm
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	x11-libs/libXrandr
	x11-libs/libXrender
	x11-libs/libxkbcommon
	x11-libs/pango
"
DEPEND="
	${COMMON_DEPEND}
	sys-kernel/linux-headers
"
RDEPEND="
	${COMMON_DEPEND}
	>=media-video/gpu-screen-recorder-6.2.3
	>=media-video/gpu-screen-recorder-notification-1.3.12
"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
"

# Global hotkeys on Wayland. This lets the helper become root; upstream's
# installer sets the same capability. No setuid fallback.
FILECAPS=( -m 0755 cap_setuid usr/bin/gsr-global-hotkeys )

src_configure() {
	local emesonargs=(
		-Dcapabilities=false # set by fcaps instead
		-Ddesktop-files=true
	)
	meson_src_configure
}

pkg_postinst() {
	fcaps_pkg_postinst
	xdg_pkg_postinst

	optfeature "opening saved files and links" x11-misc/xdg-utils
	elog "Run gsr-ui and press Left Alt+Z to toggle the overlay."
}
