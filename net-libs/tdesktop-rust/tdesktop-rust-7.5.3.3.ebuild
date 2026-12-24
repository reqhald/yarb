# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	aead@0.5.2
	aes@0.8.4
	android_system_properties@0.1.7
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	anyhow@1.0.104
	anyhow@1.0.105
	arrayvec@0.7.9
	askama@0.13.1
	askama@0.16.0
	askama@0.16.1
	askama_derive@0.13.1
	askama_derive@0.16.0
	askama_derive@0.16.1
	askama_macros@0.16.0
	askama_macros@0.16.1
	askama_parser@0.13.0
	askama_parser@0.16.0
	askama_parser@0.16.1
	async-trait@0.1.89
	autocfg@1.5.1
	base64@0.22.1
	base64ct@1.8.3
	basic-toml@0.1.10
	bitflags@2.13.1
	bitflags@2.13.2
	bitstream-io@4.10.0
	bitvec@1.1.1
	block-buffer@0.10.4
	bnum@0.12.1
	bumpalo@3.20.4
	bytes@1.12.2
	camino@1.2.5
	camino@1.2.6
	cargo-platform@0.3.3
	cargo_metadata@0.23.1
	cc@1.12.0
	cfg-if@1.0.4
	cfg-if@1.0.5
	chrono@0.4.45
	cipher@0.4.4
	clap@4.6.6
	clap_builder@4.6.6
	clap_derive@4.6.4
	clap_lex@1.1.0
	colorchoice@1.0.5
	const-oid@0.9.6
	convert_case@0.11.0
	core-foundation-sys@0.8.7
	cpufeatures@0.2.17
	crc-catalog@2.5.0
	crc@3.4.0
	crypto-common@0.1.7
	crypto_box@0.9.1
	crypto_secretbox@0.1.1
	curve25519-dalek-derive@0.1.1
	curve25519-dalek@4.1.3
	deluxe-core@0.5.0
	deluxe-macros@0.5.0
	deluxe@0.5.0
	der@0.7.10
	digest@0.10.7
	displaydoc@0.2.7
	ed25519-dalek@2.2.0
	ed25519@2.2.3
	equivalent@1.0.2
	equivalent@1.0.3
	errno@0.3.14
	errno@0.3.15
	fastnum@0.7.5
	fastrand@2.5.0
	fiat-crypto@0.2.9
	find-msvc-tools@0.1.16
	form_urlencoded@1.2.3
	fs-err@3.3.1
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
	glob@0.3.4
	goblin@0.8.2
	hashbrown@0.17.1
	hashbrown@0.17.2
	heck@0.4.1
	heck@0.5.0
	hex@0.4.3
	hmac@0.12.1
	iana-time-zone-haiku@0.1.2
	iana-time-zone@0.1.65
	icu_collections@2.4.0
	icu_locale_core@2.4.0
	icu_normalizer@2.4.0
	icu_normalizer_data@2.4.0
	icu_properties@2.4.0
	icu_properties_data@2.4.0
	icu_provider@2.4.0
	idna@1.1.0
	idna_adapter@1.2.2
	if_chain@1.0.3
	indexmap@2.14.0
	indexmap@2.14.2
	inout@0.1.4
	is_terminal_polyfill@1.70.2
	itoa@1.0.18
	itoa@1.0.19
	js-sys@0.3.107
	libc@0.2.189
	libc@0.2.191
	libm@0.2.16
	linux-raw-sys@0.12.1
	litemap@0.8.3
	lock_api@0.4.14
	log@0.4.33
	log@0.4.35
	memchr@2.8.3
	minimal-lexical@0.2.1
	no_std_io2@0.9.4
	nom@7.1.3
	num-bigint@0.4.8
	num-integer@0.1.47
	num-traits@0.2.19
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	opaque-debug@0.3.1
	ordered-float@2.10.1
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	password-hash@0.5.0
	paste@1.0.15
	pbkdf2@0.12.2
	percent-encoding@2.3.2
	pin-project-lite@0.2.19
	pkcs8@0.10.2
	plain@0.2.3
	poly1305@0.8.0
	potential_utf@0.1.6
	proc-macro-crate@1.3.1
	proc-macro-crate@3.5.0
	proc-macro2@1.0.107
	quote@1.0.47
	r-efi@5.3.0
	r-efi@6.0.0
	radium@0.7.0
	rand_core@0.6.4
	redox_syscall@0.5.18
	rustc-hash@2.1.3
	rustc_version@0.4.1
	rustix@1.1.4
	rustix@1.1.6
	rustversion@1.0.23
	salsa20@0.10.2
	scopeguard@1.2.0
	scroll@0.12.0
	scroll_derive@0.12.1
	semver@1.0.28
	serde-aux@4.7.0
	serde-value@0.7.0
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_json@1.0.157
	serde_spanned@1.1.1
	serde_spanned@1.1.3
	sha2@0.10.9
	shlex@2.0.1
	signature@2.2.0
	siphasher@1.0.3
	siphasher@1.0.4
	slab@0.4.12
	smallvec@1.16.6
	smawk@0.3.3
	spki@0.7.3
	stable_deref_trait@1.2.1
	static_assertions@1.1.0
	strsim@0.10.0
	strsim@0.11.1
	subtle@2.6.1
	syn@2.0.119
	syn@3.0.10
	syn@3.0.3
	synstructure@0.14.0
	tap@1.0.1
	tempfile@3.27.0
	textwrap@0.16.2
	textwrap@0.16.4
	thiserror-impl@2.0.17
	thiserror-impl@2.0.20
	thiserror@2.0.17
	thiserror@2.0.20
	tinystr@0.8.5
	toml@1.1.4+spec-1.1.0
	toml@1.2.3+spec-1.1.0
	toml_datetime@0.6.11
	toml_datetime@1.1.1+spec-1.1.0
	toml_datetime@1.1.3+spec-1.1.0
	toml_edit@0.19.15
	toml_edit@0.25.21+spec-1.1.0
	toml_parser@1.1.3+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	toml_writer@1.1.2+spec-1.1.0
	toml_writer@1.2.0+spec-1.1.0
	ton_core@0.1.4
	ton_macros@0.1.2
	topological-sort@0.2.2
	typenum@1.20.1
	unicode-ident@1.0.24
	unicode-ident@1.0.27
	unicode-linebreak@0.1.5
	unicode-segmentation@1.13.3
	unicode-width@0.2.2
	unicode-width@0.2.3
	uniffi@0.32.0
	uniffi_bindgen@0.32.0
	uniffi_core@0.32.0
	uniffi_internal_macros@0.32.0
	uniffi_macros@0.32.0
	uniffi_meta@0.32.0
	uniffi_pipeline@0.32.0
	uniffi_udl@0.32.0
	universal-hash@0.5.1
	url@2.5.9
	utf8_iter@1.1.0
	utf8parse@0.2.2
	utf_types@1.0.0
	version_check@0.9.5
	wasi@0.11.1+wasi-snapshot-preview1
	wasip2@1.0.4+wasi-0.2.12
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.130
	weedle2@5.0.0
	windows-core@0.62.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.2.1
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.61.2
	winnow@0.5.40
	winnow@0.7.15
	winnow@1.0.4
	winnow@1.0.5
	wit-bindgen@0.57.1
	writeable@0.6.4
	wyz@0.5.1
	yoke-derive@0.8.4
	yoke@0.8.4
	zerofrom-derive@0.1.8
	zerofrom@0.1.8
	zeroize@1.9.0
	zeroize_derive@1.5.0
	zerotrie@0.2.5
	zerovec-derive@0.11.7
	zerovec@0.11.9
	zmij@1.0.23
"

RUST_MIN_VER="1.96.1"
inherit cargo

DESCRIPTION="Rust libraries of Telegram Desktop, bundled into one static archive"
HOMEPAGE="https://github.com/Mercurygram/mdesktop"

# Revisions pinned by Telegram/build/prepare/prepare.py of mdesktop ${PV}
TLLOTTIE_COMMIT="92df98dc209bc39b1e567ec74a8c86a0af5239de"
WALLET_ENGINE_COMMIT="e59e0d89d7ee90c388bf36e3334c5b276f396697"
TINYASR_COMMIT="e034289132667fa8e87dd8d474a4dc59d447b2dc"
TINYLID_COMMIT="dc720ee2289ff0cbf5959a888294be1b928ac072"
TMATH_COMMIT="07d318749f99f6fb876d94191fb816595eb32eb3"
TMARKDOWN_COMMIT="dd7cf4866be733acc1e22becc257143f4720c198"
PATCHES_COMMIT="9750a8774dc61e734a665b9679d80efc82ee1294"

SRC_URI="
	https://github.com/dkaraush/tlottie/archive/${TLLOTTIE_COMMIT}.tar.gz
		-> tlottie-${TLLOTTIE_COMMIT:0:10}.tar.gz
	https://github.com/dkaraush/tinyasr/archive/${TINYASR_COMMIT}.tar.gz
		-> tinyasr-${TINYASR_COMMIT:0:10}.tar.gz
	https://github.com/dkaraush/tinylid/archive/${TINYLID_COMMIT}.tar.gz
		-> tinylid-${TINYLID_COMMIT:0:10}.tar.gz
	https://github.com/desktop-app/tmath/archive/${TMATH_COMMIT}.tar.gz
		-> tmath-${TMATH_COMMIT:0:10}.tar.gz
	https://github.com/desktop-app/tmarkdown/archive/${TMARKDOWN_COMMIT}.tar.gz
		-> tmarkdown-${TMARKDOWN_COMMIT:0:10}.tar.gz
	https://github.com/i582/wallet-engine/archive/${WALLET_ENGINE_COMMIT}.tar.gz
		-> wallet-engine-${WALLET_ENGINE_COMMIT:0:10}.tar.gz
	https://github.com/desktop-app/patches/archive/${PATCHES_COMMIT}.tar.gz
		-> desktop-app-patches-${PATCHES_COMMIT:0:10}.tar.gz
	${CARGO_CRATE_URIS}
"

# The umbrella manifest ships inside the mdesktop source tarball, not the
# Mercurygram git repository; it is carried here as delivered. The build
# resolves offline from the vendored crates, so no lock is needed.
S="${WORKDIR}/tdesktop_rust"

LICENSE="Apache-2.0 GPL-3 GPL-3+ MIT"
# Dependent crate licenses
LICENSE+=" Apache-2.0 BSD MIT MPL-2.0 Unicode-3.0"

SLOT="0"
#KEYWORDS="~amd64 ~arm64"

src_prepare() {
	# Name the checkouts the way the prepare stage does, so the umbrella
	# manifest's relative path dependencies resolve.
	mv "${WORKDIR}/tlottie-${TLLOTTIE_COMMIT}" "${WORKDIR}/tlottie" || die
	mv "${WORKDIR}/tinyasr-${TINYASR_COMMIT}" "${WORKDIR}/tinyasr" || die
	mv "${WORKDIR}/tinylid-${TINYLID_COMMIT}" "${WORKDIR}/tinylid" || die
	mv "${WORKDIR}/tmath-${TMATH_COMMIT}" "${WORKDIR}/tmath" || die
	mv "${WORKDIR}/tmarkdown-${TMARKDOWN_COMMIT}" "${WORKDIR}/tmarkdown" || die
	mv "${WORKDIR}/wallet-engine-${WALLET_ENGINE_COMMIT}" "${WORKDIR}/wallet-engine" || die
	mv "${WORKDIR}/patches-${PATCHES_COMMIT}" "${WORKDIR}/patches" || die

	mkdir -p "${S}/src" || die
	cp "${WORKDIR}"/patches/tdesktop_rust/Cargo.{toml,lock} "${S}" || die
	printf '%s\n' \
		'pub use ::tlottie;' \
		'pub use ::wallet_engine;' \
		'pub use ::tinyasr;' \
		'pub use ::tinylid;' \
		'pub use ::tmath_c;' \
		'pub use ::tmarkdown_c;' \
		> "${S}/src/lib.rs" || die

	pushd "${WORKDIR}/wallet-engine" >/dev/null || die
	eapply "${WORKDIR}"/patches/wallet-engine.patch
	popd >/dev/null || die

	default
}

src_compile() {
	# One archive for all six libraries, as upstream builds it: a Rust
	# staticlib carries its own copy of std, so two of them define the
	# runtime symbols twice and the linker refuses the binary.
	local -a cfg=(
		--config "profile.release.opt-level='z'"
		--config "profile.release.lto='thin'"
		--config "profile.release.codegen-units=1"
		--config "profile.release.panic='unwind'"
		--config "profile.release.package.tlottie.opt-level=3"
		--config "profile.release.package.tinyasr.opt-level=3"
		--config "profile.release.package.tinylid.opt-level=3"
		--config "profile.release.package.tmath.opt-level=3"
		--config "profile.release.package.tmarkdown.opt-level=3"
	)
	cargo_env "${CARGO}" rustc --lib --release --offline \
		--crate-type staticlib "${cfg[@]}" \
		|| die "cargo rustc failed"

	# The cdylib is bindgen input only, and is built without RUSTFLAGS:
	# -Clinker-plugin-lto lets linker LTO drop the unreferenced
	# UNIFFI_META statics that library-mode bindgen extracts, and bindgen
	# then generates nothing without failing. cargo_env hands cargo the
	# ambient RUSTFLAGS whatever the caller sets, so the variable has to
	# be gone before it runs — a subshell unset does that.
	(
		unset RUSTFLAGS
		cargo_env "${CARGO}" rustc --lib --release --offline \
			--crate-type cdylib "${cfg[@]}"
	) || die "cargo rustc cdylib failed"

	# The wallet engine C++ bindings are generated from the cdylib.
	mkdir -p "${WORKDIR}/wallet-engine-bindings" || die
	CARGO_TARGET_DIR="${WORKDIR}/bindgen-target" \
	cargo_env "${CARGO}" run --locked --offline \
		--manifest-path "${WORKDIR}/wallet-engine/bindgen/cpp/bindgen/Cargo.toml" -- \
		--library --out-dir "${WORKDIR}/wallet-engine-bindings" \
		"${S}/$(cargo_target_dir)/libtdesktop_rust.so" \
		|| die "wallet-engine bindgen failed"
	[[ -f "${WORKDIR}/wallet-engine-bindings/wallet_engine.hpp" ]] \
		|| die "wallet-engine bindgen produced no bindings"
}

src_install() {
	insinto /usr/$(get_libdir)
	doins "${S}/$(cargo_target_dir)/libtdesktop_rust.a"

	insinto /usr/include/tlottie
	doins "${WORKDIR}/tlottie/include/tlottie.h"

	insinto /usr/include/tinyasr
	doins "${WORKDIR}/tinyasr/include/tinyasr.h"

	insinto /usr/include/tinylid
	doins "${WORKDIR}/tinylid/include/tinylid.h"

	insinto /usr/include/tmath
	doins "${WORKDIR}/tmath/include/tmath.h"
	# The consumer compiles the replay sources; upstream lays them out flat
	# next to the header.
	cp -R "${WORKDIR}/tmath/replay/." "${D}/usr/include/tmath/" || die

	insinto /usr/include/tmarkdown
	doins "${WORKDIR}/tmarkdown/include/tmarkdown.h"

	insinto /usr/include/wallet_engine
	doins "${WORKDIR}"/wallet-engine-bindings/*.hpp "${WORKDIR}"/wallet-engine-bindings/*.cpp
}
