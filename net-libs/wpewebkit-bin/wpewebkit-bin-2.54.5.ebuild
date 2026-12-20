# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit unpacker

MY_REV="1"
MY_BASE="https://deb.debian.org/debian/pool/main/w/wpewebkit"
MY_LIB="libwpewebkit-2.0-1_${PV}-${MY_REV}_amd64.deb"
MY_DEV="libwpewebkit-2.0-dev_${PV}-${MY_REV}_amd64.deb"
MY_DRIVER="wpewebkit-webdriver_${PV}-${MY_REV}_amd64.deb"
MY_LIBEXEC="usr/lib/x86_64-linux-gnu/wpe-webkit-2.0"

DESCRIPTION="WPE WebKit engine, repackaged from Debian's binary build"
HOMEPAGE="https://wpewebkit.org/"
SRC_URI="
	${MY_BASE}/${MY_LIB}
	${MY_BASE}/${MY_DEV}
	${MY_BASE}/${MY_DRIVER}
"
S="${WORKDIR}"

LICENSE="LGPL-2+ BSD"
SLOT="2.0"
KEYWORDS="-* ~amd64"
RESTRICT="mirror strip"

# Built on Debian against these exact sonames, so the subslots are pinned.
RDEPEND="
	app-accessibility/at-spi2-core:2
	app-text/enchant:2
	dev-db/sqlite:3
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/hyphen
	dev-libs/icu:0/78
	dev-libs/libgcrypt:0/20
	dev-libs/libgpg-error
	dev-libs/libinput:0/10
	dev-libs/libtasn1
	dev-libs/libxml2:2/16
	dev-libs/libxslt
	dev-libs/wayland
	>=gui-libs/libwpe-1.14
	gui-libs/wpebackend-fdo
	media-libs/fontconfig
	media-libs/freetype:2
	media-libs/gst-plugins-base:1.0[opengl]
	media-libs/gstreamer:1.0
	media-libs/harfbuzz[icu]
	media-libs/lcms:2
	media-libs/libavif
	media-libs/libepoxy
	media-libs/libjpeg-turbo
	>=media-libs/libjxl-0.13:0/0.13
	media-libs/libpng:0/16
	media-libs/libwebp:0/7
	media-libs/mesa
	net-libs/libsoup:3.0
	sys-apps/bubblewrap
	sys-apps/systemd
	sys-apps/xdg-dbus-proxy
	sys-libs/libseccomp
	virtual/zlib:=
	x11-libs/libdrm
	x11-libs/libxkbcommon
"
# Same files as the source build.
RDEPEND+="!net-libs/wpewebkit:2.0"

QA_PREBUILT="*"

src_unpack() {
	local deb
	for deb in "${MY_LIB}" "${MY_DEV}" "${MY_DRIVER}"; do
		unpack_deb "${DISTDIR}/${deb}"
	done
}

src_prepare() {
	default
	# Debian's multiarch libdir does not exist here.
	sed -i 's|/usr/lib/x86_64-linux-gnu|/usr/lib64|' \
		usr/lib/x86_64-linux-gnu/pkgconfig/*.pc || die
	gunzip usr/share/man/man1/WPEWebDriver.1.gz || die
}

src_install() {
	# The helper processes are looked up at the path compiled into the library.
	exeinto "/${MY_LIBEXEC}"
	doexe "${MY_LIBEXEC}"/{MiniBrowser,WPEGPUProcess,WPENetworkProcess,WPEWebProcess}
	exeinto "/${MY_LIBEXEC}/injected-bundle"
	doexe "${MY_LIBEXEC}/injected-bundle/libWPEInjectedBundle.so"

	dolib.so usr/lib/x86_64-linux-gnu/libWPEWebKit-2.0.so.1.*
	dosym "$(basename usr/lib/x86_64-linux-gnu/libWPEWebKit-2.0.so.1.*)" /usr/lib64/libWPEWebKit-2.0.so.1
	dosym libWPEWebKit-2.0.so.1 /usr/lib64/libWPEWebKit-2.0.so

	insinto /usr/lib64/pkgconfig
	doins usr/lib/x86_64-linux-gnu/pkgconfig/*.pc

	insinto /usr
	doins -r usr/include
	insinto /usr/share
	doins -r usr/share/wpe-webkit-2.0

	dobin usr/bin/WPEWebDriver
	doman usr/share/man/man1/WPEWebDriver.1
}
