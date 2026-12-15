# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit desktop optfeature xdg

DESCRIPTION="All-in-one voice and text chat for gamers"
HOMEPAGE="https://discord.com/"
SRC_URI="https://dl.discordapp.net/apps/linux/${PV}/${P}.tar.gz"
S="${WORKDIR}/Discord"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="bindist mirror strip test"
QA_PREBUILT="opt/discord/*"

RDEPEND="
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	net-print/cups
	sys-apps/dbus
	x11-libs/gtk+:3
	x11-libs/libXScrnSaver
	x11-libs/libdrm
	x11-libs/libnotify
	x11-libs/libxkbcommon
	x11-libs/libxshmfence
	x11-themes/hicolor-icon-theme
"

src_install() {
	# The launcher reads launcher.conf next to its resolved path and downloads
	# the application into ~/.config/discord on first run.
	exeinto /opt/discord
	doexe discord updater_bootstrap
	insinto /opt/discord
	doins launcher.conf
	dosym -r /opt/discord/discord /usr/bin/discord

	domenu discord.desktop
	doicon -s 256 discord.png
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "PulseAudio support" media-libs/libpulse
	optfeature "systray indicator support" dev-libs/libayatana-appindicator
	optfeature "opening URLs and files" x11-misc/xdg-utils
}
