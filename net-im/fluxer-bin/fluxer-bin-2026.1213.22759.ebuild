# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit desktop optfeature xdg

DESCRIPTION="Free and open source instant messaging and VoIP chat app"
HOMEPAGE="https://fluxer.app/ https://github.com/fluxerapp/fluxer"
SRC_URI="https://github.com/fluxerapp/fluxer/releases/download/fluxer-desktop-stable%40${PV}/Fluxer-${PV}-linux-x64.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/Fluxer-${PV}-linux-x64"

LICENSE="AGPL-3 BSD MIT"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="mirror strip test"
QA_PREBUILT="opt/fluxer/*"

RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/libfido2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	media-video/pipewire
	net-print/cups
	sys-apps/dbus
	virtual/libudev
	x11-libs/cairo
	x11-libs/gtk+:3[X]
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
"

src_install() {
	local size
	for size in 16 24 32 48 64 128 256 512; do
		newicon -s ${size} resources/icons/${size}x${size}.png fluxer.png
	done
	domenu "${FILESDIR}"/app.fluxer.FluxerDesktop.desktop

	# doins would drop the execute bits on the bundled binaries.
	dodir /opt/fluxer
	cp -a . "${ED}"/opt/fluxer/ || die
	fperms 4711 /opt/fluxer/chrome-sandbox
	dosym ../../opt/fluxer/fluxer /usr/bin/fluxer
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "opening links in the default browser" x11-misc/xdg-utils
	optfeature "tray icon support" dev-libs/libayatana-appindicator
	optfeature "screen sharing under Wayland" sys-apps/xdg-desktop-portal
}
