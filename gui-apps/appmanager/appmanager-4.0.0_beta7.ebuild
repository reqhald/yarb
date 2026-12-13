# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit gnome2-utils meson vala xdg

MY_PV="${PV//_/-}"
DESCRIPTION="AppImage installer and management application"
HOMEPAGE="https://github.com/kem-a/AppManager"
SRC_URI="https://github.com/kem-a/AppManager/archive/v${MY_PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/AppManager-${MY_PV}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test +seccomp wayland"
RESTRICT="!test? ( test )"

DEPEND="
	>=dev-libs/glib-2.84:=
	>=gui-libs/gtk-4.22:4=
	>=gui-libs/libadwaita-1.6:1=
	>=dev-libs/json-glib-1.0:=
	>=net-libs/libsoup-3.0:=
	>=net-libs/gnutls-3.6.13:=
	app-crypt/libsecret:=
	>=dev-libs/libgee-0.8.5:0.8=
	seccomp? ( sys-libs/libseccomp:= )
	wayland? ( dev-libs/wayland:= )
"
RDEPEND="${DEPEND}
	sys-apps/bubblewrap
	sys-fs/squashfuse
	sys-fs/squashfs-tools
	sys-fs/dwarfs
	net-misc/zsync-rs
	sys-fs/fuse
	sys-apps/xdg-dbus-proxy
"
BDEPEND="
	>=dev-build/meson-0.64
	>=sys-devel/gettext-0.19.8
	virtual/pkgconfig

	$(vala_depend)
	wayland? ( dev-util/wayland-scanner )
	>=gui-libs/libadwaita-1.6:1[vala]
	app-crypt/libsecret[vala]
	>=dev-libs/libgee-0.8.5:0.8[introspection]
"

src_prepare() {
	vala_setup
	sed -e '/install: true,/,+1d' -e '/^gnome\.post_install(/,/^)/d' \
			-i data/meson.build || die
	default
}

src_configure() {
	local emesonargs=(
		-Dbundle_dwarfs=false
		-Dbundle_zsync=false
		-Dbundle_unsquashfs=false
		-Dbundle_squashfuse=false
		$(meson_boolean test build_tests)
		$(meson_feature seccomp)
		$(meson_feature wayland wayland_security_context)
	)

	meson_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
