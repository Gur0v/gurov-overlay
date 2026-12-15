# Packaging for gurov-overlay

## Before writing an ebuild

Check `::gentoo` and `::guru` first. If a maintained ebuild already meets our needs, use it. If we need our own copy, explain why and keep the changes from the original small.

Use Gentoo's [Developer Manual](https://devmanual.gentoo.org/) for policy. Find the local Gentoo tree with `portageq get_repo_path / gentoo`. Read a current ebuild for the same package or build system and check the relevant eclass docs.

| Example in `::gentoo` | What to look at |
| --- | --- |
| `app-misc/hello` | One Autotools configure override for `nls`; defaults everywhere else. |
| `app-misc/jq` | Explicit features, a patch to use a system library, and useful test failure output. |
| `sys-apps/bubblewrap` | A release tarball, split dependencies, and Meson options tied to USE flags. |
| `dev-python/packaging` | PEP 517 via `distutils-r1`, PyPI sources, and tests scoped to supported interpreters. |
| `www-client/firefox` | How `REQUIRED_USE`, `pkg_pretend`, and `mozconfig` handle toolchains, display backends, and PGO. |
| `net-im/telegram-desktop` | A full release tarball, pinned Cargo inputs, and CMake rules that require enabled dependencies and exclude disabled ones. |
| `gui-terms/alacritty` | Pinned crates and `--no-default-features` let USE flags select Cargo's X11 and Wayland features. `REQUIRED_USE` requires at least one backend. |
| `sys-kernel/gentoo-kernel` | Architecture-specific base configs and ordered fragments for options like `debug` and `secureboot`, merged through `kernel-build_merge_configs`. |

## Write the ebuild

- Inspect the release tarball, build files, and license. Use a fixed release URL and rename the distfile if its name could collide. Set `S` only if upstream unpacks somewhere other than the default. Declare downloads in `SRC_URI` and use the relevant eclass for offline inputs. Builds and tests must not fetch files.
- Follow nearby Gentoo naming, formatting, and phase order. Choose an EAPI supported by every inherited eclass (check `@SUPPORTED_EAPIS`). Prefer existing eclasses, helpers, and default phases. Override only what the package needs and preserve the behavior that still applies, including user patches. Respect Portage's toolchain, flags, parallelism, and staging paths.
- Use `BDEPEND` for build-host tools, `DEPEND` for target build dependencies, `RDEPEND` for runtime dependencies, and `IDEPEND` for install-time target tools. Check atoms against the configured masters (`gentoo`, then `guru`). Add version, slot, and USE constraints only where needed.
- Verify `LICENSE`, `SLOT`, and any ABI subslot against upstream. Set `KEYWORDS="~amd64"` on release ebuilds. This overlay uses Gentoo's unstable amd64 keyword; don't copy stable or other architecture keywords from Gentoo. Leave live ebuilds unkeyworded.
- Prefer system libraries where upstream supports them. Keep patches in `files/`, explain why they're needed, and link upstream when possible. Prefer targeted patches over broad rewrites of build files. Comments should explain a constraint or when a workaround can go, not restate the code. Remove stale comments.
- Keep `metadata.xml` current, including package-specific USE flags and known upstream IDs. Generate the thin `Manifest` with `pkgdev manifest` from the package directory. Review the distfile changes; don't edit hashes by hand.

Start each overlay-authored ebuild with this header, followed by a blank line:

```bash
# Copyright 2026 Gentoo Authors
# Distributed under the terms of the BSD 3-Clause License
```

This header applies to the ebuild, not the packaged software. When adapting an existing ebuild, preserve its copyright and license notices.

## Check features and nested builds

- Trace each changed USE flag through its dependency atoms, configure switches, and installed behavior. Disable features explicitly so installed libraries can't turn them on by accident. Use `REQUIRED_USE` for unsupported combinations. Test interacting flags together, as with Telegram's `webkit` and `wayland`.
- Pin nested build inputs, account for bundled licenses, and document which bundled libraries must stay and why. If the build is configured to use a system library, fail when it's missing instead of falling back to a bundled copy. Document ABI assumptions the atoms can't show, such as private Qt APIs or matching build flags.
- Tie toolchain workarounds to a specific failure or upstream issue. Add resource checks only for documented requirements. Use Firefox and Telegram to see how those problems are handled, not as a source of thresholds or workarounds to copy.

## Verify the change

1. Run `pkgcheck scan --repo "$PWD" category/package` from the overlay root. Fix new findings or explain why they don't apply.
2. Build and stage under Portage with sandboxing on. Fix sandbox violations at the source. Try the default USE configuration and both sides of changed features where practical. Run upstream tests; if some can't run under Portage, restrict only what's affected and explain why. Inspect the staged files and, if possible, smoke-test in a disposable environment. Don't merge into the host just to validate the ebuild.
3. For a version bump, read the release notes and recheck patches, dependencies, licenses, and tests. Revbump a published ebuild when users need a rebuild or dependency update. Remove stale patches and profile entries only after checking that no remaining version needs them.
4. Review the diff. Update everything the change affects, but leave unrelated cleanup and speculative options out. Report what actually ran and what was blocked; a clean QA scan doesn't prove the package builds.

## Commit in Gentoo style

Use `pkgdev` when possible. Review the staged diff, then use `pkgdev commit --scan` when committing. If `pkgdev` is unavailable or blocked, run the equivalent QA checks separately and keep the same commit format.

Make one logical change per commit. Use `category/package: action` for packages (`net-im/telegram-desktop: add 7.4.7`) and prefix repo changes with the affected path or area (`profiles: drop stale package mask`). Keep the subject short and imperative. Add a body when the reason or context isn't clear from the diff.
