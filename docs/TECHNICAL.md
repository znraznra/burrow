# Technical reference

[Back to the README](../README.md) · [Architecture](ARCHITECTURE.md) · [Roadmap](ROADMAP.md) · [Work log](WORKLOG.md) · [Gallery](GALLERY.md)

This page is an overview of how Burrow is built. The details are in one file for each area under [`technical/`](technical/). This way, two changes at the same time do not collide.

| Area | What it covers |
|---|---|
| [Terminal](technical/terminal.md) | Names, session gate, default terminal, how to rebuild the patched tree, the weekly upstream check |
| [Gallery](GALLERY.md) | The images of the window and the headless method that makes them |

Give each new area its own file. Add a line for it in this table.

## Privacy rule

Burrow makes no network connections of its own. It keeps its settings only in its own folder, `~/.config/cosmic/dev.lapinux.Terminal`. It never reads or writes the COSMIC Terminal settings (`com.system76.CosmicTerm`). It never reads the Alacritty configuration.

## Build notes

- `makepkg` needs `cargo`, `git`, `just`, `clang` and `pkgconf`.
- The package builds for x86_64 and aarch64.
- The package installs these items:
  - `/usr/bin/lapin-ux-terminal`
  - a desktop entry
  - a metainfo file
  - the app icon
  - the GPL-3.0 licence of COSMIC Terminal
  - `CREDITS.md`
- `TERM` is `xterm-256color`, the same as in COSMIC Terminal.

## Images

The images in `docs/assets/screenshots/` come from `tools/screenshots/capture.sh`. The script runs Burrow in a headless GNOME Shell. When the window changes, run the script again and commit the new images. [The gallery](GALLERY.md#how-the-images-were-made) describes the method and its limits.
