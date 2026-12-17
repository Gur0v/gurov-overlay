# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit kernel-install unpacker

MY_KV="${PV}-x64v3-xanmod1"
MY_BUILD="0~20261214.g1c23b3f"
MY_BASE="https://sourceforge.net/projects/xanmod/files/releases/lts/${PV}-xanmod1/${PV}-x64v3-xanmod1"
MY_IMAGE="linux-image-${MY_KV}_${MY_KV}-${MY_BUILD}_amd64.deb"
MY_HEADERS="linux-headers-${MY_KV}_${MY_KV}-${MY_BUILD}_amd64.deb"

DESCRIPTION="Pre-built XanMod LTS kernel, x86-64-v3 build"
HOMEPAGE="https://xanmod.org/"
SRC_URI="
	${MY_BASE}/${MY_IMAGE}/download -> ${MY_IMAGE}
	${MY_BASE}/${MY_HEADERS}/download -> ${MY_HEADERS}
"
S="${WORKDIR}"

KEYWORDS="-* ~amd64"
RESTRICT+=" mirror strip"

KV_FULL="${MY_KV}"
QA_PREBUILT="*"

src_unpack() {
	local deb
	for deb in "${MY_IMAGE}" "${MY_HEADERS}"; do
		unpack_deb "${DISTDIR}/${deb}"
	done
}

src_install() {
	local rel_kernel_dir="/usr/src/linux-${KV_FULL}"
	local kernel_dir="${ED}${rel_kernel_dir}"

	dodir /usr/src
	mv "usr/src/linux-headers-${KV_FULL}" "${kernel_dir}" || die
	mv lib "${ED}"/ || die

	# The headers tree stands in for the source tree, as in gentoo-kernel-bin.
	install -Dm644 "boot/vmlinuz-${KV_FULL}" \
		"${kernel_dir}/$(dist-kernel_get_image_path)" || die
	install -m644 "boot/System.map-${KV_FULL}" "${kernel_dir}/System.map" || die
	echo "${CATEGORY}/${PF}:${SLOT}" > "${kernel_dir}/dist-kernel" || die

	rm "${ED}/lib/modules/${KV_FULL}/build" || die
	dosym "../../../usr/src/linux-${KV_FULL}" "/lib/modules/${KV_FULL}/build"
	dosym "../../../usr/src/linux-${KV_FULL}" "/lib/modules/${KV_FULL}/source"
	dosym "../../../usr/src/linux-${KV_FULL}/System.map" "/lib/modules/${KV_FULL}/System.map"

	# Modules are signed with the build's ephemeral key; stripping breaks that.
	dostrip -x /lib/modules
}
