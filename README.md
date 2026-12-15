# gurov-overlay

A Gentoo overlay for the packages I use every day. I keep ebuilds here when a package isn't in Gentoo or GURU, the version there doesn't meet my needs, or I have another reason to maintain my own.

<img src="https://wiki.gentoo.org/images/4/4c/Znurt.svg" width="150" />

## Packages

| Package | Description | Notes |
| --- | --- | --- |
| `app-misc/claude-desktop-bin` | Anthropic's Claude desktop application | Prebuilt binary, proprietary license |
| `app-misc/ente-auth-bin` | Two-factor authenticator with end-to-end encrypted backups | Prebuilt upstream binary |
| `sys-apps/bubblejail` | Bubblewrap-based sandboxing for desktop applications | |
| `dev-python/lxns` | Python library to interact with Linux kernel namespaces | Dependency of bubblejail |
| `games-action/prismlauncher` | Custom, open source Minecraft launcher | Newer than `::gentoo` |
| `media-sound/easyeffects` | Audio effects and processing tools for PipeWire applications | |
| `net-im/discord` | All-in-one voice and text chat | Newer than `::gentoo`, proprietary license |
| `net-im/ayugram-desktop` | Desktop Telegram client with good customization and Ghost mode | Built from source |
| `net-im/viber` | Free and secure calls and messages | Prebuilt binary, proprietary license |

All ebuilds use the `~amd64` keyword. This overlay depends on `::gentoo` and `::guru`.

## Installation

Add the overlay with `eselect repository`:

```bash
sudo eselect repository enable gurov-overlay
```

Sync it:

```bash
sudo emaint sync -r gurov-overlay
```

If `eselect repository` isn't installed:

```bash
sudo emerge app-eselect/eselect-repository
```

Then install a package as usual:

```bash
sudo emerge --ask net-im/ayugram-desktop
```

Packages are `~amd64`, so you may need to accept the keyword in `/etc/portage/package.accept_keywords`:

```
net-im/ayugram-desktop ~amd64
```

Some packages have non-free licenses (for example `app-misc/claude-desktop-bin`, `net-im/discord` and `net-im/viber`). Accept them in `package.license` or `ACCEPT_LICENSE`.

## Update checks

Upstream versions are checked with [nvc](https://github.com/Gur0v/nvc). Each package has a `.nvc.ini` describing its upstream. `check-updates` compares the newest ebuild with what nvc reports:

```bash
./check-updates
```

It needs `nvc` in `PATH`, or set `NVC=/path/to/nvc`. It exits nonzero if any check fails. When adding a package, add a `.nvc.ini` next to its ebuilds, using the package name as the section name.

## Maintenance

I may drop packages at any time. If GURU starts actively maintaining one, I'll usually drop my copy to avoid doing the work twice. I may also drop packages I no longer use. If you rely on something I've removed, open an issue and I'll consider bringing it back.

Bugs with an ebuild (build failures, wrong dependencies, stale versions) are welcome as issues. Bugs in the packaged software belong upstream.

## License

Ebuilds are distributed under the BSD 3-Clause License. See [LICENSE](LICENSE). Packaged software keeps its own license.
