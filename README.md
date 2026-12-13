# YARB

**Y**et **A**nother **R**eqhald's **B**akery — my personal [Gentoo](https://gentoo.org) overlay.

Mostly fresh ebuilds for things that are not (yet) in ::gentoo or ::guru, plus a couple of
copies of upstream ebuilds that I carry with local modifications.

> **Disclaimer**
>
> Ebuilds in this overlay may be **changed or deleted at any time**, without notice.
> All content is provided **as-is**, with no warranty of any kind.
> If something here breaks your system, that is your problem, not mine.
> Pin or fork if you need guarantees.

## Installation

The overlay depends on both `gentoo` and `guru` as masters, so make sure you have
[::guru](https://github.com/gentoo-mirror/guru) configured as well.

With [eselect-repo](https://github.com/Status-Quo/eselect-repo):

```bash
eselect repository add yarb git https://github.com/reqhald/yarb.git
emaint sync -r yarb
```

Or manually, in `/etc/portage/repos.conf/yarb.conf`:

```ini
[yarb]
location = /var/db/repos/yarb
sync-type = git
sync-uri = https://github.com/reqhald/yarb.git
auto-sync = yes
```

then `emaint sync -r yarb`.

## Contributing

Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md) before sending changes.

## Contact

- GitHub: [@reqhald](https://github.com/reqhald)
- Email: reqhald@disroot.org