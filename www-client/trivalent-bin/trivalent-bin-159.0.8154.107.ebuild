# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

RPM_COMPRESS_TYPE="zstd"
inherit rpm xdg

DESCRIPTION="Hardened Chromium for desktop Linux, inspired by Vanadium"
HOMEPAGE="https://github.com/secureblue/Trivalent"

MY_P="${PV}-449345.x86_64.rpm"
SRC_URI="
	https://repo.secureblue.dev/Packages/trivalent-${MY_P}
	qt6? ( https://repo.secureblue.dev/Packages/trivalent-qt6-ui-${MY_P} )
"
S="${WORKDIR}"

LICENSE="BSD LGPL-2.1+ Apache-2.0 IJG MIT GPL-2+ ISC openssl || ( MPL-1.1 GPL-2 LGPL-2 )"
SLOT="0"
KEYWORDS="~amd64"
IUSE="qt6"
RESTRICT="bindist mirror strip test"

RDEPEND="
	>=app-accessibility/at-spi2-core-2.46.0:2
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/libffi
	dev-libs/nspr
	dev-libs/nss
	media-fonts/liberation-fonts
	media-libs/alsa-lib
	media-libs/libpulse
	media-libs/libva
	media-libs/mesa[gbm(+)]
	media-video/pipewire
	net-print/cups
	sys-apps/bubblewrap
	sys-apps/dbus
	sys-apps/pciutils
	virtual/libudev
	x11-libs/cairo
	x11-libs/libdrm
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
	|| (
		gui-libs/gtk:4[X]
		x11-libs/gtk+:3[X]
	)
	qt6? ( dev-qt/qtbase:6[gui,widgets] )
"

QA_PREBUILT="usr/lib64/trivalent/*"

src_install() {
	# Paths under /usr/lib64/trivalent are hardcoded in the launcher.
	rm -r usr/bin usr/share/user-tmpfiles.d || die

	mv usr/share/doc/trivalent usr/share/doc/${PF} || die

	insinto /
	doins -r usr etc

	fperms +x /usr/lib64/trivalent/{trivalent,trivalent.sh,chrome_crashpad_handler}
	dosym -r /usr/lib64/trivalent/trivalent.sh /usr/bin/trivalent

	keepdir /etc/trivalent/{policies/managed,policies/recommended,trivalent.conf.d}
}
