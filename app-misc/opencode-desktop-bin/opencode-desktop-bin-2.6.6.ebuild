# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License

EAPI=8

inherit desktop unpacker xdg

DESCRIPTION="OpenCode native desktop client (upstream binary)"
HOMEPAGE="https://opencode.ai https://github.com/anomalyco/opencode"
SRC_URI="https://github.com/anomalyco/opencode/releases/download/v${PV}/opencode-desktop-linux-amd64.deb -> ${P}-amd64.deb"
S="${WORKDIR}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="bindist mirror strip test"
QA_PREBUILT="opt/opencode-desktop/*"

# The app downloads its own browser engine at runtime; these are the
# libraries upstream's .deb declares for it.
RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	x11-libs/cairo
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libdrm
	x11-libs/libxkbcommon
	x11-libs/pango
	dev-libs/wayland
"

src_install() {
	# Upstream puts the binary in /usr/bin/opencode, which would collide
	# with the CLI package. Keep its bin/ and share/ siblings together
	# under /opt so the bundled opencode-cli is found next to it.
	exeinto /opt/opencode-desktop/bin
	doexe usr/bin/opencode
	exeinto /opt/opencode-desktop/share/opencode
	doexe usr/share/opencode/opencode-cli
	insinto /opt/opencode-desktop/share/opencode
	doins usr/share/opencode/opencode-cli.version
	dosym -r /opt/opencode-desktop/bin/opencode /usr/bin/opencode-desktop

	sed -i 's:^Exec=.*:Exec=/usr/bin/opencode-desktop %u:' usr/share/applications/ai.opencode.desktop.desktop || die
	domenu usr/share/applications/ai.opencode.desktop.desktop

	local size
	for size in 16 22 24 32 48 64 128 256 512; do
		doicon -s ${size} usr/share/icons/hicolor/${size}x${size}/apps/opencode.png
	done

	dodoc usr/share/doc/opencode/{LICENSE,THIRD_PARTY_NOTICES.md}
}
