# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit desktop systemd unpacker xdg

DESCRIPTION="Open source remote desktop software (upstream binary)"
HOMEPAGE="https://rustdesk.com/ https://github.com/rustdesk/rustdesk"
SRC_URI="https://github.com/rustdesk/rustdesk/releases/download/${PV}/rustdesk-${PV}-x86_64.deb"
S="${WORKDIR}"

LICENSE="AGPL-3"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="bindist mirror strip test"
QA_PREBUILT="opt/rustdesk/* usr/lib/rustdesk/*"

RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/glib:2
	dev-libs/libayatana-appindicator
	media-libs/fontconfig
	media-libs/gst-plugins-base:1.0
	media-libs/libepoxy
	media-libs/libglvnd
	media-libs/libpulse
	media-libs/libva[drm(+),X]
	media-video/pipewire[gstreamer]
	net-misc/curl
	sys-apps/dbus
	sys-process/procps
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXfixes
	x11-libs/libXtst
	x11-libs/libdrm
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdotool
"

src_prepare() {
	default

	# systemd requires absolute paths in Exec lines.
	sed -i 's:=pkill :=/usr/bin/pkill :' usr/share/rustdesk/files/systemd/rustdesk.service || die
}

src_install() {
	dodir /opt
	cp -a usr/share/rustdesk "${ED}/opt/rustdesk" || die
	rm -r "${ED}/opt/rustdesk/files" || die
	dosym -r /opt/rustdesk/rustdesk /usr/bin/rustdesk

	# The binary loads this library from a fixed path.
	insinto /usr/lib/rustdesk
	insopts -m0755
	doins usr/lib/rustdesk/libdrmtap.so.0.6.1
	dosym libdrmtap.so.0.6.1 /usr/lib/rustdesk/libdrmtap.so.0

	systemd_dounit usr/share/rustdesk/files/systemd/rustdesk.service

	domenu usr/share/applications/rustdesk.desktop usr/share/applications/rustdesk-link.desktop
	doicon -s scalable usr/share/icons/hicolor/scalable/apps/rustdesk.svg
	doicon -s 256 usr/share/icons/hicolor/256x256/apps/rustdesk.png
}
