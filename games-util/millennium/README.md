# Regenerating the bun modules tarball

How to rebuild `files/millennium-<PV>-bun-node_modules.tar.zst` when the
TypeScript dependencies change (new ebuild version, or `bun.lock` /
`package.json` touched by a patch).

Everything happens on the unpacked upstream source in a scratch dir; the only
network access is the one `bun install` (run on your box, not in portage).

## Steps

Set the version once at the top:

```bash
PV=3.6.2
SRC=/var/cache/distfiles/millennium-${PV}.tar.gz
PKG=/path/to/yahb/gui-apps/millennium
WORK=${HOME}/tmp/millennium-${PV}-bun
```

1. Unpack the source fresh:

   ```bash
   rm -rf "${WORK}" && mkdir -p "${WORK}"
   tar -xzf "${SRC}" -C "${WORK}"
   cd "${WORK}/Millennium-${PV}"
   ```

2. Install the workspace dependencies (network, --frozen-lockfile so the
   lockfile is authoritative):

   ```bash
   export HOME="${WORK}/home" && mkdir -p "${HOME}"
   cd src/typescript
   bun install --frozen-lockfile
   ```

3. TRAP: bun links the per-package `node_modules` (ttc/, sdk/, frontend/,
   including their `.bin/`) lazily on the first build, NOT during install.
   A tarball made right after step 2 is broken ("rollup: command not found"
   in the ebuild's src_prepare). Force the linking by running the three
   builds once:

   ```bash
   for ts in ttc sdk frontend; do
       ( cd "${ts}" && bun run build ) || exit 1
   done
   ```

4. Verify the trap is closed before tarring — every package must have a
   `.bin`:

   ```bash
   for ts in ttc sdk frontend; do
       test -d "${ts}/node_modules/.bin" || { echo "MISSING ${ts}/node_modules/.bin"; exit 1; }
   done
   ```

5. Tar all four dirs (root store + three per-package), then clean up:

   ```bash
   cd "${WORK}/Millennium-${PV}"
   tar -cf - \
       src/typescript/node_modules \
       src/typescript/ttc/node_modules \
       src/typescript/sdk/node_modules \
       src/typescript/frontend/node_modules \
       | zstd -q -19 -T0 -o "millennium-${PV}-bun-node_modules.tar.zst"
   ```

6. Sanity-check the tarball the same way the ebuild consumes it (extract
   into a pristine source copy, clean HOME, build offline):

   ```bash
   TEST="${WORK}/test" && mkdir "${TEST}"
   tar -xzf "${SRC}" -C "${TEST}"
   tar --zstd -xf "millennium-${PV}-bun-node_modules.tar.zst" -C "${TEST}/Millennium-${PV}"
   export HOME="${TEST}/home" && mkdir -p "${HOME}"
   cd "${TEST}/Millennium-${PV}/src/typescript"
   for ts in ttc sdk frontend; do
       ( cd "${ts}" && bun run build ) || { echo "FAIL: ${ts}"; exit 1; }
   done
   test -f sdk/build/millennium.js -a -f .frontend.bin || { echo "missing TS outputs"; exit 1; }
   ```

7. Install: copy the tarball into the overlay, regenerate the Manifest, and
   remove the workdir:

   ```bash
   cp "millennium-${PV}-bun-node_modules.tar.zst" "${PKG}/files/"
   cd "${PKG}" && doas ebuild millennium-${PV}-r1.ebuild manifest
   rm -rf "${WORK}"
   ```

## Notes

- Expected size: ~25 MB compressed (231 MB unpacked). The layout is bun's
  "isolated" one: real files live under `node_modules/.bun/`, everything else
  is symlinks — a plain `ls` showing almost nothing is normal. The `.bin`
  dirs are what actually matters.
- If `bun.lock` / `package.json` did NOT change between versions, the old
  tarball can be reused as-is: just keep the SRC_URI/files name in sync with
  the new PV (rename the file and update the `tar --zstd -xf` line in
  src_unpack, or keep the old PV in the filename and point src_unpack at it).
- The tarball name must match what src_unpack unpacks:
  `millennium-${PV}-bun-node_modules.tar.zst`.
