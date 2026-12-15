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

BDEPEND="
	app-arch/xz-utils
	dev-util/patchelf
"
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

src_prepare() {
	default

	# The bundled ICU has the soname of the system one but exports _78-suffixed
	# symbols. Once loaded it is reused by the system libxml2 that Mesa's LLVM
	# pulls in, which leaves Mesa without GLX configs and makes Viber abort with
	# "Could not initialize GLX". Give the bundled copy its own soname.
	local lib f
	for lib in libicuuc libicui18n libicudata; do
		mv "opt/viber/lib/${lib}.so.78" "opt/viber/lib/${lib}-viber.so.78" || die
		patchelf --set-soname "${lib}-viber.so.78" "opt/viber/lib/${lib}-viber.so.78" || die
	done
	while IFS= read -r -d '' f; do
		patchelf \
			--replace-needed libicuuc.so.78 libicuuc-viber.so.78 \
			--replace-needed libicui18n.so.78 libicui18n-viber.so.78 \
			--replace-needed libicudata.so.78 libicudata-viber.so.78 \
			"${f}" || die
	done < <(find opt/viber -type f \( -name '*.so*' -o -name Viber -o -name QtWebEngineProcess \) \
		-exec sh -c 'readelf -d "$1" 2>/dev/null | grep -q "NEEDED.*libicu\(uc\|i18n\|data\)\.so\.78"' _ {} \; -print0)
}

src_install() {
	dodir /opt
	cp -a opt/viber "${ED}/opt/" || die

	dosym -r /opt/viber/Viber /usr/bin/viber

	insinto /usr/share
	doins -r usr/share/{applications,icons,metainfo,pixmaps,viber}
}
