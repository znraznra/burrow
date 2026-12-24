# Plan: Burrow on iced

Status: decisions made on 24 December 2026 (see the end). Nothing here is built yet.

## Goal

Burrow becomes a terminal anyone can install on any Linux distribution. It moves off
libcosmic onto plain [iced](https://github.com/iced-rs/iced) 0.14 from crates.io and stops being a
patch set on COSMIC Terminal. It keeps everything Burrow does today, and rebuilds the parts
libcosmic used to give it:

- dragging tabs between windows
- dragging files and text in from other apps
- everything else libcosmic does for Burrow (listed below)
- the password manager
- a steady way to take fixes from COSMIC Terminal, Alacritty's terminal library and iced

Lapin UX keeps using Burrow: inside a Lapin session it takes Lapin UX's colours.

## Names

| | Patch set, after phase 0 | After the port |
|---|---|---|
| Project and window title | Burrow | Burrow |
| Package and command | `lapin-ux-terminal` (unchanged) | `burrow-terminal` |
| App ID | `dev.lapinux.Terminal` (unchanged) | `io.github.znraznra.Burrow` |
| Settings | `~/.config/cosmic/dev.lapinux.Terminal/v1/` | `~/.config/burrow-terminal/config.toml` |
| Lapin colours outside a Lapin session | `LAPIN_UX_TERMINAL=1` (unchanged) | `BURROW_LAPIN=1` |
| Repository | `znraznra/burrow` | `znraznra/burrow` |

The package, command, app ID and settings change once, with the port, so a user's settings
move only once.

## What iced 0.14 already gives us

Checked in the 0.14.0 sources (iced, iced_runtime 0.14.0, iced_winit 0.14.1, winit 0.30.13):

- several windows (`iced::daemon`), split panes (`pane_grid`)
- clipboard and primary selection (`clipboard::read_primary`, `write_primary`)
- typing other scripts with an input method (IME): the terminal widget already uses iced's
  `input_method` API, which is iced's own, not libcosmic's
- moving, resizing, minimising and maximising a window from our own title bar
  (`window::drag`, `drag_resize`, `minimize`, `toggle_maximize`)
- the desktop's light or dark setting (`system::theme`, `theme_changes`, through the
  `linux-theme-detection` feature)
- Wayland and X11, a GPU renderer and a software renderer (tiny-skia) for machines without one
- access to the native window and display handles (`window::run`), which the drag and drop
  work below needs

What it does not give us, and what this plan builds:

- **Drag and drop on Wayland.** winit 0.30 has none at all on Wayland; dropped files only arrive
  on X11. iced has no drag source on any platform.
- **Accessibility.** iced 0.14 has no screen reader support. (Burrow has none today either:
  libcosmic's `a11y` feature is switched off in COSMIC Terminal because it crashed the file
  chooser.)
- **Menus that reach past the window edge.** Plain iced draws menus inside the window. A menu
  near the edge of a small window is moved or cut to fit.
- Menus, tabs, dialogs, the settings layout, icons from the icon theme, the file chooser and the
  About page, which were libcosmic widgets.

## What libcosmic does for Burrow today, and what replaces it

| libcosmic part | Used for | Replacement |
|---|---|---|
| `cosmic::app` (multi-window, `Core`) | the app, windows, the side drawer | `iced::daemon` and our own window list |
| `cosmic_theme`, `ThemeMode` | colours, light or dark | our `Theme`; light or dark from `system::theme_changes`; Lapin UX's scheme inside a Lapin session |
| `cosmic_config` | settings, watched for changes | `config.toml` with serde, watched with `notify`; one-time import of the old settings (below) |
| `cosmic::font::{mono, semibold, default}` | fonts | system fonts through `cosmic-text`/`fontdb` (already used directly) |
| header bar, window buttons | window frame | our own title bar on every desktop (already drawn in `lapin.rs`), with resize edges |
| `segmented_button`, `tab_bar` | tabs | our tab bar: reorder by dragging, close, +, overflow scrolling |
| `menu`, `context_menu`, `popover`, `key_bind` | window menu, right-click menu | our menu and context menu as iced overlays; key bindings in our own `shortcuts` module |
| `settings`, `dropdown`, `toggler`, `slider`, `text_input`, `secure_input`, `tooltip`, `dialog`, `context_drawer`, `about` | Settings, Profiles, Colour schemes, Keyboard shortcuts, Password manager, About | iced's `pick_list`, `toggler`, `slider`, `text_input` (secure), `tooltip`, `scrollable`; our own section, dialog and drawer layouts |
| `widget::icon` (icon theme) | icons | bundled SVG icons for our own buttons; app icon from our package |
| `cosmic-files` dialog | choosing files (colour scheme import and export, profile folders) | the desktop's file chooser through the XDG portal (`ashpd`) |
| `DndDestination`, `clipboard::dnd` | dropping files | our drag and drop module (below) |
| `surface-message` | popups on Wayland | iced overlays (see the menu limit above) |

Not from libcosmic, kept as they are: `alacritty_terminal`, `cosmic-text`, `i18n-embed`
translations, `secret-service`, `fork` (daemonising), `shlex`, `url`.

## The five rebuilt features

### 1. Dragging tabs between windows

- All windows live in one process, and a terminal (its `alacritty_terminal::Term` and pty)
  belongs to the app, not to a window. Moving a tab is moving that terminal from one window's tab
  list to another's; the shell keeps running.
- **Wayland:** our drag and drop module starts a drag from the tab with a private type
  (`application/x-burrow-tab`) carrying a token. Another Burrow window accepts it and the tab
  moves. A drop outside any Burrow window opens the tab in a new window ("tear off").
- **X11:** X11 gives the pointer position on the whole screen, so a drag between our own windows
  is worked out from window positions, without the drag and drop protocol. Tear off works the
  same way.
- Reordering inside one tab bar is ordinary pointer handling.

### 2. Dragging files and text in from other apps

Today Burrow only accepts dropped files. After the port it accepts:

- **files** (`text/uri-list`, `x-special/gnome-copied-files`): pasted as quoted paths, as now
- **text** (`text/plain;charset=utf-8`, `text/plain`, `UTF8_STRING`): pasted through the same
  path as Paste, so text with a line break opens the paste sheet first

How:

- **Wayland:** the module opens its own event queue on iced's Wayland connection (from the display
  handle iced gives us), binds `wl_data_device_manager` and a `wl_data_device` for the seat, and
  tracks enter, motion, drop and leave over our windows' surfaces. This is the same technique
  `smithay-clipboard`, which iced already uses for the clipboard, uses for copy and paste. Using
  iced's own connection keeps the input serials valid, which starting a drag needs.
- **X11:** files arrive through winit's dropped-file events. Text dropped on X11 needs winit's
  drag and drop handler to accept text, which it does not; we propose that change to winit and,
  until it lands, X11 accepts files only.

### 3. Everything else libcosmic did

Covered by the table above. In addition, accessibility is new work rather than a rebuild:

- `accesskit` with its Unix adapter (`accesskit_unix`), which talks to the screen reader service
  (AT-SPI) over D-Bus and needs nothing from iced.
- First version: names and roles for the title bar, tabs, menus, Settings, the paste sheet and
  the password manager, and the terminal's visible text and cursor line.
- Checked with Orca on GNOME and KDE.

### 4. Password manager

- Storage stays on `secret-service` (the desktop keyring), unchanged.
- The window is rebuilt: list saved passwords, add one (name and hidden password), delete one,
  and type one into the current terminal.
- Keyring entries are saved under `io.github.znraznra.Burrow`. Entries under
  `dev.lapinux.Terminal` are still listed, used and deleted.

### 5. Taking fixes from upstream

The patch set ends, so fixes no longer come in by rebasing. Instead:

- `docs/UPSTREAM.md` records the fork point (COSMIC Terminal `699ac42`, epoch-1.11.0) and maps
  each of their files to ours (`terminal.rs`, `terminal_box.rs`, `mouse_reporter.rs`,
  `terminal_theme.rs`, `config.rs`, `shortcuts.rs`, and so on).
- The weekly workflow replaces `terminal-upstream.yml`. It lists new COSMIC Terminal commits
  that touch the mapped files, and new releases of `alacritty_terminal` and iced, and opens one
  issue with the list.
- Every listed commit gets a line in `docs/UPSTREAM.md`: ported (with our commit), not needed, or
  not yet. Nothing is skipped silently.
- Our own commits that port a fix say `Upstream: pop-os/cosmic-term@<hash>`.

## Settings carried over

On the first start, if `~/.config/burrow-terminal/config.toml` does not exist, Burrow reads
`~/.config/cosmic/dev.lapinux.Terminal/v1/` (the patch set's settings) and writes its own file.

That folder is one RON value per file (`cosmic_config`'s layout). It is only read, never
changed. Unknown keys are skipped and logged. COSMIC Terminal's own
`com.system76.CosmicTerm` is never read.

## Phases

Each phase is one pull request, with its own list of things to retest on real hardware.
Sizes are rough: S is days, M is about a week, L is two weeks or more.

| # | Phase | Size | Done when |
|---|---|---|---|
| 0 | The rename branch trimmed to match decision 1 (see below) and merged | S | the patch set ships as Burrow under its old package name and app ID |
| 1 | Import: COSMIC Terminal at `699ac42` with the Burrow patches applied, committed as the starting point of a crate at the repository root, keeping System76's copyright headers. Then the libcosmic-free modules first: terminal core, mouse reporting, colour schemes, config types, shortcuts, translations | M | those modules build and test without libcosmic |
| 2 | One window, one tab: shell, typing, IME, output, scrollback, selection, copy and paste with primary selection, mouse reporting, fonts, light and dark, GPU and software rendering | L | a shell is usable day to day |
| 3 | Window and tabs: own title bar with resize edges, tab bar with reorder, menu, right-click menu, paste sheet, keyboard shortcuts, several windows, split panes | L | everything in today's TESTING.md list except Settings and About (phase 4), dragging text onto the window (phase 6) and "Outside a Lapin session", which the port changes on purpose: the Burrow look shows everywhere |
| 4 | Settings: `config.toml` and watching, Settings, Profiles, Colour schemes (with portal file chooser), Keyboard shortcuts, About, the one-time settings import | M | settings survive a restart and old settings come over |
| 5 | Password manager | S | add, use and delete, old keyring entries still work |
| 6 | Drag and drop: Wayland module, files and text in, tabs between windows and tear off, X11 files and tab moves | L | the five drag cases work on GNOME, KDE and COSMIC |
| 7 | Accessibility with AccessKit | M | Orca reads the window, tabs, menus, Settings and terminal text |
| 8 | Upstream tracking: `docs/UPSTREAM.md`, the new weekly workflow, the ledger filled in up to the then-current COSMIC Terminal tag | S | first weekly issue opened |
| 9 | Release: Arch package from crates.io dependencies, Flatpak (`io.github.znraznra.Burrow`), CI (build, clippy, tests, Flatpak build), README, `docs/` and CLAUDE.md rewritten for a normal Rust project, patch set and old workflow removed, Lapin UX's links updated | M | packages build in CI; release notes list what to retest |

Phases 5, 7 and 8 do not depend on each other and can run alongside 4 to 6.

## Testing

- Unit tests: settings import, drop parsing (file lists, text), tab move between windows (model
  level), key bindings, colour scheme conversion, upstream ledger check.
- In CI: `cargo clippy --all-targets`, `cargo test`, `desktop-file-validate`, the Flatpak build.
- On real hardware for every phase: GNOME (Wayland), KDE Plasma (Wayland and X11), COSMIC,
  a Lapin UX session, Sway, and one X11-only setup; one machine without a working GPU driver.

## Risks

- **Wayland drag and drop on iced's connection.** It relies on winit not binding its own
  `wl_data_device` on Wayland (it does not in 0.30) and on dispatching our queue on its own
  thread. A winit or iced update could change that; the module is kept small and covered by a
  manual test list.
- **Text dropped on X11** waits on a winit change. Files work.
- **Menus are drawn inside the window**, so in a very small window a long menu is cut short.
- **Screen reader support for a terminal** is new ground for us; the first version covers the
  visible screen, not the whole scrollback.
- **iced moves fast.** We pin 0.14 and move up deliberately, one pull request per version.
- **Inside a Flatpak, a terminal must start shells on the host** (through
  `flatpak-spawn --host`, which needs `--talk-name=org.freedesktop.Flatpak`). Flathub accepts
  this for terminals, but it is a broad permission and has to be explained in the listing.
- **Upstream drift.** The longer the port takes, the more COSMIC Terminal changes to review in
  phase 8.

## Decisions (24 December 2026)

1. **The rename branch** ships only the project name, the repository links and the window title
   "Burrow". The package (`lapin-ux-terminal`), command, app ID (`dev.lapinux.Terminal`), settings
   folder and the `LAPIN_UX_TERMINAL` switch stay as they are until the port, and change once
   then. Phase 0 took out of the branch the package and app ID renames, the settings and password
   carry-over patch and the PKGBUILD's `replaces`/`conflicts`.
2. **Settings folder:** `~/.config/burrow-terminal/`, matching the command.
3. **Window frame:** Burrow draws its own title bar on every desktop. Desktops that draw frames
   for apps (KDE Plasma, for example) will not draw theirs around Burrow.
4. **Flatpak is in the first release**, alongside the Arch package, since reaching other
   distributions is the point of the port.
5. **The switch for the Lapin colours outside a Lapin session** becomes `BURROW_LAPIN=1` with the
   port, so that no Burrow name carries the Lapin UX prefix. Inside a Lapin session it is not
   needed.
