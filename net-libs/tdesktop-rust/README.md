# net-libs/tdesktop-rust

The Rust half of Telegram Desktop, built the way upstream's
`Telegram/build/prepare/prepare.py` builds it: six libraries — tlottie,
wallet-engine, tinyasr, tinylid, tmath, tmarkdown — compiled into a single
`libtdesktop_rust.a`, because a Rust staticlib carries its own copy of `std`
and two of them clash at link time.

`net-im/mdesktop` consumes the archive and headers through its packaged-build
CMake path, which finds `libtdesktop_rust.a` and every header in standard
locations. The wallet engine C++ bindings are generated here and installed
next to the other headers, as upstream's prepare stage does.

## Provenance

- `PV` is the mdesktop release the bundle was taken from.
- The six `*_COMMIT` revisions are the pins in that release's
  `Telegram/build/prepare/prepare.py`; `PATCHES_COMMIT` is the
  desktop-app/patches commit whose `wallet-engine.patch` matches the
  tarball's copy of that patch.
- `files/Cargo.toml` is the umbrella crate manifest the prepare stage builds
  with. It ships inside the mdesktop source tarball but is absent from the
  Mercurygram git repository, so it is carried here as delivered. The build
  resolves offline from the vendored crates, without a lock; the tarball's
  `Cargo.lock` serves only as pycargoebuild input when bumping.
- tinylid's LICENSE (GPL-3.0) was added upstream after the pinned commit;
  the pin follows mdesktop regardless.

## Bumping

A bump follows a mdesktop release whose Rust pins changed.

1. Unpack the new mdesktop source tarball (already in distfiles if
   net-im/mdesktop was built); let `$TREE` be the unpacked
   `tdesktop-<PV>-full/` directory. Read the new pins from
   `$TREE/Telegram/build/prepare/prepare.py`: `tlottieRevision`,
   `walletEngineRevision`, `tinyasrRevision`, `tinylidRevision`,
   `tmathRevision`, `tmarkdownRevision`.

2. Find the desktop-app/patches commit whose `wallet-engine.patch` equals
   `$TREE/Telegram/ThirdParty/patches/wallet-engine.patch`:

   ```bash
   sha=$(curl -sf "https://api.github.com/repos/desktop-app/patches/commits?path=wallet-engine.patch&per_page=1" \
     | python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["sha"])')
   curl -sfL "https://raw.githubusercontent.com/desktop-app/patches/$sha/wallet-engine.patch" \
     | cmp -s - "$TREE/Telegram/ThirdParty/patches/wallet-engine.patch" \
     && echo "match: $sha"
   ```

   If it does not match, walk the file's commit history on GitHub until
   `cmp` succeeds.

3. Copy `$TREE/Telegram/ThirdParty/patches/tdesktop_rust/Cargo.toml` over
   `files/Cargo.toml`, copy the ebuild to the new PV, and update the seven
   `*_COMMIT` variables.

4. Assemble a scratch workspace that mirrors `src_prepare`, then let
   pycargoebuild refresh CRATES and the dependent-crate licenses:

   ```bash
   W=$(mktemp -d) && cd "$W"
   fetch() { curl -sfL "https://github.com/$1/archive/$2.tar.gz" | tar -xz && mv "${1##*/}-$2" "${1##*/}"; }
   fetch dkaraush/tlottie <TLLOTTIE_COMMIT>
   fetch dkaraush/tinyasr <TINYASR_COMMIT>
   fetch dkaraush/tinylid <TINYLID_COMMIT>
   fetch desktop-app/tmath <TMATH_COMMIT>
   fetch desktop-app/tmarkdown <TMARKDOWN_COMMIT>
   fetch i582/wallet-engine <WALLET_ENGINE_COMMIT>
   curl -sfL "https://raw.githubusercontent.com/desktop-app/patches/<PATCHES_COMMIT>/wallet-engine.patch" \
     | (cd wallet-engine && patch -p1)
   mkdir -p tdesktop_rust/src
   cp ~/yarb/net-libs/tdesktop-rust/files/Cargo.toml tdesktop_rust/
   cp "$TREE/Telegram/ThirdParty/patches/tdesktop_rust/Cargo.lock" tdesktop_rust/
   printf 'pub use ::tlottie;\npub use ::wallet_engine;\npub use ::tinyasr;\npub use ::tinylid;\npub use ::tmath_c;\npub use ::tmarkdown_c;\n' > tdesktop_rust/src/lib.rs
   pycargoebuild -C -f -M -i ~/yarb/net-libs/tdesktop-rust/tdesktop-rust-<PV>.ebuild \
     tdesktop_rust wallet-engine/bindgen/cpp/bindgen
   ```

   pycargoebuild reads both workspace locks (the umbrella's, from the
   tarball, and the bindgen crate's own) and writes their union into the
   ebuild. Review the diff: the base `LICENSE=` line lists the licenses of
   the six sources themselves and is maintained by hand.

5. Refresh the Manifest and scan:

   ```bash
   cd ~/yarb
   pkgdev manifest net-libs/tdesktop-rust
   pkgcheck scan net-libs/tdesktop-rust
   ```

6. Build-test with `ebuild tdesktop-rust-<PV>.ebuild compile install`,
   then bump net-im/mdesktop against it.