# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit gnome2-utils

DESCRIPTION="Configurable extension for Nautilus to copy path, URI, name or content"
HOMEPAGE="https://github.com/chr314/nautilus-copy-path"
SRC_URI="https://github.com/chr314/nautilus-copy-path/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-python/nautilus-python
"

src_install() {
        local extdir=/usr/share/nautilus-python/extensions
        insinto "${extdir}"
        doins nautilus-copy-path.py
        insinto "${extdir}/nautilus-copy-path"
        doins nautilus_copy_path.py translation.py config.json
        insinto "${extdir}/nautilus-copy-path/translations"
        doins translations/*.json
        einstalldocs
}
