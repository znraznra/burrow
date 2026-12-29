# How it fits together

[Back to the README](../README.md) · [Technical reference](TECHNICAL.md)

Burrow is not a new program. It is [COSMIC Terminal](https://github.com/pop-os/cosmic-term) at one pinned release, plus a small set of patches. The result is a package with its own names.

- **The pin.** `packaging/arch/PKGBUILD` downloads COSMIC Terminal at one full commit (`699ac42`, tag epoch-1.11.0). The pin does not move until someone changes it on purpose.
- **The patches.** The files in `packaging/lapin-ux-terminal/` apply in this order:
  1. **Own names.** The program, the app ID, the window title, the settings, the desktop entry, the metainfo file and the icon.
  2. **Lapin look.** The title bar with the app icon and the window buttons, the tabs, the menu, the Settings window and the About window. `src/lapin.rs` draws them with the colours of Lapin UX.
  3. **Safer paste.** A window that asks before Burrow pastes text with a line break.
  4. **No blank first tab.** A new window opens with a working tab.
- **The gate.** `lapin::enabled()` is true in a Lapin UX session. It is also true when `LAPIN_UX_TERMINAL=1`. Patches 2 and 3 act only behind the gate. The settings that they add count only behind the gate. Outside a Lapin session, the scrollback stays at the 100,000 lines of stock COSMIC Terminal. This is true if a Lapin session saved a different value. Outside the gate, Burrow behaves like stock COSMIC Terminal, with its own names.
- **Nothing shared changes.** Burrow reads and writes only its own settings in `~/.config/cosmic/dev.lapinux.Terminal`. It reads the light or dark theme of the desktop. It never changes the theme. It has no link to the Lapin UX crates. It builds and runs without Lapin UX.

The [technical reference](TECHNICAL.md) has the details.
