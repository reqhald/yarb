# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake optfeature xdg

DESCRIPTION="Experimental Roblox compatibility runtime for Linux and FreeBSD"
HOMEPAGE="https://coderdayton.github.io/nightcap/ https://github.com/CoderDayton/nightcap"

if [[ ${PV} == *9999* ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/CoderDayton/${PN}"
	EGIT_SUBMODULES=( third_party/libjnivm third_party/Vulkan-Headers )
else
	# I don't want to maintain stable releases
	SRC_URI="https://github.com/komaruworld/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

LICENSE="Apache-2.0 BSD GPL-2 MIT"
SLOT="0"

COMMON_DEPEND="
	dev-cpp/nlohmann_json:=
	dev-libs/capstone:=
	dev-libs/glib:=
	virtual/libelf
	dev-libs/libutf8proc:=
	dev-libs/openssl:=
	gui-libs/gtk:=
	gui-libs/libadwaita:=
	media-libs/fontconfig:=
	>=media-libs/libsdl3-3.4:=[vulkan]
	media-libs/libplacebo:=
	media-libs/libpng:=
	media-libs/sdl3-ttf:=
	net-libs/webkit-gtk:6
	app-crypt/libsecret:=
	net-misc/curl:=
	virtual/zlib
	virtual/minizip
"
DEPEND="${COMMON_DEPEND}
	media-libs/libglvnd
"
RDEPEND="${COMMON_DEPEND}
	!games-emulation/mocktail
	media-libs/vulkan-loader
"
BDEPEND="
	llvm-core/lld
	virtual/pkgconfig
"

PATCHES=(
        "${FILESDIR}/bionic-abi-exports-fortify0.patch"
)


src_prepare () {
	sed -i \
    's|add_subdirectory(third_party/Vulkan-Headers EXCLUDE_FROM_ALL)|find_package(VulkanHeaders CONFIG REQUIRED)|' \
    CMakeLists.txt || exit 1
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DMOCKTAIL_DEFAULT_COMPATIBILITY_MANIFEST=/usr/share/mocktail/metadata/roblox_compatibility.json
		-DMOCKTAIL_DEFAULT_SIGNING_TRUST_MANIFEST=/usr/share/mocktail/metadata/roblox_signing_certificates.json
		-DMOCKTAIL_ENABLE_UPSTREAM_JNIVM=OFF
		-DCMAKE_BUILD_TYPE=Release
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "Feral Gamemode support" games-util/gamemode
}
