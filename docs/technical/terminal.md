# Terminal (`lapin-ux-terminal`)

Burrow is based on [COSMIC Terminal](https://github.com/pop-os/cosmic-term) (tag epoch-1.11.0, pinned commit `699ac42`). People see the name **Burrow**.

Burrow is a set of patches in `packaging/lapin-ux-terminal/`. `packaging/arch/PKGBUILD` builds it with `cd packaging/arch && makepkg -sfi`. Keep the `-f` flag. After a `git pull`, the version number stays the same. Without `-f`, `makepkg` installs the old build again.

History:

- Until 7 December 2026, Burrow was a patch set on Alacritty v0.17.0.
- Until 13 December 2026, the name was Lapin Terminal.

## Names

Burrow uses its own names everywhere. This way, it does not collide with the `cosmic-terminal` package or the `alacritty` package of a user.

| | Burrow | COSMIC Terminal |
|---|---|---|
| Binary | `lapin-ux-terminal` | `cosmic-term` |
| App ID and window class | `dev.lapinux.Terminal` | `com.system76.CosmicTerm` |
| Window title | Burrow | COSMIC Terminal |
| Settings | `~/.config/cosmic/dev.lapinux.Terminal/v1/` | `~/.config/cosmic/com.system76.CosmicTerm/v1/` |
| Icon | `dev.lapinux.Terminal` (a white rabbit that leaps over a cursor, on a blue tile) | `com.system76.CosmicTerm` |
| `TERM` | `xterm-256color` | `xterm-256color` |

Burrow never reads these locations:

- the COSMIC Terminal settings
- `~/.config/alacritty`
- `~/.alacritty.toml`
- `/etc/alacritty`

This way, Burrow does not use or change the own setup of a user. Burrow reads the light or dark theme of the desktop. It never writes the theme.

## Session gate

`src/lapin.rs` has the gate. `lapin::enabled()` is true in two cases:

- `XDG_CURRENT_DESKTOP` contains `LapinUX`.
- `LAPIN_UX_TERMINAL=1` forces it.

Inside the gate, Burrow draws the Lapin look:

- A title bar with the app icon and "Burrow" on the left. It has the minimise, maximise and close buttons. The title bar and the About window draw the rabbit from `res/icons/burrow-glyph.svg` on the accent colour. The packaged icon is `res/icons/hicolor/scalable/apps/dev.lapinux.Terminal.svg`. It is the same drawing as `docs/assets/burrow-icon.svg`. Change both files together.
- Tabs with a close button, and a plus button for a new tab.
- A menu with New tab, New window, Settings and About.
- A Settings window (appearance, font, profile, behaviour) and an About Burrow window.
- Colours from the scheme of Lapin UX, light or dark as the desktop is set.

Outside the gate, Burrow behaves like stock COSMIC Terminal, with its own names.

[The gallery](../GALLERY.md) shows the window inside the gate.

## Safer paste

A shell runs text with a line break as soon as the text arrives. For this reason, inside a Lapin session, Burrow asks before it pastes such text. The text contains `\n` or `\r`.

The paste window shows how many lines Burrow is about to paste. It shows the first eight lines. It cuts each line at 120 characters.

- **Paste** or **Enter** pastes the text into the tab and the pane where the paste started. Burrow notes the tab and the pane before it reads the clipboard. If you change tabs while the read is in progress, the text does not go to the other tab.
- **Cancel**, **Esc** or a click outside the window drops the text.

The paste window covers all ways to paste: the shortcut, the primary selection, the middle-click and drag and drop. Burrow pastes text on one line at once.

## Default terminal

Installing Burrow does not set a default application. To make Burrow the default, choose it in Settings > Apps > Default apps > Terminal. The list shows Burrow because its desktop entry is a `TerminalEmulator`. This is an ordinary choice of the user. Other desktops that read the same default also see it.

- The Explorer action "Open in Terminal" of Lapin UX uses that choice. If no choice exists, it opens COSMIC Terminal when COSMIC Terminal is installed.
- The own terminal entries of Lapin UX do not read the default. These are the Super+X menu and the "Open in Terminal" action of the desktop. They open COSMIC Terminal when COSMIC Terminal is installed.

## Coexistence with Lapin UX

- Lapin UX does not install Burrow. It does not list Burrow as a Lapin package. Burrow changes no shared setting. For this reason, the uninstall tool of Lapin UX has nothing of Burrow to restore.
- To uninstall Burrow, run `sudo pacman -R lapin-ux-terminal`. Your Burrow settings stay in `~/.config/cosmic/dev.lapinux.Terminal`. If you made Burrow your default terminal, choose another one in Settings afterwards.

## Rebuild and upstream

Use a clone of this repository. Rebuild the patched tree:

```sh
git clone https://github.com/pop-os/cosmic-term.git ~/src/cosmic-term
git -C ~/src/cosmic-term checkout -B lapin-ux 699ac42384b917029082d45a01a9261a4ba75c45
git -C ~/src/cosmic-term am "$PWD"/packaging/lapin-ux-terminal/*.patch
```

After you change the tree, make the patches again from that branch:

```sh
rm packaging/lapin-ux-terminal/*.patch
git -C ~/src/cosmic-term format-patch --zero-commit --no-signature \
    -o "$PWD"/packaging/lapin-ux-terminal 699ac42..lapin-ux
```

Every week, `.github/workflows/terminal-upstream.yml` applies the patches to the newest `epoch-X.Y.Z` tag of COSMIC Terminal. If the patches do not apply, the workflow opens an issue.

## Images

`tools/screenshots/capture.sh` makes the images in `docs/assets/screenshots/`. Run it after a change that people can see. [The gallery](../GALLERY.md#how-the-images-were-made) describes the method.
