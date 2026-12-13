# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module optfeature shell-completion

DESCRIPTION="Fast and secure initramfs generator"
HOMEPAGE="https://github.com/anatol/booster"
if [[ "${PV}" = 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="${HOMEPAGE}.git"

	src_unpack() {
		git-r3_src_unpack
		go-module_live_vendor
	}
else
	SRC_URI="https://github.com/anatol/${PN}/archive/${PV}.tar.gz -> ${P}.tar.gz"
	SRC_URI+=" https://filebin.net/7vj4q8lsoeiqltnt/booster-0.13-deps.tar.xz" # TODO: Move tarball to a git repo
	KEYWORDS="~amd64"
fi

LICENSE="MIT"
SLOT="0"
IUSE="man +kernel-install"

BDEPEND="
	man? ( app-text/ronn-ng )
	>=dev-lang/go-1.26

"

PATCHES=(
	"${FILESDIR}/${PN}-libpath-fix.patch"
	"${FILESDIR}/${PN}-term-env.patch"
)

src_compile() {
	if use man; then
		ronn docs/manpage.md || die "ronn failed"
	fi

	cd generator || die "cd failed"
	ego build

	cd ../init || die "cd failed"
	ego build
}

src_install() {
	newbin generator/generator "${PN}"
	exeinto "/usr/lib/${PN}"
	doexe init/init
	if use kernel-install; then
		exeinto /usr/lib/kernel/install.d
		doexe packaging/common/50-booster.install
	fi
	use man && newman docs/manpage.1 "${PN}.1"
	newbashcomp contrib/completion/bash "${PN}"
}

pkg_postinst() {
	optfeature "emergency shell at boot time" sys-apps/busybox[static]
	optfeature "clevis Yubikey challenge-response support" sys-auth/yubikey-personalization-gui
	optfeature "systemd-cryptenroll with FIDO2" sys-apps/systemd[fido2]
}

