# Testing Burrow

This page shows how to check a change. It also lists the checks that need a real display. Read [CONTRIBUTING.md](CONTRIBUTING.md) first.

## Before you start

You need Arch Linux or an Arch-based system. You also need Rust, `git`, `just`, `clang` and `pkgconf`.

`makepkg` in `packaging/arch` builds and installs Burrow. It builds COSMIC Terminal at the pinned commit. Then it applies the patches in `packaging/lapin-ux-terminal/`.

## Stage A: patches and tests

Stage A needs no display. It installs nothing.

1. Rebuild the patched tree.
2. Run the checks and the tests.

```sh
git clone https://github.com/pop-os/cosmic-term.git ~/src/cosmic-term
git -C ~/src/cosmic-term checkout -B lapin-ux 699ac42384b917029082d45a01a9261a4ba75c45
git -C ~/src/cosmic-term am "$PWD"/packaging/lapin-ux-terminal/*.patch
cd ~/src/cosmic-term && cargo clippy --all-targets && cargo test
```

A passed test shows that the logic is correct. It does not show that the window looks correct. Do the next stages too.

## Stage B: headless images

Stage B needs no real display. It makes images of the window. Use it to see what Burrow draws.

1. Go back to the Burrow checkout. Stage A leaves you in `~/src/cosmic-term`.
2. Build the package. This does not install Burrow.
3. Run the script on the binary that you just built.

```sh
cd /path/to/burrow/packaging/arch && makepkg -sf && cd ../.. && \
  tools/screenshots/capture.sh packaging/arch/pkg/lapin-ux-terminal/usr/bin/lapin-ux-terminal /tmp/burrow-images
```

Each step runs only if the step before it passes. In this way, the script cannot use an old binary after a failed build.

- `-s` makes `makepkg` install missing build dependencies with `pacman`. This asks for your password. If you installed Rust outside the package manager, `makepkg` can still ask for the `cargo` package. Install the missing dependencies first, or let `-s` install them.
- If you set `BUILDDIR` in `makepkg.conf`, the binary is not in `packaging/arch/pkg`. Your shell does not get `BUILDDIR` from that file. Replace `<BUILDDIR>` with the folder that you configured, and use `<BUILDDIR>/lapin-ux-terminal/pkg/lapin-ux-terminal/usr/bin/lapin-ux-terminal` in the command.

Do not use `/usr/bin/lapin-ux-terminal` here. An installed build can be older than your change.

The script needs `gnome-shell`, `dbus-daemon`, `gdbus` and ImageMagick. [docs/GALLERY.md](docs/GALLERY.md) describes the method and its limits.

A headless image does not replace Stage C. It uses software rendering and a forced Lapin session. It does not show the real desktop, the real GPU, the clipboard or more than one monitor.

## Stage C: run Burrow in a real session

1. Build and install the package.
2. Start Burrow from the menu, or from another terminal.

```sh
cd packaging/arch
makepkg -sfi
lapin-ux-terminal
```

Keep the `-f` flag. After a `git pull`, the version number stays the same. Without `-f`, `makepkg` installs the old build again.

Note: Burrow writes only to `~/.config/cosmic/dev.lapinux.Terminal`.

## What needs a real display

Check each item in a real session. Mark what you checked and what you did not check.

- **Opening.** Start Burrow from the menu, next to COSMIC Terminal. The window name is Burrow. The menu and the dock show the rabbit icon. The settings of COSMIC Terminal do not change.
- **Title bar.** The icon and "Burrow" are on the left. Minimise, maximise and close work. A drag on the bar moves the window. A double-click on the bar maximises the window.
- **Tabs.** The plus button opens a tab. The close button of a tab closes it. A click on a tab selects it. When you close the last tab, the window closes. When a program exits in a background tab, only that tab closes.
- **Menu.** New tab, New window, Settings and About each open what their names say. A click outside the menu closes it.
- **Settings and About.** Each control changes what its name says. Burrow keeps the change after a restart. The About window shows the rabbit icon, the version and the credits. The title bar shows the rabbit icon next to "Burrow".
- **Safer paste.** Copy two or more lines. Paste them. The paste window shows the number of lines and the first lines. Test Paste, Enter, Cancel, Esc and a click outside the window. Do the same with a middle-click (primary selection). Do the same with a drag of text onto the window. A paste of one line shows no paste window.
- **Theme.** Change the desktop between light and dark. Burrow follows the theme.
- **Outside a Lapin session.** Use the own session of COSMIC. Burrow looks and behaves like stock COSMIC Terminal. It pastes without a paste window. Its name is still Burrow.
- **Everyday use.** Test typing, copy and paste, scrollback and resizing. Test a full-screen program, for example `htop`. Test a close of the window while a program runs.

When you report what you saw, name the items that you checked. Name the items that you did not check.

## Checks before a pull request

- The patches apply at the pinned commit with `git am`.
- `git diff packaging/` shows only the change that you intended.
- `cd packaging/arch && makepkg -f` builds from a clean folder.
- `shellcheck -S warning -s bash -e SC2034,SC2154,SC2164 packaging/arch/PKGBUILD` shows no warnings.
- `desktop-file-validate packaging/arch/dev.lapinux.Terminal.desktop` shows no errors.
- If you changed a document, the links in the README and in `docs/` point to real files.
