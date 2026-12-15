# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit unpacker xdg

DESCRIPTION="Anthropic's Claude desktop application"
HOMEPAGE="https://claude.com/download"
SRC_URI="https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${PV}_amd64.deb"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64"
IUSE="elibc_glibc"
REQUIRED_USE="elibc_glibc"
RESTRICT="bindist mirror strip"

RDEPEND="
	>=sys-libs/glibc-2.34
	app-accessibility/at-spi2-core
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa[opengl]
	media-video/pipewire
	net-print/cups
	sys-apps/dbus
	sys-apps/xdg-desktop-portal
	sys-libs/libcap-ng
	sys-libs/libseccomp
	sys-apps/util-linux
	virtual/udev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libnotify
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
	|| ( sys-apps/xdg-desktop-portal-gtk sys-apps/xdg-desktop-portal-gnome kde-plasma/xdg-desktop-portal-kde )
"

BDEPEND="$(unpacker_src_uri_depends)"

src_install() {
	# Keep the vendor layout and modes, including the non-setuid sandbox helper.
	dodir /usr/lib
	cp -pPR usr/lib/claude-desktop "${ED}/usr/lib/" || die
	dosym -r /usr/lib/claude-desktop/claude-desktop /usr/bin/claude-desktop

	insinto /usr/share
	doins -r usr/share/applications usr/share/icons usr/share/pixmaps
	insinto /usr/share/mime/packages
	doins usr/lib/claude-desktop/resources/linux-mime/com.anthropic.Claude.xml
	dodoc usr/share/doc/claude-desktop/copyright
}
