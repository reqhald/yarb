# Copyright 2020-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	accesskit@0.25.1
	adler2@2.0.1
	aead@0.5.2
	aes@0.8.4
	aho-corasick@1.1.5
	alloc-no-stdlib@2.0.4
	allocator-api2@0.2.21
	android_log-sys@0.3.2
	android_logger@0.15.1
	android_system_properties@0.1.6
	android_system_properties@0.1.7
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	anyhow@1.0.105
	anyrender@0.14.0
	anyrender_svg@0.15.0
	anyrender_vello_cpu@0.18.0
	app_units@0.7.8
	ar_archive_writer@0.5.5
	arraydeque@0.5.1
	arrayref@0.3.9
	arrayvec@0.7.8
	arrayvec@0.7.9
	askama@0.16.1
	askama_derive@0.16.1
	askama_macros@0.16.1
	askama_parser@0.16.1
	async-trait@0.1.89
	atomic_refcell@0.1.14
	autocfg@1.5.1
	base64@0.22.1
	base64@0.23.1
	base64ct@1.8.3
	basic-toml@0.1.10
	bitflags@2.13.2
	bitstream-io@4.10.0
	bitvec@1.1.1
	block-buffer@0.10.4
	block2@0.6.2
	bnum@0.12.1
	borsh@1.8.1
	brotli-decompressor@5.0.3
	bumpalo@3.20.3
	bumpalo@3.20.4
	bytemuck@1.25.2
	bytemuck_derive@1.12.1
	byteorder-lite@0.1.0
	byteorder@1.5.0
	bytes@1.12.1
	bytes@1.12.2
	calendrical_calculations@0.2.4
	camino@1.2.6
	cargo-platform@0.3.3
	cargo_metadata@0.23.1
	cc@1.11.2
	cc@1.12.0
	cesu8@1.1.0
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	chrono@0.4.45
	cipher@0.4.4
	clap@4.6.7
	clap_builder@4.6.7
	clap_derive@4.6.7
	clap_lex@1.1.1
	cliclack@0.5.6
	color@0.3.3
	color_quant@1.1.0
	colorchoice@1.0.5
	combine@4.6.8
	combine@4.6.9
	console@0.16.6
	const-oid@0.9.6
	convert_case@0.11.0
	core-foundation-sys@0.8.7
	core_detect@1.0.0
	core_maths@0.1.1
	cpufeatures@0.2.17
	crc-catalog@2.5.0
	crc32fast@1.5.2
	crc@3.4.0
	crossbeam-deque@0.8.8
	crossbeam-epoch@0.9.21
	crossbeam-utils@0.8.23
	crypto-common@0.1.7
	crypto_box@0.9.1
	crypto_secretbox@0.1.1
	cssparser-macros@0.7.1
	cssparser@0.38.0
	ctrlc@3.5.2
	cursor-icon@1.2.0
	curve25519-dalek-derive@0.1.1
	curve25519-dalek@4.1.3
	darling@0.20.11
	darling_core@0.20.11
	darling_macro@0.20.11
	data-url@0.3.2
	debug_timer@0.1.3
	deluxe-core@0.5.0
	deluxe-macros@0.5.0
	deluxe@0.5.0
	der@0.7.10
	derive_more-impl@2.1.1
	derive_more@2.1.1
	digest@0.10.7
	dispatch2@0.3.1
	displaydoc@0.2.7
	dlib@0.5.3
	dof@0.4.0
	dtoa-short@0.3.5
	dtoa@1.0.11
	dtrace-parser@0.3.0
	ed25519-dalek@2.2.0
	ed25519@2.2.3
	either@1.19.0
	encode_unicode@1.0.0
	encoding_rs@0.8.35
	encoding_rs@0.8.42
	env_filter@0.1.4
	equivalent@1.0.2
	equivalent@1.0.3
	errno@0.3.15
	euclid@0.22.14
	fastnum@0.7.5
	fastrand@2.5.0
	fdeflate@0.3.7
	fearless_simd@0.7.0
	fiat-crypto@0.2.9
	find-msvc-tools@0.1.15
	find-msvc-tools@0.1.16
	flate2@1.1.10
	float-cmp@0.9.0
	fnv@1.0.7
	foldhash@0.2.0
	font-types@0.12.6
	fontconfig-parser@0.5.8
	fontdb@0.24.0
	fontique@0.12.0
	form_urlencoded@1.2.2
	form_urlencoded@1.2.3
	fs-err@3.3.2
	funty@2.0.0
	futures-channel@0.3.34
	futures-core@0.3.34
	futures-executor@0.3.34
	futures-io@0.3.34
	futures-macro@0.3.34
	futures-sink@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	futures@0.3.31
	generic-array@0.14.7
	getrandom@0.2.17
	getrandom@0.3.4
	getrandom@0.4.3
	gif@0.14.2
	glifo@0.4.0
	glob@0.3.4
	goblin@0.10.7
	goblin@0.8.2
	guillotiere@0.7.0
	harfrust@0.12.0
	hashbrown@0.17.1
	hashbrown@0.17.2
	hashlink@0.12.2
	heck@0.4.1
	heck@0.5.0
	hermit-abi@0.5.3
	hex@0.4.3
	hmac@0.12.1
	html-escape@0.2.15
	http@1.5.0
	iana-time-zone-haiku@0.1.2
	iana-time-zone@0.1.65
	icu_calendar@2.4.0
	icu_calendar_data@2.4.0
	icu_collections@2.3.0
	icu_collections@2.4.0
	icu_locale_core@2.3.0
	icu_locale_core@2.4.0
	icu_locale_fallback@2.3.0
	icu_locale_fallback@2.4.0
	icu_locale_fallback_data@2.3.0
	icu_locale_fallback_data@2.4.0
	icu_normalizer@2.3.0
	icu_normalizer@2.4.0
	icu_normalizer_data@2.3.0
	icu_normalizer_data@2.4.0
	icu_properties@2.3.0
	icu_properties@2.4.0
	icu_properties_data@2.3.0
	icu_properties_data@2.4.0
	icu_provider@2.3.1
	icu_provider@2.4.0
	icu_segmenter@2.3.0
	icu_segmenter@2.4.0
	icu_segmenter_data@2.3.0
	icu_segmenter_data@2.4.0
	ident_case@1.0.1
	idna@1.1.0
	idna_adapter@1.2.2
	if_chain@1.0.3
	image-webp@0.2.4
	image@0.25.10
	imagesize@0.15.0
	indexmap@2.14.2
	indicatif@0.18.6
	inout@0.1.4
	is_terminal_polyfill@1.70.2
	itertools@0.14.0
	itoa@1.0.18
	itoa@1.0.19
	ixdtf@0.6.7
	jiff-tzdb@0.1.9
	jni-sys-macros@0.4.1
	jni-sys@0.3.1
	jni-sys@0.4.1
	jni@0.21.1
	js-sys@0.3.106
	js-sys@0.3.107
	keyboard-types@0.7.0
	kurbo@0.13.1
	libc@0.2.190
	libc@0.2.191
	libloading@0.8.9
	libm@0.2.16
	linebender_resource_handle@0.1.1
	linux-raw-sys@0.12.1
	litemap@0.8.3
	lock_api@0.4.14
	log@0.4.34
	log@0.4.35
	malloc_size_of_derive@0.1.3
	markup5ever@0.40.0
	memchr@2.8.3
	memmap2@0.9.11
	memmap2@0.9.12
	mime@0.3.17
	minimal-lexical@0.2.1
	miniz_oxide@0.8.9
	miniz_oxide@0.9.1
	moxcms@0.8.1
	multiversion_no_op@1.0.0
	new_debug_unreachable@1.0.6
	nix@0.31.3
	no_std_io2@0.9.4
	nom@7.1.3
	noyalib@0.0.5
	num-bigint@0.4.8
	num-derive@0.4.2
	num-integer@0.1.47
	num-traits@0.2.19
	num_cpus@1.17.0
	objc2-core-foundation@0.3.2
	objc2-core-text@0.3.2
	objc2-encode@4.1.0
	objc2-foundation@0.3.2
	objc2@0.6.5
	object@0.39.1
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	opaque-debug@0.3.1
	ordered-float@2.10.1
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	parlance@0.1.1
	parley@0.12.0
	parley_data@0.12.0
	parley_emoji@0.12.0
	parley_engine@0.12.0
	password-hash@0.5.0
	pbkdf2@0.12.2
	peniko@0.6.1
	percent-encoding@2.3.2
	pest@2.9.6
	pest_derive@2.9.6
	pest_generator@2.9.6
	pest_meta@2.9.6
	pest_stack_guard@1.0.1
	phf@0.13.1
	phf@0.14.0
	phf_codegen@0.14.0
	phf_generator@0.14.0
	phf_macros@0.14.0
	phf_shared@0.13.1
	phf_shared@0.14.0
	pico-args@0.5.0
	pin-project-lite@0.2.17
	pin-project-lite@0.2.19
	pkcs8@0.10.2
	pkg-config@0.3.34
	plain@0.2.3
	png@0.18.1
	poly1305@0.8.0
	polycool@0.4.0
	portable-atomic@1.15.0
	potential_utf@0.1.6
	precomputed-hash@0.1.1
	pretty-hex@0.4.2
	proc-macro-crate@1.3.1
	proc-macro-crate@3.5.0
	proc-macro2@1.0.107
	psm@0.1.32
	pxfm@0.1.30
	quick-error@2.0.1
	quote@1.0.47
	r-efi@5.3.0
	r-efi@6.0.0
	radium@0.7.0
	rand_core@0.6.4
	raw-window-handle@0.6.2
	rayon-core@1.13.0
	rayon@1.12.0
	read-fonts@0.41.0
	redox_syscall@0.5.18
	regex-automata@0.4.18
	regex-syntax@0.8.11
	regex@1.13.1
	roxmltree@0.20.0
	roxmltree@0.21.1
	rustc-hash@2.1.3
	rustc_version@0.4.1
	rustix@1.1.6
	rustversion@1.0.23
	salsa20@0.10.2
	same-file@1.0.6
	scopeguard@1.2.0
	scroll@0.12.0
	scroll@0.13.0
	scroll_derive@0.12.1
	scroll_derive@0.13.2
	selectors@0.41.0
	semver@1.0.28
	seq-macro@0.3.6
	serde-aux@4.7.0
	serde-value@0.7.0
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_json@1.0.151
	serde_json@1.0.154
	serde_json@1.0.157
	serde_spanned@1.1.2
	serde_spanned@1.1.3
	serde_tokenstream@0.2.3
	serde_yml@0.0.13
	servo_arc@0.5.0
	sha2@0.10.9
	shlex@2.0.1
	signature@2.2.0
	simd-adler32@0.3.10
	simdutf8@0.1.5
	simplecss@0.2.2
	siphasher@1.0.4
	skrifa@0.44.0
	slab@0.4.12
	slotmap@1.1.1
	smallbitvec@2.6.1
	smallvec@1.16.2
	smallvec@1.16.5
	smallvec@1.16.6
	smawk@0.3.3
	smol_str@0.3.6
	spki@0.7.3
	stable_deref_trait@1.2.1
	stacker@0.1.25
	static_assertions@1.1.0
	strict-num@0.1.1
	string_cache@0.11.0
	string_cache_codegen@0.11.2
	strsim@0.10.0
	strsim@0.11.1
	strum@0.28.0
	strum_macros@0.28.0
	stylo@0.22.0
	stylo_atoms@0.22.0
	stylo_derive@0.22.0
	stylo_dom@0.22.0
	stylo_malloc_size_of@0.22.0
	stylo_static_prefs@0.22.0
	stylo_traits@0.22.0
	subtle@2.6.1
	svgtypes@0.16.1
	syn@2.0.119
	syn@3.0.10
	syn@3.0.6
	synstructure@0.13.2
	synstructure@0.14.0
	tap@1.0.1
	tempfile@3.27.0
	temporal_rs@0.2.6
	tendril@0.5.1
	textwrap@0.16.4
	thin-vec@0.2.21
	thiserror-impl@1.0.69
	thiserror-impl@2.0.17
	thiserror-impl@2.0.21
	thiserror@1.0.69
	thiserror@2.0.17
	thiserror@2.0.21
	thread-id@5.1.0
	thread_local@1.1.10
	timezone_provider@0.2.6
	tiny-skia-path@0.12.0
	tinystr@0.8.4
	tinystr@0.8.5
	tinyvec@1.13.3
	to_shmem@0.6.0
	to_shmem_derive@0.2.0
	toml@1.1.8+spec-1.1.0
	toml@1.2.3+spec-1.1.0
	toml_datetime@0.6.11
	toml_datetime@1.1.2+spec-1.1.0
	toml_datetime@1.1.3+spec-1.1.0
	toml_edit@0.19.15
	toml_edit@0.25.21+spec-1.1.0
	toml_parser@1.1.5+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	toml_writer@1.1.3+spec-1.1.0
	toml_writer@1.2.0+spec-1.1.0
	ton_core@0.1.4
	ton_macros@0.1.2
	typenum@1.20.1
	tzif@0.4.1
	ucd-trie@0.1.7
	uluru@3.1.0
	unicode-bidi@0.3.18
	unicode-ident@1.0.26
	unicode-ident@1.0.27
	unicode-script@0.5.8
	unicode-segmentation@1.13.3
	unicode-vo@0.1.0
	unicode-width@0.2.3
	uniffi@0.32.0
	uniffi_bindgen@0.32.0
	uniffi_core@0.32.0
	uniffi_internal_macros@0.32.0
	uniffi_macros@0.32.0
	uniffi_meta@0.32.0
	uniffi_pipeline@0.32.0
	uniffi_udl@0.32.0
	unit-prefix@0.5.2
	universal-hash@0.5.1
	url@2.5.8
	url@2.5.9
	usdt-attr-macro@0.6.0
	usdt-impl@0.6.0
	usdt-macro@0.6.0
	usdt@0.6.0
	usvg@0.48.1
	utf8_iter@1.0.4
	utf8_iter@1.1.0
	utf8parse@0.2.2
	utf_types@1.0.0
	uuid@1.27.0
	vello_common@0.3.0
	vello_cpu@0.3.0
	version_check@0.9.5
	void@1.0.2
	wait-timeout@0.2.1
	walkdir@2.5.0
	wasi@0.11.1+wasi-snapshot-preview1
	wasip2@1.0.4+wasi-0.2.12
	wasm-bindgen-macro-support@0.2.129
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.129
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.129
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.129
	wasm-bindgen@0.2.130
	web-time@1.1.0
	web_atoms@0.3.0
	weedle2@5.0.0
	weezl@0.1.12
	winapi-util@0.1.11
	windows-collections@0.3.2
	windows-core@0.62.2
	windows-future@0.3.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.2.1
	windows-numerics@0.3.1
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.45.0
	windows-sys@0.61.2
	windows-targets@0.42.2
	windows-threading@0.2.1
	windows@0.62.2
	windows_aarch64_gnullvm@0.42.2
	windows_aarch64_msvc@0.42.2
	windows_i686_gnu@0.42.2
	windows_i686_msvc@0.42.2
	windows_x86_64_gnu@0.42.2
	windows_x86_64_gnullvm@0.42.2
	windows_x86_64_msvc@0.42.2
	winnow@0.5.40
	winnow@1.0.4
	winnow@1.0.5
	wit-bindgen@0.57.1
	writeable@0.6.4
	wuff@0.2.9
	wyz@0.5.1
	xmlwriter@0.1.0
	xsum@0.1.6
	yaml-rust2@0.13.0
	yeslogic-fontconfig-sys@6.0.1
	yoke-derive@0.8.4
	yoke@0.8.3
	yoke@0.8.4
	zerocopy-derive@0.8.63
	zerocopy@0.8.63
	zerofrom-derive@0.1.8
	zerofrom@0.1.8
	zeroize@1.9.0
	zeroize@1.9.1
	zeroize_derive@1.5.0
	zerotrie@0.2.5
	zerovec-derive@0.11.6
	zerovec-derive@0.11.7
	zerovec@0.11.8
	zerovec@0.11.9
	zlib-rs@0.6.8
	zmij@1.0.23
	zune-core@0.5.3
	zune-jpeg@0.5.15
"

declare -A GIT_CRATES=(
	[blitz-dom]='https://github.com/DioxusLabs/blitz;c351a46883b4069c051f51029b902719062b95cd;blitz-%commit%/packages/blitz-dom'
	[blitz-paint]='https://github.com/DioxusLabs/blitz;c351a46883b4069c051f51029b902719062b95cd;blitz-%commit%/packages/blitz-paint'
	[blitz-traits]='https://github.com/DioxusLabs/blitz;c351a46883b4069c051f51029b902719062b95cd;blitz-%commit%/packages/blitz-traits'
	[debug_timer]='https://github.com/DioxusLabs/blitz;c351a46883b4069c051f51029b902719062b95cd;blitz-%commit%/packages/debug_timer'
	[stylo_taffy]='https://github.com/DioxusLabs/blitz;c351a46883b4069c051f51029b902719062b95cd;blitz-%commit%/packages/stylo_taffy'
	[taffy]='https://github.com/DioxusLabs/taffy;2d936b7701f64b0fe95e50f1bfdcfc65a9f88f6f;taffy-%commit%'
)

PYTHON_COMPAT=( python3_{12..15} )
RUST_MIN_VER="1.96.1"

inherit xdg cargo cmake python-any-r1 optfeature flag-o-matic

DESCRIPTION="Mercurygram Desktop - unofficial privacy-focused fork of Telegram Desktop"
HOMEPAGE="https://github.com/Mercurygram/mdesktop"

MY_P="tdesktop-${PV}-full"
# Pinned by Telegram/build/prepare/prepare.py
TLOTTIE_COMMIT="92df98dc209bc39b1e567ec74a8c86a0af5239de"
WALLET_ENGINE_COMMIT="e59e0d89d7ee90c388bf36e3334c5b276f396697"
PATCHES_COMMIT="9750a8774dc61e734a665b9679d80efc82ee1294"
SRC_URI="
	https://github.com/Mercurygram/mdesktop/releases/download/v${PV}/Mercurygram-${PV}-source-full.tar.gz
	https://github.com/dkaraush/tlottie/archive/${TLOTTIE_COMMIT}.tar.gz
		-> tlottie-${TLOTTIE_COMMIT:0:10}.tar.gz
	https://github.com/i582/wallet-engine/archive/${WALLET_ENGINE_COMMIT}.tar.gz
		-> wallet-engine-${WALLET_ENGINE_COMMIT:0:10}.tar.gz
	https://raw.githubusercontent.com/desktop-app/patches/${PATCHES_COMMIT}/wallet-engine.patch
		-> ${PN}-wallet-engine-${PATCHES_COMMIT:0:10}.patch
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/${MY_P}"

LICENSE="Apache-2.0 BSD GPL-3-with-openssl-exception ISC LGPL-2+"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD ISC MIT MPL-2.0
	Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
REQUIRED_USE="?? ( qtwebengine webkit )"
IUSE="dbus enchant +fonts screencast wayland qtwebengine webkit +X"

CDEPEND="
	!net-im/telegram-desktop-bin
	app-arch/lz4:=
	dev-cpp/abseil-cpp:=
	dev-cpp/ada:=
	dev-cpp/cld3:=
	dev-cpp/toomanycooks
	dev-libs/glib:2
	dev-libs/libfido2:=
	dev-libs/openssl:=
	dev-libs/qr-code-generator:=
	dev-libs/xxhash
	>=dev-qt/qtbase-6.11:6=[dbus?,gui,network,opengl,ssl,wayland?,widgets]
	>=dev-qt/qtimageformats-6.11:6
	>=dev-qt/qtsvg-6.11:6
	qtwebengine? ( >=dev-qt/qtwebengine-6.11:6[widgets] )
	kde-frameworks/kcoreaddons:6
	media-libs/fontconfig:1.0
	media-libs/libjpeg-turbo:=
	media-libs/openal
	media-libs/rnnoise:=
	>=media-libs/tg_owt-0_pre20241202:=[screencast=,X=]
	>=media-video/ffmpeg-6:=[opus,vpx,x264]
	net-libs/tdlib:=[tde2e]
	sys-apps/hwloc:=
	virtual/minizip:=
	x11-libs/cairo
	x11-libs/pango
	!enchant? ( >=app-text/hunspell-1.7:= )
	enchant? ( app-text/enchant:= )
	webkit? ( wayland? (
		>=dev-qt/qtdeclarative-6.11:6
		>=dev-qt/qtwayland-6.11:6[compositor(+),qml]
	) )
"
RDEPEND="${CDEPEND}
	webkit? ( || ( net-libs/webkit-gtk:4.1 net-libs/webkit-gtk:6 ) )
"
DEPEND="${CDEPEND}
	>=dev-cpp/cppgir-2.0_p20240315
	dev-cpp/expected
	dev-cpp/expected-lite
	>=dev-cpp/ms-gsl-4.1.0
	dev-cpp/range-v3
	>=dev-libs/protobuf-21.12
"
BDEPEND="
	${PYTHON_DEPS}
	>=dev-build/cmake-3.16
	>=dev-cpp/cppgir-2.0_p20260226
	dev-qt/qtshadertools
	>=dev-util/gdbus-codegen-2.80.5-r1
	virtual/pkgconfig
	webkit? ( wayland? ( dev-util/wayland-scanner ) )
"
# NOTE: dev-cpp/expected-lite used indirectly by a dev-cpp/cppgir header file
# NOTE: sys-apps/hwloc is depended upon by dev-cpp/toomanycooks, but needs to
#       cause SLOT rebuilds here, as dev-cpp/toomanycooks is header-only

PATCHES=(
	"${FILESDIR}"/tdesktop-5.7.2-cstring.patch
	"${FILESDIR}"/tdesktop-5.8.3-cstdint.patch
	"${FILESDIR}"/tdesktop-5.14.3-system-cppgir.patch
)

pkg_pretend() {
	if [[ ${MERGE_TYPE} != binary ]]; then
		if has ccache ${FEATURES}; then
			ewarn "ccache does not work with ${PN} out of the box"
			ewarn "due to usage of precompiled headers"
			ewarn "check bug https://bugs.gentoo.org/715114 for more info"
			ewarn
		fi
	fi
}

pkg_setup() {
	rust_pkg_setup
	python-any-r1_pkg_setup
}

src_prepare() {
	pushd "${WORKDIR}/wallet-engine-${WALLET_ENGINE_COMMIT}" >/dev/null || die
	eapply "${DISTDIR}/${PN}-wallet-engine-${PATCHES_COMMIT:0:10}.patch"
	popd >/dev/null || die

	# One staticlib for tlottie and wallet-engine, as upstream does, because
	# two Rust staticlibs would each carry std and clash at link time.
	local umbrella="${WORKDIR}/tdesktop_rust"
	mkdir -p "${umbrella}/src" || die
	cat > "${umbrella}/Cargo.toml" <<-EOF || die
		[package]
		name = "tdesktop_rust"
		version = "0.1.0"
		edition = "2024"

		[dependencies]
		tlottie = { path = "../tlottie-${TLOTTIE_COMMIT}", features = ["c-api"] }
		wallet-engine = { path = "../wallet-engine-${WALLET_ENGINE_COMMIT}" }
	EOF
	printf 'pub use ::tlottie;\npub use ::wallet_engine;\n' \
		> "${umbrella}/src/lib.rs" || die
	# Seed the lock with wallet-engine's so the versions match CRATES.
	cp "${WORKDIR}/wallet-engine-${WALLET_ENGINE_COMMIT}/Cargo.lock" \
		"${umbrella}/" || die

	# Happily fail if libraries aren't found...
	find -type f \( -name 'CMakeLists.txt' -o -name '*.cmake' \) \
		\! -path './cmake/external/qt/package.cmake' \
		-print0 | xargs -0 sed -i \
		-e '/pkg_check_modules(/s/[^ ]*)/REQUIRED &/' \
		-e '/find_package(/s/)/ REQUIRED)/' \
		-e '/find_library(/s/)/ REQUIRED)/' \
		-e '/find_path(/s/)/ REQUIRED)/' || die
	# Make sure to check the excluded files for new
	# CMAKE_DISABLE_FIND_PACKAGE/CMAKE_REQUIRE_FIND_PACKAGE entries.

	# Some packages are found through pkg_check_modules, rather than find_package
	sed -e '/find_package(lz4 /d' -i cmake/external/lz4/CMakeLists.txt || die
	sed -e '/find_package(xxHash /d' -i cmake/external/xxhash/CMakeLists.txt || die
	sed -e '/find_package(minizip /d' -i cmake/external/minizip/CMakeLists.txt || die
	# KF6WindowSystem is only used with DESKTOP_APP_DISABLE_PRIVATE_QT_API
	sed -e '/find_package(KF${QT_VERSION_MAJOR}WindowSystem /d' \
		-i Telegram/lib_base/CMakeLists.txt || die

	# Greedily remove ThirdParty directories, keep only ones that interest us
	local keep=(
		libprisma  # Telegram-specific library, no stable releases
		tgcalls  # Telegram-specific library, no stable releases
		twidget  # Telegram-specific litehtml fork and renderer, no stable releases
		widget-sandbox  # Telegram-specific library with a QuickJS fork, no stable releases
		xdg-desktop-portal  # Only a few xml files are used with gdbus-codegen
		nova-safe  # Telegram-specific Nova JS engine fork, no stable releases
		zxcvbn  # Always bundled, see Telegram/cmake/lib_zxcvbn.cmake
	)
	for x in Telegram/ThirdParty/*; do
		has "${x##*/}" "${keep[@]}" || rm -r "${x}" || die
	done

	# openh264 and vpx are used only for bundled ffmpeg, which is not
	# built. opus cannot be emptied: lib_tgcalls links the target directly,
	# so point it at the system library.
	: > cmake/external/openh264/CMakeLists.txt || die
	: > cmake/external/vpx/CMakeLists.txt || die
	cat > cmake/external/opus/CMakeLists.txt <<-'EOF' || die
		add_library(external_opus INTERFACE IMPORTED GLOBAL)
		add_library(desktop-app::external_opus ALIAS external_opus)

		find_package(PkgConfig REQUIRED)
		pkg_check_modules(DESKTOP_APP_OPUS REQUIRED IMPORTED_TARGET opus)
		target_link_libraries(external_opus INTERFACE PkgConfig::DESKTOP_APP_OPUS)
	EOF

	# Control libdispatch dependency from here, as there's no
	# CMAKE_DISABLE_FIND_PACKAGE for find_library
	: > cmake/external/dispatch/CMakeLists.txt || die

	# Control QtDBus dependency from here, to avoid messing with QtGui.
	# QtGui will use find_package to find QtDbus as well, which
	# conflicts with the -DCMAKE_DISABLE_FIND_PACKAGE method.
	if ! use dbus; then
		sed -e '/find_package(Qt[^ ]* OPTIONAL_COMPONENTS/s/DBus *//' \
			-i cmake/external/qt/package.cmake || die
	fi

	# Control automagic dep only needed when USE="webkit wayland"
	if ! use webkit || ! use wayland; then
		sed -e 's/QT_CONFIG(wayland_compositor_quick)/0/' \
			-i Telegram/lib_webview/webview/platform/linux/webview_linux_compositor.h || die
	fi

	# Shut the CMake 4 QA checker up by removing unused CMakeLists files
	rm cmake/external/glib/cppgir/expected-lite/example/CMakeLists.txt || die
	rm cmake/external/glib/cppgir/expected-lite/test/CMakeLists.txt || die
	rm cmake/external/glib/cppgir/expected-lite/CMakeLists.txt || die

	# The widget helper's cargo build gets its own CARGO_HOME, which would
	# hide the vendored crates from cargo.eclass
	sed -e '/-DHELPER_CARGO_HOME=${widget_helper_rust_out}\/cargo)/d' \
		-i Telegram/cmake/lib_widget_helper_rust.cmake || die

	cmake_src_prepare
}

src_configure() {
	# CMake reads the generated wallet_engine.cpp at configure time, so the
	# Rust part is built here.
	local rust_out="${WORKDIR}/tdesktop_rust-out"
	local rust_target="${WORKDIR}/tdesktop_rust/$(cargo_target_dir)"
	mkdir -p "${rust_out}"/{lib,include/tlottie,include/wallet_engine} || die
	pushd "${WORKDIR}/tdesktop_rust" >/dev/null || die
	# The cdylib is for the bindgen. No --locked, cargo still adds tlottie.
	cargo_env "${CARGO}" rustc --lib $(usex debug "" --release) --offline \
		--crate-type staticlib --crate-type cdylib \
		|| die "cargo rustc tdesktop_rust failed"
	cp "${rust_target}/libtdesktop_rust.a" "${rust_out}/lib/" || die
	cp "${WORKDIR}/tlottie-${TLOTTIE_COMMIT}/include/tlottie.h" \
		"${rust_out}/include/tlottie/" || die
	# The bindgen runs `cargo metadata` in the current directory.
	CARGO_TARGET_DIR="${WORKDIR}/bindgen-target" cargo_env "${CARGO}" run \
		$(usex debug "" --release) --offline --locked \
		--manifest-path "${WORKDIR}/wallet-engine-${WALLET_ENGINE_COMMIT}/bindgen/cpp/bindgen/Cargo.toml" -- \
		--library --out-dir "${rust_out}/include/wallet_engine" \
		"${rust_target}/libtdesktop_rust.so" || die "wallet-engine bindgen failed"
	popd >/dev/null || die

	# Having user paths sneak into the build environment through the
	# XDG_DATA_DIRS variable causes all sorts of weirdness with cppgir:
	# - bug 909038: can't read from flatpak directories (fixed upstream)
	# - bug 920819: system-wide directories ignored when variable is set
	export XDG_DATA_DIRS="${ESYSROOT}/usr/share"

	# Evil flag (See https://bugs.gentoo.org/919201)
	filter-flags -fno-delete-null-pointer-checks

	# The ABI of media-libs/tg_owt breaks if the -DNDEBUG flag doesn't keep
	# the same state across both projects.
	# See https://bugs.gentoo.org/866055
	append-cppflags -DNDEBUG

	local no_webkit_wayland=$(use webkit && use wayland && echo no || echo yes)
	local use_webkit_wayland=$(use webkit && use wayland && echo yes || echo no)
	local no_qt_quick=$([[ $(usex qtwebengine) == yes || ${no_webkit_wayland} == no ]] && echo no || echo yes)
	local mycmakeargs=(
		-DQT_VERSION_MAJOR=6

		# Override new cmake.eclass defaults (https://bugs.gentoo.org/921939)
		# Upstream never tests this any other way
		-DCMAKE_DISABLE_PRECOMPILE_HEADERS=OFF

		# Control automagic dependencies on certain packages
		## These libraries are only used in lib_webview, for wayland
		## See Telegram/lib_webview/webview/platform/linux/webview_linux_compositor.h
		-DCMAKE_DISABLE_FIND_PACKAGE_Qt6Quick=${no_qt_quick}
		-DCMAKE_DISABLE_FIND_PACKAGE_Qt6QuickWidgets=${no_qt_quick}
		-DCMAKE_DISABLE_FIND_PACKAGE_Qt6WaylandCompositor=${no_webkit_wayland}

		# Make sure dependencies that aren't patched to be REQUIRED in
		# src_prepare, are found.  This was suggested to me by the telegram
		# devs, in lieu of having explicit flags in the build system.
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6DBus=$(usex dbus)
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6Quick=${use_webkit_wayland}
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6QuickWidgets=${use_webkit_wayland}
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6WaylandCompositor=${use_webkit_wayland}

		-DDESKTOP_APP_DISABLE_QT_PLUGINS=ON
		## Enables enchant and disables hunspell
		-DDESKTOP_APP_USE_ENCHANT=$(usex enchant)
		## Use system fonts instead of bundled ones
		-DDESKTOP_APP_USE_PACKAGED_FONTS=$(usex !fonts)
		-DDESKTOP_APP_USE_QTWEBENGINE=$(usex qtwebengine)

		-DDESKTOP_APP_TDESKTOP_RUST_LIBRARY="${rust_out}/lib/libtdesktop_rust.a"
		-DDESKTOP_APP_TLOTTIE_INCLUDE_DIR="${rust_out}/include/tlottie"
		-DDESKTOP_APP_WALLET_ENGINE_INCLUDE_DIR="${rust_out}/include/wallet_engine"
		-DTDESKTOP_CARGO="${CARGO}"
	)

	if [[ -n ${MY_TDESKTOP_API_ID} && -n ${MY_TDESKTOP_API_HASH} ]]; then
		einfo "Found custom API credentials"
		mycmakeargs+=(
			-DTDESKTOP_API_ID="${MY_TDESKTOP_API_ID}"
			-DTDESKTOP_API_HASH="${MY_TDESKTOP_API_HASH}"
		)
	else
		# https://github.com/telegramdesktop/tdesktop/blob/dev/snap/snapcraft.yaml
		# Building with snapcraft API credentials by default
		# Custom API credentials can be obtained here:
		# https://github.com/telegramdesktop/tdesktop/blob/dev/docs/api_credentials.md
		# After getting credentials you can export variables:
		#  export MY_TDESKTOP_API_ID="17349""
		#  export MY_TDESKTOP_API_HASH="344583e45741c457fe1862106095a5eb"
		# and restart the build"
		# you can set above variables (without export) in /etc/portage/env/net-im/telegram-desktop
		# portage will use custom variable every build automatically
		mycmakeargs+=(
			-DTDESKTOP_API_ID="611335"
			-DTDESKTOP_API_HASH="d524b414d21f4d37f08684c1df41ac9c"
		)
	fi

	cmake_src_configure
}

src_compile() {
	# The cppgir program causes the gen/gio/_types.hpp file to be updated.
	# Since this program can usually be invoked anywhere in the build process,
	# running it *after* some files depending on the header have been compiled
	# causes Telegram to be linked again during src_install().  This is a slow
	# process (especially with LTO), so we try to avoid it by running all
	# cppgir targets upfront.
	cmake_build $("${CMAKE_BINARY}" --build "${BUILD_DIR}" -t help | sed -n '/^[^/]*_cppgir:/s/:.*//p')
	cmake_build
	cmake_build  # Just in case, should say "no work to do"
}

pkg_postinst() {
	xdg_pkg_postinst
	if ! use X && ! use screencast; then
		ewarn "both the 'X' and 'screencast' USE flags are disabled, screen sharing won't work!"
		ewarn
	fi
	optfeature_header
	optfeature "AVIF, HEIF and JpegXL image support" kde-frameworks/kimageformats:6[avif,heif,jpegxl]
}
