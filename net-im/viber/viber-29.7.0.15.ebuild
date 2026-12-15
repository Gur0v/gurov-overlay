# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit unpacker xdg

DESCRIPTION="Free and secure calls and messages (upstream binary)"
HOMEPAGE="https://www.viber.com/"
# Upstream publishes no versioned URL. A new release changes this file, so the
# Manifest will fail to verify until the ebuild is bumped.
SRC_URI="https://download.cdn.viber.com/cdn/desktop/Linux/viber.deb -> ${P}.deb"
S="${WORKDIR}"

# Qt, Qt WebEngine, ffmpeg, OpenSSL, curl, ICU, dav1d, libwebp, thorvg and
# libxcb-cursor/util ship inside the package and are used from /opt/viber/lib.
LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="bindist mirror strip test"
QA_PREBUILT="opt/viber/*"

BDEPEND="app-arch/xz-utils"
RDEPEND="
	app-arch/brotli
	app-arch/bzip2
	app-arch/zstd
	app-crypt/mit-krb5
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	dev-libs/wayland
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/freetype
	media-libs/libglvnd
	media-libs/libpng:0=
	media-libs/libpulse
	media-libs/libva
	media-libs/mesa[gbm(+)]
	sys-apps/dbus
	virtual/libudev
	virtual/zlib
	x11-libs/libICE
	x11-libs/libSM
	x11-libs/libX11
	x11-libs/libXScrnSaver
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libXtst
	x11-libs/libdrm
	x11-libs/libxcb
	x11-libs/libxkbcommon[X]
	x11-libs/libxkbfile
	x11-libs/xcb-util-image
	x11-libs/xcb-util-keysyms
	x11-libs/xcb-util-renderutil
	x11-libs/xcb-util-wm
	x11-misc/xdg-utils
"

src_unpack() {
	unpack_deb "${DISTDIR}/${P}.deb"
}

src_install() {
	dodir /opt
	cp -a opt/viber "${ED}/opt/" || die

	# The bundled Qt aborts on the native Wayland platform with "Viber needs
	# OpenGL: neither GLX nor EGL is available". It runs through XWayland.
	cat > "${T}/viber" <<-'EOF' || die
	#!/bin/sh
	export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-xcb}"
	exec /opt/viber/Viber "$@"
	EOF
	dobin "${T}/viber"

	insinto /usr/share
	doins -r usr/share/{applications,icons,metainfo,pixmaps,viber}
	sed -i 's:^Exec=/opt/viber/Viber:Exec=viber:' "${ED}"/usr/share/applications/viber.desktop || die
}
