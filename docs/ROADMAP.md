# Roadmap

[Back to the README](../README.md) · [Technical reference](TECHNICAL.md) · [Work log](WORKLOG.md)

Burrow is new. Today it is COSMIC Terminal with its own names and the Lapin look. The Lapin look has a title bar, tabs, a menu, a Settings window and an About window. Burrow also has a window that asks before it pastes text with a line break. COSMIC Terminal already has split panes, profiles, colour schemes, search and a right-click menu.

## Next

- **Test again on real hardware.** Check everything that people can see. Use the list in [TESTING.md](../TESTING.md).
- **New tabs open in the folder of the current tab.**
- **Tabs that fit their title.** Each tab is between 140 and 220 pixels wide, as in the prototype. Today, each tab is 200 pixels wide.
- **Move the pin to epoch-1.12.0.** Do this in its own pull request.

## Waiting for a real display

Everything that people can see needs a check in a real session. The list is in [TESTING.md](../TESTING.md). The [gallery](GALLERY.md) shows headless images. They do not replace a real check.

## Not planned

- The settings of COSMIC Terminal or of Alacritty (`com.system76.CosmicTerm`, `~/.config/alacritty`, `~/.alacritty.toml`). Burrow keeps its own settings.
- A change to a shared desktop setting. Also, Burrow does not set itself as the default terminal. The user makes that choice.
