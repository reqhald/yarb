#!/usr/bin/env bash
#
# bump-androidmic.sh — update media-sound/AndroidMic to a new upstream release.
#
# `pycargoebuild -i` refreshes the CRATES/GIT_CRATES/LICENSE blocks of an
# existing ebuild, but this package needs extra care that pycargoebuild knows
# nothing about:
#
#   * libcosmic reaches the iced crates through its iced git submodule;
#     GitHub archives omit submodule contents, so the lock's iced-family
#     sources must be repointed at pop-os/iced@<submodule pin> before
#     pycargoebuild can scan licenses (it crashes otherwise), and the
#     resulting iced-family GIT_CRATES entries must be stripped again
#     (a config patch for a source nothing depends on breaks offline
#     resolution — verified).
#   * speexdsp-sys vendors speexdsp through another submodule; at build
#     time the ebuild injects it (src_prepare), but its pin still has to
#     be tracked here.
#   * rnnoise2-sys downloads its model at build time; the model version is
#     pinned in its build.rs (LAST_MODEL_VERSION) and carried as a distfile.
#   * 2.2.12-era cosmic-text [patch] double-slash typo (gone on main; the
#     lock normalization below is a no-op once it is).
#
# Automated: skeleton copy, tarball fetch, pin discovery (Cargo.lock +
# GitHub contents API), lock prep, pycargoebuild in-place update,
# GIT_CRATES cleanup, ebuild variable updates, submodule/model distfile
# fetching, Manifest, pkgcheck.
#
# Usage:
#   bump-androidmic.sh <version> [--tarball PATH] [--build] [--keep]
#
#   <version>       new PV, e.g. 2.2.13
#   --tarball PATH  use this local tarball instead of fetching the tag archive
#   --build         run `ebuild compile` + `ebuild install` at the end
#   --keep          keep the scratch directory (default: removed on exit)
#
# Environment:
#   PKGDIR     package directory   (default: ~/yarb/media-sound/AndroidMic)
#   DISTDIR    distfiles directory (default: portage's)
#   EXTRA_ICED space-separated extra crate names to treat as iced-family —
#              use if a future libcosmic moves crates around and
#              pycargoebuild crashes with "Package X not found in crate
#              libcosmic-...": add X here and re-run.

set -euo pipefail

die() { echo "error: $*" >&2; exit 1; }
info() { echo "==> $*"; }

case "${1:-}" in
	-h|--help) sed -n '3,40p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
esac

NEWPV="${1:-}"
[[ -n $NEWPV ]] || die "usage: bump-androidmic.sh <version> [--tarball PATH] [--build] [--keep]"
shift
TARBALL=""; BUILD=0; KEEP=0
while [[ $# -gt 0 ]]; do
	case "$1" in
		--tarball) TARBALL=${2:?--tarball needs a path}; shift 2 ;;
		--build)   BUILD=1; shift ;;
		--keep)    KEEP=1; shift ;;
		*)         die "unknown argument: $1" ;;
	esac
done

PKGDIR=${PKGDIR:-$HOME/yarb/media-sound/AndroidMic}
DISTDIR=${DISTDIR:-$(portageq envvar DISTDIR)}
EBUILD=$PKGDIR/AndroidMic-$NEWPV.ebuild
SPEEXDSP_REPO=xiph/speexdsp

command -v pycargoebuild >/dev/null || die "pycargoebuild not found"
command -v pkgdev >/dev/null || die "pkgdev not found"
command -v curl >/dev/null || die "curl not found"
[[ -d $PKGDIR ]] || die "no such package directory: $PKGDIR"
[[ -d $DISTDIR && -w $DISTDIR ]] || die "distfiles dir not writable: $DISTDIR"

WORK=$(mktemp -d /tmp/bump-androidmic.XXXXXX)
trap '[[ $KEEP == 1 ]] || rm -rf "$WORK"' EXIT

# ------------------------------------------------------------- skeleton ebuild
if [[ -f $EBUILD ]]; then
	info "updating existing $(basename "$EBUILD") in place"
else
	OLD=$(ls "$PKGDIR"/AndroidMic-*.ebuild 2>/dev/null | sort -V | tail -1) \
		|| die "no AndroidMic-*.ebuild in $PKGDIR to copy from"
	info "copying $(basename "$OLD") -> $(basename "$EBUILD")"
	cp "$OLD" "$EBUILD"
fi

# ------------------------------------------------------------------- tarball
TAG_TARBALL=$DISTDIR/AndroidMic-$NEWPV.tar.gz
if [[ -n $TARBALL ]]; then
	[[ -f $TARBALL ]] || die "no such tarball: $TARBALL"
	cp "$TARBALL" "$TAG_TARBALL"
elif [[ -f $TAG_TARBALL ]]; then
	info "tarball already in distfiles: $(basename "$TAG_TARBALL")"
else
	info "fetching tag archive $NEWPV"
	curl -sfL "https://github.com/teamclouday/AndroidMic/archive/refs/tags/$NEWPV.tar.gz" \
		-o "$TAG_TARBALL" || die "failed to fetch the tag archive (does tag $NEWPV exist?)"
fi

info "extracting"
tar -xzf "$TAG_TARBALL" -C "$WORK" "AndroidMic-$NEWPV/RustApp"
SRC=$WORK/AndroidMic-$NEWPV/RustApp
[[ -f $SRC/Cargo.toml && -f $SRC/Cargo.lock ]] || die "no RustApp/Cargo.toml+lock in the tarball — wrong version?"
cd "$SRC"

# ------------------------------------------------------------- pin discovery
info "reading pins from Cargo.lock"
eval "$(python3 - <<'EOF'
import tomllib
lock = tomllib.load(open("Cargo.lock", "rb"))

def commit(url_part):
    for p in lock["package"]:
        s = p.get("source", "")
        if s.startswith("git+") and url_part in s:
            return s.rsplit("#", 1)[1]
    return ""

rn = [p["version"] for p in lock["package"] if p["name"] == "rnnoise2-sys"]
print(f'LIBCOSMIC_COMMIT={commit("pop-os/libcosmic")}')
print(f'SPEEXDSP_FORK_COMMIT={commit("wiiznokes/speexdsp-rs-fork")}')
print(f'RNNOISE2_SYS_VERSION={rn[0] if rn else ""}')
EOF
)"
[[ -n ${LIBCOSMIC_COMMIT:-} ]] || die "no libcosmic git dependency in the new lock — upstream restructured; this ebuild needs manual surgery"
[[ -n ${SPEEXDSP_FORK_COMMIT:-} ]] || die "no speexdsp-rs-fork git dependency in the new lock"
info "libcosmic @ $LIBCOSMIC_COMMIT"
info "speexdsp-rs-fork @ $SPEEXDSP_FORK_COMMIT"

# Submodule pins via the GitHub contents API: prints "<type> <sha>".
# type=submodule -> usable pin; type=dir -> vendored, no submodule anymore.
api_type_sha() {
	curl -sf "https://api.github.com/repos/$1/contents/$2?ref=$3" | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)
if isinstance(d, dict):
    print(d.get("type", ""), d.get("sha", ""))
'
}

read -r ICED_TYPE ICED_COMMIT <<<"$(api_type_sha pop-os/libcosmic iced "$LIBCOSMIC_COMMIT")"
if [[ $ICED_TYPE == submodule ]]; then
	info "iced submodule pin: $ICED_COMMIT"
else
	ICED_COMMIT=""
	info "WARNING: iced is not a submodule of libcosmic@$LIBCOSMIC_COMMIT (type=${ICED_TYPE:-none})"
	info "         — skipping iced lock prep/stripping; review the ebuild's src_prepare manually"
fi

read -r SPEEXDSP_TYPE SPEEXDSP_COMMIT <<<"$(api_type_sha wiiznokes/speexdsp-rs-fork speexdsp-sys/speexdsp "$SPEEXDSP_FORK_COMMIT")"
if [[ $SPEEXDSP_TYPE == submodule ]]; then
	info "speexdsp submodule pin: $SPEEXDSP_COMMIT"
else
	SPEEXDSP_COMMIT=""
	info "WARNING: speexdsp-sys/speexdsp is not a submodule of the fork (type=${SPEEXDSP_TYPE:-none})"
	info "         — skipping its pin update; review the ebuild manually"
fi

# ------------------------------------------------------- lock prep (gen only)
info "preparing Cargo.lock for pycargoebuild (scratch copy only)"
ICED_COMMIT="$ICED_COMMIT" EXTRA_ICED="${EXTRA_ICED:-}" python3 - <<'EOF'
import os
iced_commit = os.environ["ICED_COMMIT"]
extra = set(os.environ.get("EXTRA_ICED", "").split())
lines = open("Cargo.lock").read().split("\n")
out, cur, inpkg, n = [], None, False, 0
for ln in lines:
    if ln == "[[package]]":
        inpkg, cur = True, {}
    elif inpkg and ln.startswith("name = "):
        cur["name"] = ln.split('"')[1]
    elif ln.startswith('source = "git+https://github.com/pop-os//cosmic-text.git'):
        # 2.2.12-era double-slash [patch] typo; no-op on newer releases
        frag = ln.rsplit("#", 1)[1].rstrip('"')
        out.append(f'source = "git+https://github.com/pop-os/cosmic-text.git#{frag}"')
        n += 1
        continue
    elif (inpkg and iced_commit and "pop-os/libcosmic" in ln
            and (cur.get("name", "").startswith("iced") or cur.get("name") in extra)):
        # iced lives in libcosmic's submodule, not in its archive:
        # point pycargoebuild at the submodule's real repo
        out.append(f'source = "git+https://github.com/pop-os/iced#{iced_commit}"')
        n += 1
        continue
    out.append(ln)
open("Cargo.lock", "w").write("\n".join(out))
print(f"    rewrote {n} lock sources")
EOF

# ------------------------------------------------- pycargoebuild in-place run
info "pycargoebuild -C -i (fetches any new crates into distfiles)"
# -M: our own pkgdev manifest run happens after the submodule distfiles exist
pycargoebuild -C -i "$EBUILD" -M -f

if [[ -n $ICED_COMMIT ]]; then
	info "stripping iced-family GIT_CRATES entries"
	# matches only the pop-os/iced entries; keeps [iced_glyphon] (pop-os/glyphon)
	sed -i "/^\t\[iced[^]]*]='https:\/\/github\.com\/pop-os\/iced;/d" "$EBUILD"
fi

# ------------------------------------------------------- ebuild variable sync
setvar() {
	sed -i "s|^$1=\"[^\"]*\"|$1=\"$2\"|" "$EBUILD"
}
setvar LIBCOSMIC_COMMIT "$LIBCOSMIC_COMMIT"
setvar SPEEXDSP_FORK_COMMIT "$SPEEXDSP_FORK_COMMIT"
[[ -n $ICED_COMMIT ]] && setvar ICED_COMMIT "$ICED_COMMIT"
[[ -n $SPEEXDSP_COMMIT ]] && setvar SPEEXDSP_COMMIT "$SPEEXDSP_COMMIT"

if [[ -n ${RNNOISE2_SYS_VERSION:-} ]]; then
	CRATE=$DISTDIR/rnnoise2-sys-$RNNOISE2_SYS_VERSION.crate
	[[ -f $CRATE ]] || curl -sfL "https://static.crates.io/crates/rnnoise2-sys/$RNNOISE2_SYS_VERSION/download" -o "$CRATE"
	MV=$(tar -xzOf "$CRATE" --wildcards "*/build.rs" \
		| sed -n 's/.*LAST_MODEL_VERSION: &str = "\([0-9a-f]*\)".*/\1/p' | head -1)
	if [[ -n $MV ]]; then
		setvar RNNOISE_MODEL_VERSION "$MV"
		info "rnnoise model version: $MV"
	else
		info "WARNING: LAST_MODEL_VERSION not found in rnnoise2-sys build.rs — keeping old value"
	fi
else
	info "rnnoise2-sys not in the lock — leaving RNNOISE_MODEL_VERSION as is"
fi
RNNOISE_MODEL_VERSION=$(sed -n 's/^RNNOISE_MODEL_VERSION="\(.*\)"/\1/p' "$EBUILD")

# ------------------------------------------------- submodule/model distfiles
fetch_if_missing() {
	[[ -f $2 ]] || { info "fetching $(basename "$2")"; curl -sfL "$1" -o "$2" || die "failed: $1"; }
}
[[ -n $ICED_COMMIT ]] && fetch_if_missing \
	"https://github.com/pop-os/iced/archive/$ICED_COMMIT.tar.gz" \
	"$DISTDIR/iced-$ICED_COMMIT.gh.tar.gz"
[[ -n $SPEEXDSP_COMMIT ]] && fetch_if_missing \
	"https://github.com/$SPEEXDSP_REPO/archive/$SPEEXDSP_COMMIT.tar.gz" \
	"$DISTDIR/speexdsp-$SPEEXDSP_COMMIT.gh.tar.gz"
fetch_if_missing \
	"https://media.xiph.org/rnnoise/models/rnnoise_data-$RNNOISE_MODEL_VERSION.tar.gz" \
	"$DISTDIR/rnnoise_data-$RNNOISE_MODEL_VERSION.tar.gz"

# ------------------------------------------------------------------ sanity
if ! grep -q '^\[patch\."https://github.com/pop-os/cosmic-text\.git"\]' Cargo.toml; then
	info "note: no active cosmic-text [patch] upstream anymore —"
	info "      the src_prepare sed is a no-op now; consider removing it from the ebuild"
fi

# ------------------------------------------------------ Manifest and pkgcheck
REPO_ROOT=$(git -C "$PKGDIR" rev-parse --show-toplevel 2>/dev/null || true)
if [[ -n $REPO_ROOT ]]; then
	cd "$REPO_ROOT"
	pkgdev manifest "${PKGDIR#"$REPO_ROOT"/}" || die "pkgdev manifest failed"
	info "pkgcheck scan"
	pkgcheck scan "$PKGDIR" || die "pkgcheck found issues — fix before committing"
else
	info "WARNING: $PKGDIR is not inside an ebuild repo —"
	info "         skipping pkgdev manifest + pkgcheck; run them manually in the repo"
fi

# ------------------------------------------------------------------- build?
if [[ $BUILD == 1 ]]; then
	info "build test (compile + install)"
	cd "$PKGDIR"
	ebuild "AndroidMic-$NEWPV.ebuild" compile
	ebuild "AndroidMic-$NEWPV.ebuild" install
fi

info "done. Next: review the ebuild diff, then commit per CONTRIBUTING.md"
[[ $KEEP == 1 ]] && info "scratch kept at $WORK"
exit 0