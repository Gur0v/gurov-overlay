# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit fcaps meson optfeature

DESCRIPTION="Low overhead GPU accelerated screen recorder with instant replay"
HOMEPAGE="https://git.dec05eba.com/gpu-screen-recorder/about/"
SRC_URI="https://dec05eba.com/snapshot/${PN}.git.${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}"

LICENSE="GPL-3 MIT public-domain"
SLOT="0"
KEYWORDS="~amd64"
IUSE="nvidia +pipewire +portal x264"

# libglvnd, mesa and vulkan-loader are loaded with dlopen().
# Vulkan support in ffmpeg is used unconditionally by the sources.
COMMON_DEPEND="
	dev-libs/wayland
	media-libs/libpulse
	media-libs/libva:=
	>=media-video/ffmpeg-6.1:=[opus,vaapi,vulkan,x264?]
	nvidia? ( media-video/ffmpeg[nvenc] )
	pipewire? ( media-video/pipewire:= )
	portal? ( media-video/pipewire:= )
	sys-apps/dbus
	sys-libs/libcap
	x11-libs/libdrm
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXfixes
	x11-libs/libXrandr
"
DEPEND="
	${COMMON_DEPEND}
	dev-util/vulkan-headers
	media-libs/libglvnd[X]
"
RDEPEND="
	${COMMON_DEPEND}
	media-libs/libglvnd[X]
	media-libs/mesa[gbm(+)]
	media-libs/vulkan-loader
	nvidia? ( x11-drivers/nvidia-drivers )
	portal? ( sys-apps/xdg-desktop-portal )
"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
"

# Lets monitor capture work without a password prompt. No setuid fallback.
FILECAPS=( -m 0755 cap_sys_admin usr/bin/gsr-kms-server )

src_configure() {
	local emesonargs=(
		-Dcapabilities=false # set by fcaps instead
		-Dsystemd=true
		$(meson_use nvidia nvidia_suspend_fix)
		$(meson_use pipewire app_audio)
		$(meson_use portal)
		-Dffmpeg_shared=false
		-Dffmpeg_static=false
	)
	meson_src_configure
}

pkg_postinst() {
	fcaps_pkg_postinst

	optfeature "password prompt for monitor capture without USE=filecaps" sys-auth/polkit
	optfeature "MJPEG webcam capture and faster JPEG screenshots" media-libs/libjpeg-turbo
}
