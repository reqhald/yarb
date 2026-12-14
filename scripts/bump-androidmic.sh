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
#   bump-androidmic.sh <version> [--tarball PATH | --ref REF] [--build] [--keep]
#
#   <version>       new PV, e.g. 2.2.13, or 2.2.12_p20261212 for a snapshot
#   --tarball PATH  use this local tarball instead of fetching the tag archive
#   --ref REF       package a pinned commit/branch snapshot instead of a tag:
#                   fetches archive/<REF>.tar.gz, points SRC_URI at the commit
#                   and S at the archive's root directory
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
[[ -n $NEWPV ]] || die "usage: bump-androidmic.sh <version> [--tarball PATH | --ref REF] [--build] [--keep]"
shift
TARBALL=""; REF=""; BUILD=0; KEEP=0
while [[ $# -gt 0 ]]; do
	case "$1" in
		--tarball) TARBALL=${2:?--tarball needs a path}; shift 2 ;;
		--ref)     REF=${2:?--ref needs a commit/ref}; shift 2 ;;
		--build)   BUILD=1; shift ;;
		--keep)    KEEP=1; shift ;;
		*)         die "unknown argument: $1" ;;
	esac
done
[[ -z $TARBALL || -z $REF ]] || die "--tarball and --ref are mutually exclusive"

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

fetch_if_missing() {
	[[ -f $2 ]] || { info "fetching $(basename "$2")"; curl -sfL "$1" -o "$2" || die "failed: $1"; }
}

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
elif [[ -n $REF ]]; then
	# always re-fetch: the same PV could be re-snapshotted at a new commit
	info "fetching archive of $REF"
	curl -sfL "https://github.com/teamclouday/AndroidMic/archive/$REF.tar.gz" \
		-o "$TAG_TARBALL" || die "failed to fetch $REF (does the commit/ref exist?)"
elif [[ -f $TAG_TARBALL ]]; then
	info "tarball already in distfiles: $(basename "$TAG_TARBALL")"
else
	info "fetching tag archive $NEWPV"
	curl -sfL "https://github.com/teamclouday/AndroidMic/archive/refs/tags/$NEWPV.tar.gz" \
		-o "$TAG_TARBALL" || die "failed to fetch the tag archive (does tag $NEWPV exist?)"
fi

info "extracting"
tar -xzf "$TAG_TARBALL" -C "$WORK"
# the archive root is AndroidMic-<tag|ref>; don't guess it, discover it
shopt -s nullglob
_rootdirs=("$WORK"/*/)
shopt -u nullglob
[[ ${#_rootdirs[@]} -eq 1 ]] || die "expected exactly one root directory in the tarball"
ROOTDIR=$(basename "${_rootdirs[0]}")
SRC=$WORK/$ROOTDIR/RustApp
[[ -f $SRC/Cargo.toml && -f $SRC/Cargo.lock ]] || die "no RustApp/Cargo.toml+lock in the tarball — wrong ref?"
cd "$SRC"

if [[ -n $REF ]]; then
	# point SRC_URI at the commit archive and S at the archive's root
	# directory (the distfile is renamed to ${P}.tar.gz, but the unpacked
	# root keeps the archive's own AndroidMic-<ref> name)
	python3 - "$EBUILD" "$REF" "$ROOTDIR" <<'PYEOF'
import sys
path, ref, rootdir = sys.argv[1:4]
s = open(path).read()
old_src = ("\thttps://github.com/teamclouday/AndroidMic/archive/refs/tags/"
           "${PV}.tar.gz -> ${P}.tar.gz")
new_src = ("\thttps://github.com/teamclouday/AndroidMic/archive/" + ref +
           ".tar.gz -> ${P}.tar.gz")
# idempotent: re-running with the same ref must not fail on rewritten lines
if old_src in s:
    s = s.replace(old_src, new_src)
elif new_src not in s:
    sys.exit("error: SRC_URI tag/commit line not found in ebuild")
old_s = 'S="${WORKDIR}/${P}/RustApp"'
new_s = 'S="${WORKDIR}/' + rootdir + '/RustApp"'
if old_s in s:
    s = s.replace(old_s, new_s)
elif new_s not in s:
    sys.exit("error: S line not found in ebuild")
open(path, "w").write(s)
PYEOF
fi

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
# Packages that libcosmic reaches through its iced submodule are recorded
# under libcosmic's git source but are NOT in its GitHub archive (GitHub
# archives omit submodule contents), and pycargoebuild's license scan then
# fails with "Package X not found". Repoint every libcosmic-sourced package
# that is absent from the archive at the submodule's real repo — by actual
# archive membership, not by name (the submodule holds non-iced-prefixed
# crates too, e.g. build_helpers).
fetch_if_missing \
	"https://github.com/pop-os/libcosmic/archive/$LIBCOSMIC_COMMIT.tar.gz" \
	"$DISTDIR/libcosmic-$LIBCOSMIC_COMMIT.gh.tar.gz"
ICED_COMMIT="$ICED_COMMIT" EXTRA_ICED="${EXTRA_ICED:-}" \
	LIBCOSMIC_ARCHIVE="$DISTDIR/libcosmic-$LIBCOSMIC_COMMIT.gh.tar.gz" \
	python3 - <<'EOF'
import os, tarfile, tomllib
iced_commit = os.environ["ICED_COMMIT"]
extra = set(os.environ.get("EXTRA_ICED", "").split())

# package names physically present in the libcosmic archive
archive_names = set()
with tarfile.open(os.environ["LIBCOSMIC_ARCHIVE"], "r:gz") as t:
    for m in t.getmembers():
        if not (m.isfile() and m.name.endswith("Cargo.toml")):
            continue
        try:
            d = tomllib.load(t.extractfile(m))
        except Exception:
            continue
        pkg = d.get("package") or d.get("project") or {}
        if pkg.get("name"):
            archive_names.add(pkg["name"])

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
    elif (inpkg and iced_commit and ln.startswith("source = ")
            and "pop-os/libcosmic" in ln
            and (cur.get("name") not in archive_names
                 or cur.get("name") in extra)):
        # submodule-resident package: point pycargoebuild at the submodule's
        # real repo. Only actual source lines qualify — lockfile v4
        # dependency entries embed the same git URLs inside dependencies
        # arrays and must not be touched.
        out.append(f'source = "git+https://github.com/pop-os/iced#{iced_commit}"')
        n += 1
        continue
    out.append(ln)
open("Cargo.lock", "w").write("\n".join(out))
print(f"    rewrote {n} lock sources "
      f"({len(archive_names)} package names in the libcosmic archive)")
EOF

# ------------------------------------------------- pycargoebuild in-place run
info "pycargoebuild -C -i (fetches any new crates into distfiles)"
# -M: our own pkgdev manifest run happens after the submodule distfiles exist
pycargoebuild -C -i "$EBUILD" -M -f

if [[ -n $ICED_COMMIT ]]; then
	info "stripping GIT_CRATES entries that point at pop-os/iced"
	# every crate repointed into the iced submodule gets a GIT_CRATES entry;
	# none of them may stay (a config patch for a source nothing depends on
	# breaks offline resolution). Match by URL, not by name: the submodule
	# also holds non-iced-prefixed crates like build_helpers. Keeps e.g.
	# [iced_glyphon] (pop-os/glyphon).
	sed -i "/^\t\[\(.*\)\]='https:\/\/github\.com\/pop-os\/iced;/d" "$EBUILD"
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