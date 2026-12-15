# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ARGON2_SHA="f57e61e19229e23c4445b85494dbf7c07de721cb"
LIBOQS_SHA="f4b96220e4bd208895172acc4fedb5a191d9f5b1"
FTS5_SHA="200f65e9a5111c8f7b19fd884f4c942b61a1579b"

# CRATES/GIT_CRATES generated with pycargoebuild 0.17.2 for the two cargo
# projects the desktop build compiles: node_modules/@signalapp/sqlcipher/deps/extension
# and libs/Signal-FTS5-Extension (the Rust workspace members are mobile-only).
CRATES="
	aes@0.8.4
	anstream@0.6.15
	anstyle-parse@0.2.5
	anstyle-query@1.1.1
	anstyle-wincon@3.0.4
	anstyle@1.0.8
	bitflags@2.6.0
	block-buffer@0.10.4
	block-padding@0.3.3
	cbc@0.1.2
	cbindgen@0.28.0
	cc@1.1.24
	cfg-if@1.0.0
	cipher@0.4.4
	clap@4.5.20
	clap_builder@4.5.20
	clap_lex@0.7.2
	colorchoice@1.0.2
	cpufeatures@0.2.14
	crypto-common@0.1.6
	digest@0.10.7
	equivalent@1.0.2
	errno@0.3.11
	errno@0.3.12
	fastrand@2.3.0
	generic-array@0.14.7
	getrandom@0.2.15
	getrandom@0.3.3
	hashbrown@0.15.3
	heck@0.4.1
	heck@0.5.0
	hmac@0.12.1
	indexmap@2.9.0
	inout@0.1.3
	is_terminal_polyfill@1.70.1
	itoa@1.0.15
	libc@0.2.172
	linux-raw-sys@0.9.4
	log@0.4.27
	memchr@2.7.4
	once_cell@1.21.3
	pbkdf2@0.12.2
	proc-macro2@1.0.95
	quote@1.0.40
	r-efi@5.2.0
	rand_core@0.6.4
	rustix@1.0.7
	ryu@1.0.20
	serde@1.0.219
	serde_derive@1.0.219
	serde_json@1.0.140
	serde_spanned@0.6.8
	sha2-asm@0.6.4
	sha2@0.10.8
	shlex@1.3.0
	strsim@0.11.1
	subtle@2.6.1
	syn@2.0.101
	tempfile@3.20.0
	tinyvec@1.8.0
	tinyvec_macros@0.1.1
	toml@0.8.22
	toml_datetime@0.6.9
	toml_edit@0.22.26
	toml_write@0.1.1
	toml_write@0.1.2
	typenum@1.17.0
	unicode-ident@1.0.12
	unicode-normalization@0.1.22
	unicode-segmentation@1.10.1
	utf8parse@0.2.2
	version_check@0.9.5
	wasi@0.11.0+wasi-snapshot-preview1
	wasi@0.14.2+wasi-0.2.4
	windows-sys@0.52.0
	windows-sys@0.59.0
	windows-targets@0.52.6
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.52.6
	winnow@0.7.10
	wit-bindgen-rt@0.39.0
"

declare -A GIT_CRATES=(
	[signal-tokenizer]="https://github.com/tutao/Signal-FTS5-Extension;${FTS5_SHA};Signal-FTS5-Extension-%commit%"
)

inherit cargo desktop xdg pax-utils

DESCRIPTION="Desktop client for Tuta (formerly Tutanota), the secure email service"
HOMEPAGE="https://tuta.com/secure-email"

SRC_URI="
	https://github.com/tutao/tutanota/archive/refs/tags/tutanota-desktop-release-${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/reqhald/tutanota/releases/download/tutanota-desktop-release-${PV}/tutanota-${PV}-node_modules.tar.zst
	https://github.com/P-H-C/phc-winner-argon2/archive/${ARGON2_SHA}.tar.gz -> phc-winner-argon2-${ARGON2_SHA}.tar.gz
	https://github.com/open-quantum-safe/liboqs/archive/${LIBOQS_SHA}.tar.gz -> liboqs-${LIBOQS_SHA}.tar.gz
	${CARGO_CRATE_URIS}
"

S="${WORKDIR}/tutanota-tutanota-desktop-release-${PV}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test strip"
QA_PREBUILT="opt/tutanota-desktop/*"

RDEPEND="
	app-accessibility/at-spi2-core:2
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
"
BDEPEND="
	app-arch/zstd
	dev-util/electron-bin:45
	>=net-libs/nodejs-24.17.0
"
# The app build compiles libs/webassembly/{argon2,liboqs} with emscripten's
# emcc (upstream CI pins 3.1.59 via emsdk); emscripten is not packaged, so
# src_compile picks up an emsdk from $EMSDK or /opt/emsdk. node-gyp uses the
# python3 that portage itself guarantees.

src_unpack() {
	cargo_src_unpack
	# Portage's unpack does not know .tar.zst
	tar --zstd -xf "${DISTDIR}/tutanota-${PV}-node_modules.tar.zst" -C "${S}" || die
}

src_prepare() {
	default
	# git submodules are not contained in the source archive; the archive
	# carries empty placeholder dirs for them, so replace those outright
	rm -rf "${S}"/libs/webassembly/phc-winner-argon2
	mv "${WORKDIR}"/phc-winner-argon2-* "${S}"/libs/webassembly/phc-winner-argon2 || die
	rm -rf "${S}"/libs/webassembly/liboqs
	mv "${WORKDIR}"/liboqs-* "${S}"/libs/webassembly/liboqs || die
	rm -rf "${S}"/libs/Signal-FTS5-Extension
	# copy, do not move: cargo's [patch] for signal-tokenizer (see GIT_CRATES)
	# points at the unpack in ${WORKDIR} and must survive
	cp -a "${WORKDIR}"/Signal-FTS5-Extension-* "${S}"/libs/Signal-FTS5-Extension || die
	# Build against the installed Electron instead of downloading one
	eapply "${FILESDIR}"/tutanota-desktop-electrondist.patch
	# upstream 9bcc2c0d: -c takes an optional value again
	eapply "${FILESDIR}"/tutanota-desktop-fix-custom-desktop-release.patch
}

src_compile() {
	local -x CARGO_HOME="${ECARGO_HOME}"
	# Upstream CI and the AUR build the sqlcipher extension before the app
	pushd "${S}"/node_modules/@signalapp/sqlcipher/deps/extension >/dev/null || die
	cargo build --release || die
	popd >/dev/null || die

	local -x ELECTRON_DIST="/opt/electron-bin-45"
	local -x ELECTRON_SKIP_BINARY_DOWNLOAD=1
	local -x ELECTRON_BUILDER_CACHE="${T}/electron-builder"
	local -x npm_config_nodedir="/opt/electron-bin-45/node_headers"
	local -x HOME="${T}/home"
	mkdir -p "${HOME}"
	# The app build compiles the wasm libs with emcc; emscripten is not
	# packaged, so take an emsdk install from $EMSDK or /opt/emsdk
	if ! command -v emcc >/dev/null; then
		local emsdk="${EMSDK:-/opt/emsdk}"
		if [[ -x "${emsdk}/upstream/emscripten/emcc" ]]; then
			PATH="${emsdk}/upstream/bin:${emsdk}/upstream/emscripten:${PATH}"
		else
			eerror "emcc not found; install emscripten via emsdk and set EMSDK or use /opt/emsdk"
			die "emscripten (emsdk) is required for the wasm build"
		fi
	fi
	pushd "${S}" >/dev/null || die
	# -c takes an optional value, so it must follow the stage positional
	node desktop prod --custom-desktop-release --unpacked || die
	popd >/dev/null || die
}

src_install() {
	insinto /opt/tutanota-desktop
	doins -r "${S}"/artifacts/desktop/linux-unpacked/.

	fperms +x /opt/tutanota-desktop/tutanota-desktop
	fperms +x /opt/tutanota-desktop/chrome_crashpad_handler
	fperms 4711 /opt/tutanota-desktop/chrome-sandbox
	pax-mark m "${ED}"/opt/tutanota-desktop/tutanota-desktop

	dosym -r /opt/tutanota-desktop/tutanota-desktop /usr/bin/tutanota-desktop

	make_desktop_entry --eapi9 /usr/bin/tutanota-desktop -d tutanota-desktop \
		-n Tuta -i tutanota-desktop -c "Network;Email" -C "Secure email client" \
		-e "MimeType=x-scheme-handler/mailto;" -e "Terminal=false" \
		-e "StartupWMClass=tutanota-desktop" -a "%U"

	local size
	for size in 16 24 32 48 64 128 256 512; do
		if [[ -f "${S}"/resources/desktop-icons/icon/${size}.png ]]; then
			newicon -s "${size}" "${S}"/resources/desktop-icons/icon/${size}.png tutanota-desktop.png
		fi
	done
}
