# Plan: Burrow on iced

[Back to the README](../README.md) · [Roadmap](ROADMAP.md) · [Architecture](ARCHITECTURE.md)

Status: the decisions are from 24 December 2026 (see the end of this page). Nothing in this plan is built yet.

## Goal

Burrow becomes a terminal that anyone can install on any Linux distribution.

- Burrow moves away from libcosmic. It uses plain [iced](https://github.com/iced-rs/iced) 0.14 from crates.io.
- Burrow stops being a patch set on COSMIC Terminal.
- Burrow keeps everything that it does today.

Burrow must rebuild the parts that libcosmic gives it today:

- dragging tabs between windows
- dragging files and text in from other apps
- everything else that libcosmic does for Burrow (the list is below)
- the password manager
- a steady way to take fixes from COSMIC Terminal, from the terminal library of Alacritty and from iced

Lapin UX keeps its use of Burrow. Inside a Lapin session, Burrow uses the colours of Lapin UX.

## Names

| | Patch set, after phase 0 | After the port |
|---|---|---|
| Project and window title | Burrow | Burrow |
| Package and command | `lapin-ux-terminal` (no change) | `burrow-terminal` |
| App ID | `dev.lapinux.Terminal` (no change) | `io.github.znraznra.Burrow` |
| Settings | `~/.config/cosmic/dev.lapinux.Terminal/v1/` | `~/.config/burrow-terminal/config.toml` |
| Lapin colours outside a Lapin session | `LAPIN_UX_TERMINAL=1` (no change) | `BURROW_LAPIN=1` |
| Repository | `znraznra/burrow` | `znraznra/burrow` |

The package, the command, the app ID and the settings change one time, with the port. In this way, the settings of a user move only one time.

## What iced 0.14 gives us

We checked these sources: iced 0.14.0, iced_runtime 0.14.0, iced_winit 0.14.1 and winit 0.30.13.

iced gives us these items:

- Several windows (`iced::daemon`) and split panes (`pane_grid`).
- The clipboard and the primary selection (`clipboard::read_primary` and `write_primary`).
- Input methods (IME) for other scripts. The terminal widget already uses the `input_method` API of iced. This API is not part of libcosmic.
- Move, resize, minimise and maximise from our own title bar (`window::drag`, `drag_resize`, `minimize` and `toggle_maximize`).
- The light or dark setting of the desktop (`system::theme` and `theme_changes`). It needs the `linux-theme-detection` feature.
- Wayland and X11. A GPU renderer and a software renderer (tiny-skia) for machines with no GPU.
- Access to the native window handle and the display handle (`window::run`). The drag and drop work below needs them.

iced does not give us these items. This plan builds them:

- **Drag and drop on Wayland.** winit 0.30 has no drag and drop on Wayland. Dropped files arrive only on X11. iced has no drag source on any platform.
- **Accessibility.** iced 0.14 has no support for screen readers. Burrow has none today. The `a11y` feature of libcosmic is off in COSMIC Terminal, because it made the file chooser crash.
- **Menus that go past the edge of the window.** Plain iced draws menus inside the window. Near the edge of a small window, iced moves a menu or cuts it.
- **Widgets that libcosmic gave us.** These are menus, tabs and dialogs. They also include the settings layout, the icons from the icon theme, the file chooser and the About page.

## What libcosmic does for Burrow today, and what replaces it

| libcosmic part | Use | Replacement |
|---|---|---|
| `cosmic::app` (multi-window, `Core`) | The app, the windows, the side drawer | `iced::daemon` and our own list of windows |
| `cosmic_theme`, `ThemeMode` | Colours, light or dark | Our `Theme`. Light or dark comes from `system::theme_changes`. Inside a Lapin session, it uses the scheme of Lapin UX. |
| `cosmic_config` | Settings that Burrow watches for changes | `config.toml` with serde, watched with `notify`. A one-time import of the old settings (see below). |
| `cosmic::font::{mono, semibold, default}` | Fonts | System fonts through `cosmic-text` and `fontdb`. Burrow already uses them directly. |
| Header bar, window buttons | The window frame | Our own title bar on every desktop, with resize edges. `lapin.rs` already draws it. |
| `segmented_button`, `tab_bar` | Tabs | Our tab bar. It has reorder by drag, close, plus and scroll for overflow. |
| `menu`, `context_menu`, `popover`, `key_bind` | The window menu, the right-click menu | Our menu and context menu as iced overlays. Key bindings go in our own `shortcuts` module. |
| `settings`, `dropdown`, `toggler`, `slider`, `text_input`, `secure_input`, `tooltip`, `dialog`, `context_drawer`, `about` | Settings, Profiles, Colour schemes, Keyboard shortcuts, Password manager, About | `pick_list`, `toggler`, `slider`, `text_input` (secure), `tooltip` and `scrollable` from iced. Our own layouts for sections, dialogs and drawers. |
| `widget::icon` (icon theme) | Icons | SVG icons in the program for our own buttons. The app icon comes from our package. |
| `cosmic-files` dialog | Choose files (import and export of colour schemes, profile folders) | The file chooser of the desktop, through the XDG portal (`ashpd`) |
| `DndDestination`, `clipboard::dnd` | Drop of files | Our drag and drop module (see below) |
| `surface-message` | Popups on Wayland | iced overlays (see the menu limit above) |

These parts do not come from libcosmic. Burrow keeps them: `alacritty_terminal`, `cosmic-text`, the `i18n-embed` translations, `secret-service`, `fork` (to run as a daemon), `shlex` and `url`.

## The five rebuilt features

### 1. Drag tabs between windows

- All windows live in one process. A terminal belongs to the app, not to a window. A terminal is its `alacritty_terminal::Term` and its pty. To move a tab, Burrow moves that terminal from the tab list of one window to the tab list of another window. The shell keeps running.
- **Wayland:** Our drag and drop module starts a drag from the tab. The drag has a private type, `application/x-burrow-tab`, that carries a token. Another Burrow window accepts the drag, and the tab moves. A drop outside all Burrow windows opens the tab in a new window. This is a "tear off".
- **X11:** X11 gives the pointer position on the whole screen. For this reason, Burrow works out a drag between its own windows from the window positions. It does not use the drag and drop protocol. A tear off works in the same way.
- A reorder inside one tab bar is ordinary pointer handling.

### 2. Drag files and text in from other apps

Today, Burrow accepts only dropped files. After the port, Burrow accepts these types:

- **Files** (`text/uri-list` and `x-special/gnome-copied-files`). Burrow pastes them as quoted paths, as it does now.
- **Text** (`text/plain;charset=utf-8`, `text/plain` and `UTF8_STRING`). Burrow pastes the text in the same way as Paste. Text with a line break opens the paste window first.

How it works:

- **Wayland:** The module opens its own event queue on the Wayland connection of iced. It gets the connection from the display handle that iced gives us. It binds `wl_data_device_manager` and a `wl_data_device` for the seat. It tracks enter, motion, drop and leave over the surfaces of our windows. `smithay-clipboard` uses the same technique for copy and paste, and iced already uses `smithay-clipboard`. The connection of iced keeps the input serials valid. A drag needs valid serials.
- **X11:** Files arrive through the dropped-file events of winit. Text dropped on X11 needs the drag and drop handler of winit to accept text. It does not accept text now. We propose that change to winit. Until winit accepts it, X11 accepts only files.

### 3. Everything else that libcosmic did

The table above covers this item. Accessibility is new work. It is not a rebuild.

- Burrow uses `accesskit` with its Unix adapter, `accesskit_unix`. The adapter talks to the screen reader service (AT-SPI) over D-Bus. It needs nothing from iced.
- The first version gives names and roles to these parts:
  - the title bar, the tabs and the menus
  - Settings, the paste window and the password manager
- It also gives the visible text of the terminal and the cursor line.
- We test with Orca on GNOME and on KDE.

### 4. Password manager

- The storage stays on `secret-service` (the keyring of the desktop). It does not change.
- Burrow rebuilds the window. The window can do these actions:
  - List the saved passwords.
  - Add a password (a name and a hidden password).
  - Delete a password.
  - Type a password into the current terminal.
- Burrow saves new keyring entries under `io.github.znraznra.Burrow`. It still lists, uses and deletes the entries under `dev.lapinux.Terminal`.

### 5. Take fixes from upstream

The patch set ends. For this reason, fixes no longer come in with a rebase. These steps replace it:

- `docs/UPSTREAM.md` records the fork point (COSMIC Terminal `699ac42`, epoch-1.11.0). It maps each file of COSMIC Terminal to our file. Examples are `terminal.rs`, `terminal_box.rs`, `mouse_reporter.rs`, `terminal_theme.rs`, `config.rs` and `shortcuts.rs`.
- A weekly workflow replaces `terminal-upstream.yml`. It lists new COSMIC Terminal commits that touch the mapped files. It also lists new releases of `alacritty_terminal` and iced. It opens one issue with the list.
- Each listed commit gets a line in `docs/UPSTREAM.md`. The line says one of these: ported (with our commit), not needed, or not yet. Nobody skips a commit without a note.
- Our commits that port a fix say `Upstream: pop-os/cosmic-term@<hash>`.

## Settings carried over

On the first start, Burrow looks for `~/.config/burrow-terminal/config.toml`. If the file does not exist, Burrow reads `~/.config/cosmic/dev.lapinux.Terminal/v1/`. These are the settings of the patch set. Then Burrow writes its own file.

That folder has one RON value in each file. This is the layout of `cosmic_config`. Burrow only reads the folder. It never changes it. Burrow skips unknown keys and writes them to the log. Burrow never reads `com.system76.CosmicTerm`, the folder of COSMIC Terminal.

## Phases

Each phase is one pull request. Each phase has its own list of things to test again on real hardware. The sizes are rough. S is some days. M is about one week. L is two weeks or more.

| # | Phase | Size | Done when |
|---|---|---|---|
| 0 | Trim the rename branch to match decision 1 (see below). Merge it. | S | The patch set ships as Burrow, with its old package name and app ID. |
| 1 | Import COSMIC Terminal at `699ac42` with the Burrow patches applied. Commit it as the start of a crate at the root of the repository. Keep the copyright headers of System76. Then do the modules that have no libcosmic first: terminal core, mouse reporting, colour schemes, config types, shortcuts and translations. | M | Those modules build and pass their tests without libcosmic. |
| 2 | One window, one tab. Shell, typing, IME, output, scrollback, selection, copy and paste with the primary selection, mouse reporting, fonts, light and dark, GPU and software rendering. | L | A person can use the shell every day. |
| 3 | Window and tabs. Own title bar with resize edges, tab bar with reorder, menu, right-click menu, paste window, keyboard shortcuts, several windows and split panes. | L | Every item in the list of today's TESTING.md works, except the items below. Settings and About are in phase 4. Drag of text onto the window is in phase 6. "Outside a Lapin session" does not apply, because the port changes it on purpose: the Burrow look shows everywhere. |
| 4 | Settings. `config.toml` and the watch for changes, Settings, Profiles, Colour schemes (with the file chooser of the portal), Keyboard shortcuts, About and the one-time import of settings. | M | Settings stay after a restart. Old settings come over. |
| 5 | Password manager. | S | A user can add, use and delete a password. Old keyring entries still work. |
| 6 | Drag and drop. The Wayland module, files and text in, tabs between windows and tear off, X11 files and tab moves. | L | The five drag cases work on GNOME, KDE and COSMIC. |
| 7 | Accessibility with AccessKit. | M | Orca reads the window, the tabs, the menus, Settings and the terminal text. |
| 8 | Upstream tracking. `docs/UPSTREAM.md`, the new weekly workflow and the ledger, filled in up to the COSMIC Terminal tag that is current at that time. | S | The first weekly issue is open. |
| 9 | Release. An Arch package from crates.io dependencies. A Flatpak (`io.github.znraznra.Burrow`). CI (build, clippy, tests, Flatpak build). New README, `docs/` and CLAUDE.md for a normal Rust project. Remove the patch set and the old workflow. Update the links of Lapin UX. | M | The packages build in CI. The release notes list what to test again. |

Phases 5, 7 and 8 do not depend on each other. They can run at the same time as phases 4 to 6.

## Testing

- Unit tests cover these items:
  - the import of settings
  - the parse of drops (file lists and text)
  - the move of a tab between windows (at model level)
  - key bindings
  - the conversion of colour schemes
  - the check of the upstream ledger
- CI runs `cargo clippy --all-targets`, `cargo test`, `desktop-file-validate` and the Flatpak build.
- On real hardware, test every phase on these systems:
  - GNOME (Wayland)
  - KDE Plasma (Wayland and X11)
  - COSMIC
  - a Lapin UX session
  - Sway
  - one X11-only setup
  - one machine with no working GPU driver

## Risks

- **Wayland drag and drop on the connection of iced.** The module depends on two facts. winit does not bind its own `wl_data_device` on Wayland (it does not in 0.30). Our queue runs on its own thread. An update of winit or iced can change this. We keep the module small. A manual test list covers it.
- **Text dropped on X11** waits for a change in winit. Files work.
- **Menus are drawn inside the window.** In a very small window, a long menu is cut short.
- **Screen reader support for a terminal** is new for us. The first version covers the visible screen. It does not cover the whole scrollback.
- **iced changes fast.** We pin 0.14. We move up on purpose, with one pull request for each version.
- **In a Flatpak, a terminal must start shells on the host.** It uses `flatpak-spawn --host`. This needs `--talk-name=org.freedesktop.Flatpak`. Flathub accepts this for terminals. It is a broad permission. The listing must explain it.
- **Upstream drift.** The longer the port takes, the more COSMIC Terminal changes we must review in phase 8.

## Decisions (24 December 2026)

1. **The rename branch** ships only the project name, the repository links and the window title "Burrow". These items stay as they are until the port and change one time then:
   - the package (`lapin-ux-terminal`)
   - the command
   - the app ID (`dev.lapinux.Terminal`)
   - the settings folder
   - the `LAPIN_UX_TERMINAL` switch

   Phase 0 removed these items from the branch:
   - the renames of the package and the app ID
   - the patch that carries over settings and passwords
   - `replaces` and `conflicts` in the PKGBUILD
2. **Settings folder:** `~/.config/burrow-terminal/`. The name matches the command.
3. **Window frame:** Burrow draws its own title bar on every desktop. A desktop that draws frames for apps, for example KDE Plasma, does not draw its frame around Burrow.
4. **Flatpak is in the first release,** with the Arch package. The aim of the port is to reach other distributions.
5. **The switch for the Lapin colours outside a Lapin session** becomes `BURROW_LAPIN=1` with the port. In this way, no Burrow name has the Lapin UX prefix. Inside a Lapin session, Burrow does not need the switch.
