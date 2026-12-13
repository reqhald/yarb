# Contributing

Contributions are welcome — bug reports, new ebuilds, fixes and updates via
issues or pull requests on [GitHub](https://github.com/reqhald/yarb).

## Ebuild style

Just follow standard [Gentoo ebuild conventions](https://devmanual.gentoo.org/),
the same way the rest of the tree does. Keep `pkgcheck scan` clean.

That's it. No special rules beyond that.

## Commit messages

```
scope: imperative summary, ≤72 chars, no trailing period

- optional body: what & why, bulleted, wrapped ~72 chars
```

- **scope** is `category/pkg` for single-package work, matching the
  gentoo/guru convention — e.g. `dev-util/coddy: bump to 1.4.86`,
  `gui-wm/niri: drop obsolete optfeature`
- for cross-cutting work the scope is a short area word:
  `qa`, `metadata`, `manifests`, `profiles`, `docs`, `repo`
  — e.g. `metadata: regenerate md5-cache`, `docs: add README.md`
- **do not bundle commits** — every logical change gets its own commit,
  even when they land together: e.g. `profiles: remove hardened-plasma`
  and `docs: add README.md` are two separate commits, not one
- the body is only needed when the change isn't self-evident;
  when present, explain *why*, not just *what*

Examples from this repo's history:

```
qa: address all pkgcheck scan findings
metadata: regenerate md5-cache
dev-util/coddy: fetch vendor tarball from reqhald/coddy-agent mirror
```