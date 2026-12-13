# Copyright 1999-2026 Gentoo Foundation
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{9..14} )
inherit distutils-r1 pypi

DESCRIPTION="Rofi frontend for Bitwarden"
HOMEPAGE="
	https://github.com/fdw/rofi-rbw
	https://pypi.org/project/rofi-rbw/
"

SLOT="0"
LICENSE="MIT"
KEYWORDS="~amd64 ~x86"
IUSE=""

RDEPEND="
	>=dev-lang/python-exec-2
	>=dev-python/configargparse-1.5
	>=dev-python/typer-0.9.0
	>=app-admin/rbw-1.14
"

DEPEND=""
BDEPEND="
	dev-python/hatch-vcs
	dev-python/hatchling
"

python_prepare_all() {
	rm -rf "/vendor" 2>/dev/null || true
	distutils-r1_python_prepare_all
}

python_install_all() {
	distutils-r1_python_install_all
	newdoc README.md README
}
