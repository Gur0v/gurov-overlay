# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

DESCRIPTION="Standalone tool that sets up the gpg trust anchor for Gentoo binpkgs"
HOMEPAGE="https://github.com/projg2/getuto"
SRC_URI="https://github.com/projg2/getuto/archive/refs/tags/${P}.tar.gz"
S="${WORKDIR}/${PN}-${P}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

# Gentoo requires app-alternatives/gpg[reference] or [freepg] because Sequoia's
# gpg lacks --lsign-key (sequoia-chameleon-gnupg work item 152). Any gpg
# alternative is accepted here, so key setup may fail with Sequoia. Drop this
# package once that is fixed upstream.
RDEPEND="
	app-alternatives/gpg
	dev-libs/openssl
	sec-keys/openpgp-keys-gentoo-release
	sys-apps/gentoo-functions
"

src_install() {
	dobin getuto
}
