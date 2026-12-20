# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

# Upstream does not support in-source builds.
VERIFY_SIG_OPENPGP_KEY_PATH=/usr/share/openpgp-keys/gnupg.asc
inherit flag-o-matic out-of-source verify-sig

DESCRIPTION="GnuPG Made Easy, a library for making GnuPG easier to use"
HOMEPAGE="https://www.gnupg.org/related_software/gpgme"
SRC_URI="
	mirror://gnupg/gpgme/${P}.tar.bz2
	verify-sig? ( mirror://gnupg/gpgme/${P}.tar.bz2.sig )
"

LICENSE="GPL-2 LGPL-2.1"
# Keep in step with ::gentoo; check the ABI on every bump.
SLOT="1/45.0"
KEYWORDS="~amd64"
IUSE="common-lisp static-libs"
# The test suite starts GnuPG daemons and needs a long, writable socket path.
RESTRICT="test"

# Gentoo's gpgme requires app-alternatives/gpg[reference] or [freepg], which
# rules out the Sequoia gpg this system uses. Any gpg alternative will do here.
RDEPEND="
	app-alternatives/gpg
	>=dev-libs/libassuan-2.5.3:=
	>=dev-libs/libgpg-error-1.46-r1:=
"
DEPEND="${RDEPEND}"
BDEPEND="verify-sig? ( sec-keys/openpgp-keys-gnupg )"

my_src_configure() {
	append-lfs-flags

	local econfargs=(
		--enable-languages="$(usev common-lisp cl)"
		$(use_enable static-libs static)
		GPGRT_CONFIG="${ESYSROOT}/usr/bin/${CHOST}-gpgrt-config"
	)

	ECONF_SOURCE="${S}" econf "${econfargs[@]}"
}

my_src_install() {
	emake DESTDIR="${D}" install
	find "${ED}" -name '*.la' -delete || die
}
