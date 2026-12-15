# gurov-overlay

To save myself (and upstream reviewers) some back-and-forth, I decided to spin up my own overlay for the packages I use every day.

<img src="https://wiki.gentoo.org/images/4/4c/Znurt.svg" width="150" />

## How to add this overlay

Use `eselect repository` to add the overlay.

**1. Enable the overlay:**

```bash
sudo eselect repository enable gurov-overlay
```

**2. Sync the repository:**

```bash
sudo emaint sync -r gurov-overlay
```

If you don't have `eselect repository` installed:

```bash
sudo emerge app-eselect/eselect-repository
```

## About

I keep ebuilds here when a package isn’t in Gentoo or GURU, the version there doesn’t meet my needs, or I have another reason to maintain my own.

I may drop packages at any time. If GURU starts actively maintaining one, I’ll usually drop my copy to avoid doing the work twice. I may also drop packages I no longer use. If you rely on something I’ve removed, open an issue and I’ll consider bringing it back.
