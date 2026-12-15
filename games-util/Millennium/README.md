# The bun node_modules tarball

The ebuild does not install the TypeScript dependencies itself. They come
prebuilt as `millennium-<PV>-bun-node_modules.tar.zst`, published as a
release asset on the [reqhald/Millennium](https://github.com/reqhald/Millennium)
fork, one release per upstream tag:

    https://github.com/reqhald/Millennium/releases/download/v<PV>/millennium-<PV>-bun-node_modules.tar.zst

Beta ebuild versions map to the upstream tag the other way around: PV
`3.7.0_beta1` lives under tag `v3.7.0-beta.1` (the ebuild's `MY_PV`
expansion is the inverse of the workflow's tag-to-PV mapping).

## How the tarball is built

The `bun-dist` branch of the fork carries `.github/workflows/bun-dist.yml`
("Bun node_modules dist"). It:

1. resolves the target: the `version` input when dispatched, otherwise
   upstream's latest stable release (if it does not have one here yet);
2. downloads the upstream source archive for that tag — the very file the
   ebuild fetches;
3. runs `bun install --frozen-lockfile` in `src/typescript` with a clean
   HOME, bun 1.4.4 (matching `dev-lang/bun-bin` on the packaging box);
4. forces bun's lazy per-package linking by running the ttc, sdk and
   frontend builds once, then verifies each has a `node_modules/.bin`;
5. packs the four `node_modules` trees (root store plus ttc/, sdk/,
   frontend/) with `zstd -19`;
6. sanity-checks the result: fresh source copy, tarball extracted into it,
   clean HOME, all three builds again, and the two bundles
   `generate_virtfs.cmake` embeds (`.frontend.bin`,
   `sdk/build/millennium.js`) present;
7. attaches the tarball to a GitHub Release named after the tag (marked
   prerelease for betas), replacing the asset if the release already
   exists.

## Rebuilding for a version

    gh workflow run bun-dist.yml -R reqhald/Millennium --ref bun-dist -f version=<PV>

or Actions → "Bun node_modules dist" → Run workflow. Accepts `3.7.0`,
`v3.7.0`, `3.7.0-beta.1` or `v3.7.0-beta.1`; an empty input builds
upstream's latest stable release and latest prerelease, whichever do not
have a release here yet. Note that GitHub only fires the workflow's
daily `schedule` from the default branch, so while the file lives on
`bun-dist` the triggers are push-to-branch and manual dispatch.

## How the ebuild consumes it

Portage's `unpack` does not know `.tar.zst` (unsupported suffixes are
skipped with a notice), so the ebuild carries no `src_unpack` override:
the cargo eclass default (`cargo_src_unpack`) unpacks the source and
stages the crates, skipping the deps tarball, and `src_prepare` extracts
it into `${S}` with `tar --zstd` — hence `app-arch/zstd` in BDEPEND. The
TypeScript builds that follow then work offline, because the `.bin`
directories are already in the tarball.

## What is inside

bun's "isolated" layout: real files live under `node_modules/.bun/`,
everything else is symlinks — a plain `ls` showing almost nothing is
normal, ~25 MB compressed for 3.7.0. The per-package `.bin` directories
are the point: bun links them lazily on the first build, not during
install, which is why the workflow builds before packing. A tarball taken
right after `bun install` breaks with "rollup: command not found" in the
ebuild's `src_prepare`.

## After a rebuild

Regenerate the Manifest for the affected ebuild (the user must be in the
`portage` group; `/var/cache/distfiles` is group-writable):

    cd <overlay>/games-util/millennium
    ebuild millennium-<PV>.ebuild manifest