# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# darwin_gen.py and the build helpers run on any Python 3.11 or newer
PYTHON_COMPAT=( python3_{11..15} )

inherit cmake optfeature python-any-r1 xdg

DESCRIPTION="Roblox on Linux through Roblox's macOS client"
HOMEPAGE="https://coderdayton.github.io/nightcap/ https://github.com/CoderDayton/nightcap-mac"

if [[ ${PV} == *9999* ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/CoderDayton/${PN}"
else
	# I don't want to maintain stable releases
	SRC_URI="https://github.com/CoderDayton/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

APPLE_TAGS=(
	'xnu-12377.121.6'
	'Libc-1752.120.2'
	'libpthread-539.100.4'
	'Libinfo-600'
	'dyld-1378'
	'libplatform-375.120.2'
	'libmalloc-812.100.31'
)
for tag in "${APPLE_TAGS[@]}"; do
	SRC_URI+=" https://github.com/apple-oss-distributions/${tag%-*}/archive/refs/tags/${tag}.tar.gz"
done
LLVM_VERSION=23.1.4
SRC_URI+=" https://github.com/llvm/llvm-project/releases/download/llvmorg-${LLVM_VERSION}/llvm-project-${LLVM_VERSION}.src.tar.xz"

LICENSE="Apache-2.0 BSD GPL-3 MIT"
SLOT="0"
IUSE="kde +keyring vr +webview"

COMMON_DEPEND="
	dev-cpp/nlohmann_json:=
	dev-libs/glib:=
	dev-libs/openssl:=
	dev-qt/qtbase:=
	dev-qt/qtdeclarative:=[vulkan]
	dev-qt/qtsvg:=
	kde-frameworks/kirigami:=
	>=llvm-core/llvm-${LLVM_VERSION}
	media-libs/fontconfig:=
	>=media-libs/libsdl3-3.4:=[vulkan]
	media-libs/libpng:=
	media-libs/sdl3-ttf:=
	media-libs/vulkan-loader
	media-video/ffmpeg:=
	net-misc/curl:=
	x11-themes/hicolor-icon-theme
	kde? ( kde-frameworks/kwindowsystem:= )
	keyring? ( app-crypt/libsecret:= )
	vr? ( media-libs/openxr-loader )
	webview? (
		gui-libs/gtk:=
		net-libs/webkit-gtk:6
	)
"
RDEPEND="${COMMON_DEPEND}"
DEPEND="${RDEPEND}"
BDEPEND="
	>=llvm-core/clang-${LLVM_VERSION}
	>=llvm-core/lld-${LLVM_VERSION}
	>=media-libs/VulkanMemoryAllocator-3.5.0
	dev-build/ninja
	dev-lang/python
	dev-qt/qtshadertools
	dev-util/spirv-headers
	dev-util/vulkan-headers
	virtual/pkgconfig
"

PATCHES=(
	# Clang 23 rejects the ErrnoCall partial specializations as ambiguous
	# (it matches the plain and the noexcept pattern for noexcept host
	# functions); replace them with a member template and wrap the five
	# address-taking uses. Verified against clang 23.1.8 and g++ 16.
	"${FILESDIR}"/nightcap-mac-9999-errno-clang.patch
)

src_unpack() {
	# git-r3 replaces the default src_unpack, so the tarball distfiles
	# (Apple headers, LLVM sources) would never be extracted otherwise.
	if declare -F git-r3_src_unpack >/dev/null; then
		git-r3_src_unpack
	fi
	default
}

src_prepare() {
	cmake_src_prepare
	# darwin_gen.py reads provided Apple header trees from NIGHTCAP_APPLE_OSS,
	# one folder per tag. Portage unpacks the distfiles into ${WORKDIR}, while
	# src_prepare runs in ${S}, so build the symlink farm in ${WORKDIR}.
	mkdir -p "${WORKDIR}/apple-oss"
	local tag
	for tag in "${APPLE_TAGS[@]}"; do
		ln -sfn "../${tag%-*}-${tag}" "${WORKDIR}/apple-oss/${tag}"
	done
}

src_configure() {
	# src/air finds libLLVM and the llvm-c headers itself, but only in
	# /usr/lib, /usr/lib64 and /usr/include; Gentoo keeps them under
	# /usr/lib/llvm/<slot>. Point CMake at the newest slot that has both.
	local llvm_root d
	for d in "${EPREFIX}"/usr/lib/llvm/*/; do
		d=${d%/}
		if [[ -f ${d}/include/llvm-c/BitReader.h ]] &&
			[[ -f ${d}/lib64/libLLVM.so || -f ${d}/lib/libLLVM.so ]]; then
			llvm_root=${d}
		fi
	done
	local -a llvm_paths=()
	if [[ -n ${llvm_root} ]]; then
		llvm_paths=(
			-DCMAKE_LIBRARY_PATH="${llvm_root}/lib64;${llvm_root}/lib"
			-DCMAKE_INCLUDE_PATH="${llvm_root}/include"
		)
	fi

	local mycmakeargs=(
		-DNIGHTCAP_SDL=ON
		-DNIGHTCAP_CURL=ON
		-DNIGHTCAP_UI=ON
		-DNIGHTCAP_FFMPEG=ON
		-DNIGHTCAP_KWINDOWSYSTEM=$(usex kde ON OFF)
		-DNIGHTCAP_LIBSECRET=$(usex keyring ON OFF)
		-DNIGHTCAP_VR=$(usex vr ON OFF)
		-DNIGHTCAP_WEBVIEW=$(usex webview ON OFF)
		-DNIGHTCAP_LLVM_SOURCE_DIR="${WORKDIR}/llvm-project-${LLVM_VERSION}.src"
		"${llvm_paths[@]}"
		# The sandbox denies writes to ~/.cache; empty keeps no build cache.
		-DNIGHTCAP_LIBCXX_CACHE_DIR=
		-DCMAKE_BUILD_TYPE=Release
		-DBUILD_TESTING=OFF
	)
	NIGHTCAP_APPLE_OSS="${WORKDIR}/apple-oss" cmake_src_configure
}

src_compile() {
	NIGHTCAP_APPLE_OSS="${WORKDIR}/apple-oss" cmake_src_compile
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "Feral Gamemode support" games-util/gamemode
}
