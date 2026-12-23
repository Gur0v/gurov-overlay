# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

DESCRIPTION="GNU coreutils command names provided by uutils"
HOMEPAGE="https://github.com/uutils/coreutils"
S="${WORKDIR}"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="~amd64"
# Both flags only satisfy USE dependencies of other packages.
IUSE="multicall +xattr"
REQUIRED_USE="!multicall"

DEPEND="sys-apps/uutils-coreutils"
RDEPEND="${DEPEND}"

# The commands GNU coreutils 9.12 installs on amd64/glibc.
UU_TOOLS=(
	"["
	arch b2sum base32 base64 basename basenc cat chgrp chmod chown chroot cksum
	comm cp csplit cut date dd df dir dircolors dirname du echo env expand expr
	factor false fmt fold groups head hostid id install join link ln logname ls
	md5sum mkdir mkfifo mknod mktemp mv nice nl nohup nproc numfmt od paste
	pathchk pinky pr printenv printf ptx pwd readlink realpath rm rmdir seq
	sha1sum sha224sum sha256sum sha384sum sha512sum shred shuf sleep sort split
	stat stdbuf stty sum sync tac tail tee test timeout touch tr true truncate
	tsort tty uname unexpand uniq unlink users vdir wc who whoami yes
)

src_compile() {
	"${BROOT}"/usr/bin/uu-dircolors -p > DIR_COLORS || die
}

src_install() {
	local tool missing=()
	for tool in "${UU_TOOLS[@]}"; do
		[[ -e ${ESYSROOT}/usr/bin/uu-${tool} ]] || missing+=( "${tool}" )
		dosym "uu-${tool}" "/usr/bin/${tool}"
	done
	# Never replace GNU coreutils with a partial set.
	[[ ${#missing[@]} -eq 0 ]] || die "uutils lacks: ${missing[*]}"

	insinto /etc
	doins DIR_COLORS
}
