# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit unpacker xdg

DESCRIPTION="Two-factor authenticator with end-to-end encrypted backups (upstream binary)"
HOMEPAGE="https://ente.io/auth/ https://github.com/ente-io/ente"
SRC_URI="https://github.com/ente-io/ente/releases/download/auth-v${PV}/ente-auth-v${PV}-x86_64.deb"
S="${WORKDIR}"

LICENSE="AGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="strip test"
QA_PREBUILT="opt/enteauth/enteauth opt/enteauth/lib/*"

BDEPEND="app-arch/zstd"
RDEPEND="
	!app-misc/ente-auth
	app-crypt/libsecret
	dev-db/sqlite
	dev-libs/ayatana-ido
	dev-libs/libayatana-appindicator
	media-libs/libepoxy
	net-misc/curl
	sys-auth/polkit
	x11-libs/gtk+:3
	x11-libs/libX11
"

src_unpack() {
	unpack_deb "${A}"
}

src_install() {
	dodir /opt /usr/bin
	cp -a usr/share/enteauth "${ED}/opt/" || die
	# The desktop build does not use this JNI shim, which requires libjvm.
	rm "${ED}/opt/enteauth/lib/libdartjni.so" || die
	dosym -r /opt/enteauth/enteauth /usr/bin/enteauth

	insinto /usr/share
	doins -r usr/share/{applications,icons,metainfo}
}
