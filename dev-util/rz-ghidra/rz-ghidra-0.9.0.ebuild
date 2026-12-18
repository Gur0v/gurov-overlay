# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit cmake

DESCRIPTION="Ghidra decompiler and Sleigh disassembler integration for Rizin"
HOMEPAGE="https://github.com/rizinorg/rz-ghidra"
SRC_URI="https://github.com/rizinorg/rz-ghidra/releases/download/v${PV}/rz-ghidra-src-v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/rz-ghidra"

# The Ghidra decompiler and Sleigh specs are Apache-2.0.
LICENSE="LGPL-3 Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="cutter"

DEPEND="
	dev-libs/pugixml
	=dev-util/rizin-0.9*:=
	virtual/zlib:=
	cutter? (
		>=dev-util/cutter-2.5.0
		dev-qt/qtbase:6[gui,widgets]
	)
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

src_configure() {
	local mycmakeargs=(
		-DBUILD_CUTTER_PLUGIN=$(usex cutter)
		-DUSE_SYSTEM_PUGIXML=ON
		-DUSE_SYSTEM_ZLIB=ON
	)
	use cutter && mycmakeargs+=(
		-DCUTTER_INSTALL_PLUGDIR="${EPREFIX}/usr/share/rizin/cutter/plugins/native"
	)

	cmake_src_configure
}
