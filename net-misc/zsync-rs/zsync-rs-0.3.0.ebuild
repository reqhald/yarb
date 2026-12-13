# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	adler2@2.0.1
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	base64@0.23.1
	block-buffer@0.12.0
	bytes@1.12.1
	cc@1.10.0
	cfg-if@1.0.5
	clap@4.6.7
	clap_builder@4.6.7
	clap_derive@4.6.7
	clap_lex@1.1.1
	colorchoice@1.0.5
	const-oid@0.10.2
	cpufeatures@0.3.1
	crc32fast@1.5.3
	crypto-common@0.2.1
	digest@0.11.2
	find-msvc-tools@0.1.15
	flate2@1.1.10
	getrandom@0.2.17
	heck@0.5.0
	http@1.5.0
	httparse@1.10.1
	hybrid-array@0.4.8
	is_terminal_polyfill@1.70.2
	itoa@1.0.18
	libc@0.2.191
	log@0.4.34
	md4@0.11.0
	miniz_oxide@0.9.1
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	percent-encoding@2.3.2
	proc-macro2@1.0.107
	quote@1.0.47
	ring@0.17.14
	rustls-pki-types@1.15.1
	rustls-webpki@0.103.16
	rustls@0.23.46
	sha1@0.11.0
	shlex@2.0.1
	simd-adler32@0.3.10
	strsim@0.11.1
	subtle@2.6.1
	syn@3.0.9
	thiserror-impl@2.0.21
	thiserror@2.0.21
	typenum@1.19.0
	unicode-ident@1.0.27
	untrusted@0.9.0
	ureq-proto@0.6.5
	ureq@3.5.0
	utf8-zero@0.8.1
	utf8parse@0.2.2
	wasi@0.11.1+wasi-snapshot-preview1
	webpki-roots@1.0.11
	windows-link@0.2.1
	windows-sys@0.52.0
	windows-sys@0.61.2
	windows-targets@0.52.6
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.52.6
	zeroize@1.9.1
	zlib-rs@0.6.8
"
inherit cargo

DESCRIPTION="A fast Rust implementation of zsync"
HOMEPAGE="https://github.com/QaidVoid/zsync-rs"
SRC_URI="
	https://github.com/QaidVoid/${PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+=" Apache-2.0 BSD CDLA-Permissive-2.0 ISC MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	!net-misc/zsync:=
"
RDEPEND="${DEPEND}"

src_install() {
	cargo_src_install
	dosym zsync /usr/bin/zsync-rs
}

