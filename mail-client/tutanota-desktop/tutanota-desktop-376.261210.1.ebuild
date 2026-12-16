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
	addr2line@0.24.2
	adler2@2.0.0
	aes@0.8.4
	aho-corasick@1.1.3
	android-tzdata@0.1.1
	android_liblog-sys@0.1.4
	android_log@0.1.3
	android_system_properties@0.1.5
	anstream@0.6.15
	anstream@0.6.17
	anstream@0.6.18
	anstyle-parse@0.2.5
	anstyle-parse@0.2.6
	anstyle-query@1.1.1
	anstyle-query@1.1.2
	anstyle-wincon@3.0.4
	anstyle-wincon@3.0.6
	anstyle-wincon@3.0.8
	anstyle@1.0.10
	anstyle@1.0.8
	anstyle@1.0.9
	anyhow@1.0.91
	anyhow@1.0.98
	arbitrary@1.3.2
	argon2@0.5.3
	arrayref@0.3.9
	arrayvec@0.7.6
	askama@0.12.1
	askama_derive@0.12.5
	askama_escape@0.10.3
	askama_parser@0.2.1
	assert_cmd@2.0.16
	async-trait@0.1.88
	atomic-waker@1.1.2
	autocfg@1.4.0
	aws-lc-rs@1.16.2
	aws-lc-sys@0.39.0
	backtrace@0.3.74
	backtrace@0.3.75
	base64@0.22.1
	base64ct@1.7.3
	basic-toml@0.1.10
	binary-install@0.4.1
	bincode@1.3.3
	bitflags@2.6.0
	bitflags@2.9.1
	blake2@0.10.6
	blake3@1.8.2
	block-buffer@0.10.4
	block-padding@0.3.3
	bstr@1.10.0
	bumpalo@3.16.0
	bumpalo@3.17.0
	byteorder@1.5.0
	bytes@1.10.1
	bzip2-sys@0.1.11+1.0.8
	bzip2@0.4.4
	camino@1.1.10
	camino@1.1.9
	cargo-platform@0.1.8
	cargo-platform@0.1.9
	cargo_metadata@0.15.4
	cbc@0.1.2
	cbindgen@0.28.0
	cc@1.1.24
	cc@1.1.31
	cc@1.2.57
	cfg-if@1.0.0
	chrono@0.4.38
	cipher@0.4.4
	clap@4.5.20
	clap@4.5.39
	clap_builder@4.5.20
	clap_builder@4.5.39
	clap_derive@4.5.18
	clap_derive@4.5.32
	clap_lex@0.7.2
	clap_lex@0.7.4
	cmake@0.1.54
	colorchoice@1.0.2
	colorchoice@1.0.3
	colored@2.2.0
	console@0.15.8
	console_error_panic_hook@0.1.7
	const-hex@1.14.1
	const-oid@0.9.6
	constant_time_eq@0.3.1
	convert_case@0.6.0
	core-foundation-sys@0.8.7
	core-foundation@0.10.1
	cpufeatures@0.2.14
	cpufeatures@0.2.17
	crc-catalog@2.4.0
	crc32fast@1.4.2
	crc@3.2.1
	crossbeam-utils@0.8.20
	crypto-common@0.1.6
	ctor@0.2.9
	ctr@0.9.2
	curve25519-dalek-derive@0.1.1
	curve25519-dalek@4.1.3
	dashmap@5.5.3
	deflate64@0.1.9
	der@0.7.10
	deranged@0.3.11
	deranged@0.4.0
	derive_arbitrary@1.3.2
	dialoguer@0.10.4
	difflib@0.4.0
	digest@0.10.7
	dirs-next@2.0.0
	dirs-sys-next@0.1.2
	displaydoc@0.2.5
	doc-comment@0.3.3
	downcast@0.11.0
	dunce@1.0.5
	ed25519-dalek@2.1.1
	ed25519@2.2.3
	either@1.13.0
	encode_unicode@0.3.6
	encoding_rs@0.8.35
	env_logger@0.10.2
	equivalent@1.0.1
	equivalent@1.0.2
	errno@0.3.11
	errno@0.3.12
	errno@0.3.9
	fastrand@2.1.1
	fastrand@2.3.0
	fiat-crypto@0.2.9
	filetime@0.2.25
	find-msvc-tools@0.1.9
	flate2@1.0.34
	float-cmp@0.9.0
	fnv@1.0.7
	form_urlencoded@1.2.1
	fragile@2.0.1
	fs-err@2.11.0
	fs4@0.6.6
	fs_extra@1.3.0
	futures-channel@0.3.31
	futures-core@0.3.31
	futures-executor@0.3.31
	futures-io@0.3.31
	futures-macro@0.3.31
	futures-sink@0.3.31
	futures-task@0.3.31
	futures-util@0.3.31
	futures@0.3.31
	generic-array@0.14.7
	gethostname@1.0.2
	getrandom@0.2.15
	getrandom@0.2.16
	getrandom@0.3.3
	gimli@0.31.1
	glob@0.3.1
	glob@0.3.2
	gloo-utils@0.1.7
	goblin@0.8.2
	h2@0.4.10
	hashbrown@0.14.5
	hashbrown@0.15.0
	hashbrown@0.15.3
	hashify@0.2.6
	heck@0.4.1
	heck@0.5.0
	hex@0.4.3
	hkdf@0.12.4
	hmac@0.12.1
	home@0.5.9
	http-body-util@0.1.3
	http-body@1.0.1
	http@1.3.1
	httparse@1.10.1
	httpdate@1.0.3
	human-panic@1.2.3
	hyper-rustls@0.27.7
	hyper-util@0.1.13
	hyper@1.6.0
	iana-time-zone-haiku@0.1.2
	iana-time-zone@0.1.61
	idna@0.5.0
	indexmap@2.6.0
	indexmap@2.9.0
	inout@0.1.3
	inout@0.1.4
	is_executable@0.1.2
	is_terminal_polyfill@1.70.1
	itoa@1.0.11
	itoa@1.0.15
	jobserver@0.1.32
	jobserver@0.1.33
	js-sys@0.3.72
	js-sys@0.3.77
	keccak@0.1.5
	lazy_static@1.5.0
	libc@0.2.161
	libc@0.2.172
	libloading@0.8.8
	libm@0.2.15
	libredox@0.1.3
	linux-raw-sys@0.4.14
	linux-raw-sys@0.9.4
	lock_api@0.4.12
	lock_api@0.4.13
	lockfree-object-pool@0.1.6
	log@0.3.9
	log@0.4.22
	log@0.4.27
	lz4_flex@0.13.0
	lzma-rs@0.3.0
	mail-builder@0.4.3
	mail-parser@0.10.2
	memchr@2.7.4
	mime@0.3.17
	mime_guess@2.0.5
	minicbor-derive@0.15.3
	minicbor@0.25.1
	minicov@0.3.7
	minimal-lexical@0.2.1
	miniz_oxide@0.8.0
	miniz_oxide@0.8.8
	mio@1.0.4
	mockall@0.13.1
	mockall_derive@0.13.1
	mockall_double@0.3.1
	napi-build@2.2.0
	napi-derive-backend@1.0.75
	napi-derive@2.16.13
	napi-sys@2.4.0
	napi@2.16.17
	nom@7.1.3
	normalize-line-endings@0.3.0
	num-bigint-dig@0.8.4
	num-conv@0.1.0
	num-integer@0.1.46
	num-iter@0.1.45
	num-traits@0.2.19
	num_enum@0.7.3
	num_enum_derive@0.7.3
	num_threads@0.1.7
	object@0.36.5
	object@0.36.7
	once_cell@1.20.2
	once_cell@1.21.3
	once_cell_polyfill@1.70.1
	openssl-probe@0.1.6
	os_info@3.8.2
	oslog@0.2.0
	parking_lot@0.12.3
	parking_lot_core@0.9.10
	parking_lot_core@0.9.11
	parse-zoneinfo@0.3.1
	password-hash@0.5.0
	paste@1.0.15
	path-clean@1.0.1
	pbkdf2@0.12.2
	pem-rfc7468@0.7.0
	percent-encoding@2.3.1
	phf@0.11.3
	phf_codegen@0.11.3
	phf_generator@0.11.3
	phf_shared@0.11.3
	pin-project-lite@0.2.15
	pin-project-lite@0.2.16
	pin-utils@0.1.0
	pkcs1@0.7.5
	pkcs8@0.10.2
	pkg-config@0.3.31
	plain@0.2.3
	powerfmt@0.2.0
	ppv-lite86@0.2.20
	ppv-lite86@0.2.21
	pqcrypto-internals@0.2.10
	pqcrypto-mlkem@0.1.0
	pqcrypto-traits@0.3.5
	predicates-core@1.0.8
	predicates-core@1.0.9
	predicates-tree@1.0.11
	predicates-tree@1.0.12
	predicates@3.1.2
	predicates@3.1.3
	proc-macro-crate@3.3.0
	proc-macro2@1.0.89
	proc-macro2@1.0.95
	proptest@1.6.0
	quote@1.0.37
	quote@1.0.40
	r-efi@5.2.0
	rand@0.8.5
	rand_chacha@0.3.1
	rand_core@0.6.4
	rand_xorshift@0.3.0
	redox_syscall@0.5.12
	redox_syscall@0.5.7
	redox_users@0.4.6
	regex-automata@0.4.8
	regex-automata@0.4.9
	regex-syntax@0.8.5
	regex@1.11.1
	ring@0.17.14
	ring@0.17.8
	rsa@0.9.8
	rustc-demangle@0.1.24
	rustc_version@0.4.1
	rustix@0.38.38
	rustix@1.0.7
	rustls-native-certs@0.8.1
	rustls-pki-types@1.10.0
	rustls-pki-types@1.12.0
	rustls-webpki@0.102.8
	rustls-webpki@0.103.10
	rustls@0.23.16
	rustls@0.23.37
	rustversion@1.0.21
	ryu@1.0.18
	ryu@1.0.20
	same-file@1.0.6
	schannel@0.1.27
	scopeguard@1.2.0
	scroll@0.12.0
	scroll_derive@0.12.1
	security-framework-sys@2.14.0
	security-framework@3.2.0
	semver@1.0.23
	semver@1.0.26
	serde-big-array@0.5.1
	serde-wasm-bindgen@0.5.0
	serde-wasm-bindgen@0.6.5
	serde-xml-rs@0.5.1
	serde@1.0.214
	serde@1.0.219
	serde_bytes@0.11.17
	serde_derive@1.0.214
	serde_derive@1.0.219
	serde_derive_internals@0.28.0
	serde_ignored@0.1.10
	serde_json@1.0.132
	serde_json@1.0.140
	serde_spanned@0.6.8
	serial_test@2.0.0
	serial_test_derive@2.0.0
	sha1@0.10.6
	sha2-asm@0.6.4
	sha2@0.10.8
	sha2@0.10.9
	sha3@0.10.8
	shell-words@1.1.0
	shlex@1.3.0
	signature@2.2.0
	simd-adler32@0.3.7
	simple_logger@5.0.0
	siphasher@0.3.11
	siphasher@1.0.1
	slab@0.4.9
	smallvec@1.13.2
	smallvec@1.15.0
	smawk@0.3.2
	socket2@0.5.10
	socks@0.3.4
	spin@0.9.8
	spki@0.7.3
	static_assertions@1.1.0
	strsim@0.10.0
	strsim@0.11.1
	subtle@2.6.1
	syn@2.0.101
	syn@2.0.85
	tar@0.4.42
	tempfile@3.13.0
	tempfile@3.20.0
	termtree@0.4.1
	termtree@0.5.1
	textwrap@0.16.2
	thiserror-impl@1.0.65
	thiserror-impl@1.0.69
	thiserror-impl@2.0.18
	thiserror@1.0.65
	thiserror@1.0.69
	thiserror@2.0.18
	time-core@0.1.2
	time-core@0.1.4
	time-macros@0.2.22
	time-tz@2.0.0
	time@0.3.36
	time@0.3.41
	tinyvec@1.8.0
	tinyvec_macros@0.1.1
	tokio-macros@2.5.0
	tokio-rustls@0.26.2
	tokio-util@0.7.15
	tokio@1.45.1
	toml@0.5.11
	toml@0.7.8
	toml@0.8.19
	toml@0.8.22
	toml_datetime@0.6.8
	toml_datetime@0.6.9
	toml_edit@0.19.15
	toml_edit@0.22.22
	toml_edit@0.22.26
	toml_write@0.1.1
	toml_write@0.1.2
	tower-service@0.3.3
	tracing-core@0.1.33
	tracing@0.1.41
	try-lock@0.2.5
	tsify-macros@0.4.5
	tsify@0.4.5
	typenum@1.17.0
	typenum@1.18.0
	unarray@0.1.4
	unicase@2.8.1
	unicode-bidi@0.3.17
	unicode-ident@1.0.12
	unicode-ident@1.0.13
	unicode-ident@1.0.18
	unicode-normalization@0.1.22
	unicode-normalization@0.1.24
	unicode-segmentation@1.10.1
	unicode-segmentation@1.12.0
	unicode-width@0.1.14
	untrusted@0.9.0
	ureq@2.10.1
	url@2.5.2
	utf8parse@0.2.2
	uuid@1.11.0
	version_check@0.9.5
	wait-timeout@0.2.0
	walkdir@2.5.0
	want@0.3.1
	wasi@0.11.0+wasi-snapshot-preview1
	wasi@0.14.2+wasi-0.2.4
	wasm-bindgen-backend@0.2.100
	wasm-bindgen-backend@0.2.95
	wasm-bindgen-futures@0.4.50
	wasm-bindgen-macro-support@0.2.100
	wasm-bindgen-macro-support@0.2.95
	wasm-bindgen-macro@0.2.100
	wasm-bindgen-macro@0.2.95
	wasm-bindgen-shared@0.2.100
	wasm-bindgen-shared@0.2.95
	wasm-bindgen-test-macro@0.3.50
	wasm-bindgen-test@0.3.50
	wasm-bindgen@0.2.100
	wasm-bindgen@0.2.95
	web-sys@0.3.77
	webpki-roots@0.26.6
	which@4.4.2
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.10
	winapi-util@0.1.9
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-core@0.52.0
	windows-sys@0.48.0
	windows-sys@0.52.0
	windows-sys@0.59.0
	windows-targets@0.48.5
	windows-targets@0.52.6
	windows-targets@0.53.0
	windows_aarch64_gnullvm@0.48.5
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_gnullvm@0.53.0
	windows_aarch64_msvc@0.48.5
	windows_aarch64_msvc@0.52.6
	windows_aarch64_msvc@0.53.0
	windows_i686_gnu@0.48.5
	windows_i686_gnu@0.52.6
	windows_i686_gnu@0.53.0
	windows_i686_gnullvm@0.52.6
	windows_i686_gnullvm@0.53.0
	windows_i686_msvc@0.48.5
	windows_i686_msvc@0.52.6
	windows_i686_msvc@0.53.0
	windows_x86_64_gnu@0.48.5
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnu@0.53.0
	windows_x86_64_gnullvm@0.48.5
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_gnullvm@0.53.0
	windows_x86_64_msvc@0.48.5
	windows_x86_64_msvc@0.52.6
	windows_x86_64_msvc@0.53.0
	winnow@0.5.40
	winnow@0.7.10
	wit-bindgen-rt@0.39.0
	x25519-dalek@2.0.1
	xattr@1.3.1
	xml-rs@0.8.26
	zerocopy-derive@0.7.35
	zerocopy-derive@0.8.25
	zerocopy@0.7.35
	zerocopy@0.8.25
	zeroize@1.8.1
	zeroize_derive@1.4.2
	zip@2.2.0
	zopfli@0.8.1
	zstd-safe@7.2.1
	zstd-sys@2.0.13+zstd.1.5.6
	zstd@0.13.2
"

declare -A GIT_CRATES=(
	[signal-tokenizer]="https://github.com/tutao/Signal-FTS5-Extension;${FTS5_SHA};Signal-FTS5-Extension-%commit%"
	[uniffi]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/uniffi'
	[uniffi_bindgen]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/uniffi_bindgen'
	[uniffi_build]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/uniffi_build'
	[uniffi_checksum_derive]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/uniffi_checksum_derive'
	[uniffi_core]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/uniffi_core'
	[uniffi_macros]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/uniffi_macros'
	[uniffi_meta]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/uniffi_meta'
	[uniffi_testing]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/uniffi_testing'
	[uniffi_udl]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/uniffi_udl'
	[weedle2]='https://github.com/mozilla/uniffi-rs;13a1c559cb3708eeca40dcf95dc8b3ccccf3b88c;uniffi-rs-%commit%/weedle2'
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
	dev-util/emscripten
	>=net-libs/nodejs-24.17.0
"
# The app build compiles libs/webassembly/{argon2,liboqs} with emscripten's
# emcc (upstream CI pins 3.1.59; dev-util/emscripten ships 7.0.0). node-gyp
# uses the python3 that portage itself guarantees.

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
	# The emscripten package ships a frozen cache; the wasm build needs to
	# materialize LTO sysroot objects into a writable one
	local -x EM_CACHE="${T}/em-cache"
	local -x EM_FROZEN_CACHE=0
	# emcc's python must not byte-compile into the read-only package dir
	local -x PYTHONDONTWRITEBYTECODE=1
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
