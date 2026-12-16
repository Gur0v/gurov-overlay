# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit unpacker xdg

DESCRIPTION="A full office productivity suite. Binary package"
HOMEPAGE="https://www.libreoffice.org"

MY_PV="${PV%.*}"
MY_BASE="https://download.documentfoundation.org/libreoffice/stable/${PV}/deb/x86_64/LibreOffice_${PV}_Linux_x86-64_deb"

# Gentoo language code[:upstream code]
HELP_LANGS=(
	am ar ast bg bn-IN bn bo bs ca-valencia ca cs da de dz el en-GB en:en-US en-ZA
	eo es et eu fi fr gl gu he hi hr hu id is it ja ka km ko lo lt lv mk nb ne nl
	nn om pl pt-BR pt ro ru si sid sk sl sq sv ta tg tr ug uk vi zh-CN zh-TW
)
UI_LANGS=(
	"${HELP_LANGS[@]}" af as be br brx ckb cy dgo dsb fa fur fy ga gd gug hsb kab
	kk kmr-Latn kn kok ks lb mai ml mn mni mr my nr nso oc or pa:pa-IN rw sa:sa-IN
	sat sd sr-Latn sr ss st sw-TZ szl te th tn ts tt uz ve vec xh zu
)

SRC_URI="${MY_BASE}.tar.gz"
S="${WORKDIR}"

LICENSE="LGPL-3"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="java offlinehelp python"
for _l in "${HELP_LANGS[@]}"; do
	SRC_URI+=" l10n_${_l%%:*}? ( offlinehelp? ( ${MY_BASE}_helppack_${_l##*:}.tar.gz ) )"
done
for _l in "${UI_LANGS[@]}"; do
	[[ ${_l%%:*} != en ]] && SRC_URI+=" l10n_${_l%%:*}? ( ${MY_BASE}_langpack_${_l##*:}.tar.gz )"
	IUSE+=" l10n_${_l%%:*}"
done
unset _l

RESTRICT="bindist mirror strip test"

RDEPEND="
	acct-group/libreoffice
	acct-user/libreoffice
	app-accessibility/at-spi2-core:2
	app-arch/unzip
	app-arch/zip
	app-crypt/mit-krb5
	dev-libs/glib:2
	dev-libs/gobject-introspection
	|| (
		<dev-libs/libxml2-2.14
		dev-libs/libxml2-compat:2
	)
	dev-libs/libxslt
	dev-libs/nspr
	dev-libs/nss
	gnome-base/dconf
	media-fonts/liberation-fonts
	media-libs/fontconfig
	media-libs/freetype
	media-libs/gstreamer:1.0
	media-libs/mesa[egl(+)]
	media-plugins/gst-plugins-meta:1.0
	net-dns/avahi
	net-print/cups
	sys-apps/dbus
	sys-devel/gcc:*
	sys-fs/e2fsprogs
	virtual/libcrypt
	virtual/opengl
	virtual/zlib:=
	x11-libs/cairo[X]
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3[X]
	x11-libs/libICE
	x11-libs/libSM
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXinerama
	x11-libs/libXrandr
	x11-libs/libXrender
	x11-libs/pango
	|| ( x11-misc/xdg-utils kde-plasma/kde-cli-tools )
	java? ( >=virtual/jre-1.8 )
"

QA_PREBUILT="opt/* usr/*"

src_unpack() {
	default

	local debs=() deb
	while IFS= read -r -d '' deb; do
		debs+=( "${deb}" )
	done < <(find "${WORKDIR}" -name '*.deb' -type f \
		! -name 'libobasis*-firebird*' \
		! -name 'libobasis*-kde-integration*' \
		$(use python || echo '! -name libobasis*-python-script-provider*') \
		-print0)
	[[ ${#debs[@]} -gt 0 ]] || die "no .deb files found"

	for deb in "${debs[@]}"; do
		unpack_deb "${deb}"
	done
}

src_install() {
	# the debs install under /opt and /usr/local
	mkdir -p usr || die
	cp -a usr/local/. usr/ || die
	rm -r usr/local || die

	dodir /opt /usr
	cp -a opt/. "${ED}"/opt/ || die
	cp -a usr/. "${ED}"/usr/ || die

	dosym libreoffice${MY_PV} /usr/bin/${PN}

	# Keep revdep-rebuild away from the bundled libraries.
	echo "SEARCH_DIRS_MASK=\"/opt/libreoffice${MY_PV}\"" > "${T}"/50-${PN} || die
	insinto /etc/revdep-rebuild
	doins "${T}"/50-${PN}
}
