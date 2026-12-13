# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module shell-completion systemd

DESCRIPTION="General-purpose coding agent in one Go binary"
HOMEPAGE="https://coddy.dev"
SRC_URI="https://github.com/coddy-project/coddy-agent/archive/${PV}.tar.gz -> ${P}.tar.gz"
SRC_URI+=" https://github.com/reqhald/coddy-agent/releases/download/${PV}/coddy-agent-${PV}-vendor.tar.xz"

S="${WORKDIR}/coddy-agent-${PV}"

LICENSE="Apache-2.0 BSD BSD-2 MIT MPL-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="+browser +cli +cron +memory +metrics +pachca +server +swarm +telegram"
RESTRICT="test"

BDEPEND=">=dev-lang/go-1.26.0"
RDEPEND="dev-vcs/git"

src_compile() {
	local mod="github.com/EvilFreelancer/coddy-agent"
	local -a tags=()
	local t flag

	for t in $(make print-lint-tags-no-ui | tr ',' ' '); do
		case ${t} in
			gateway|desktop) continue ;;
			scheduler) flag=cron ;;
			http) flag=server ;;
			*) flag=${t} ;;
		esac
		use "${flag}" && tags+=( "${t}" )
	done

	use telegram && tags+=( gateway.telegram )
	use pachca && tags+=( gateway.pachca )

	emake TAGS="$(IFS=,; printf '%s' "${tags[*]}")" \
		LDFLAGS="-s -w -X ${mod}/internal/version.Version=${PV} -linkmode external -extldflags '${LDFLAGS}'"
}

src_install() {
	dobin build/coddy
	doman packaging/man/coddy.1
	systemd_douserunit packaging/systemd/coddy.service
	newbashcomp packaging/completions/coddy.bash "${PN}"
	newzshcomp packaging/completions/coddy.zsh "_${PN}"
	dodoc config.example.yaml
}
