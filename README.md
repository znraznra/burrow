<p align="center">
  <img src="docs/assets/burrow-icon.svg" alt="Burrow icon: a white rabbit leaping over a cursor on a blue tile" width="120">
</p>

<h1 align="center">Burrow</h1>

<p align="center"><b>A terminal that opens and works, for the Lapin UX desktop.</b></p>

<p align="center">
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/licence-GPL--3.0--only-blue"></a>
  <img alt="Status: preview" src="https://img.shields.io/badge/status-preview-orange">
  <img alt="Built with Rust" src="https://img.shields.io/badge/built%20with-Rust-b7410e">
  <img alt="Platform: Arch Linux" src="https://img.shields.io/badge/platform-Arch%20Linux-1793d1">
  <a href="https://coderabbit.ai"><img alt="Reviewed by CodeRabbit: number of reviews" src="https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fznraznra%2Fburrow%2Fbadges%2Fcoderabbit.json"></a>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="docs/GALLERY.md">Gallery</a> ·
  <a href="docs/ROADMAP.md">Roadmap</a> ·
  <a href="docs/TECHNICAL.md">Technical reference</a> ·
  <a href="TESTING.md">Testing</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

<p align="center">
  <img src="docs/assets/screenshots/main-dark.png" alt="The Burrow window with the dark colour scheme. One tab is open. The terminal shows a row of colour swatches, a file list and a short text file." width="720">
</p>

Burrow is the optional terminal for [Lapin UX](https://github.com/znraznra/lapin-ux). It is [COSMIC Terminal](https://github.com/pop-os/cosmic-term) with its own names, its own settings folder and the Lapin look. Lapin UX does not install Burrow. You add it when you want it.

The name is for where a terminal takes you: down to the core of the system. The icon is a rabbit that leaps over the cursor on its way down the burrow.

Until 13 December 2026, the name was Lapin Terminal. The package, the command and the settings folder keep their old names for now. They change one time, when Burrow moves to iced. Read the [plan](docs/ICED-PORT-PLAN.md).

## Features

- A GPU-drawn terminal. It is built on COSMIC Terminal and on the terminal library of Alacritty.
- Tabs, a menu, a Settings window and an About window in the Lapin UX style. They follow the light or dark theme.
- A question before Burrow pastes text that contains a line break. A shell does not run the text until you agree.
- Its own app ID (`dev.lapinux.Terminal`), its own window title and its own settings. It does not change COSMIC Terminal or an Alacritty setup.
- The Lapin look shows only in a Lapin UX session. In other sessions, Burrow behaves like stock COSMIC Terminal, with its own names.
- It sets no default application and changes no shared desktop setting.
- It makes no network connections of its own.

## Preview

<table>
  <tr>
    <td width="50%"><img src="docs/assets/screenshots/tabs.png" alt="Burrow with three tabs open. The tab bar has a plus button. A tooltip reads New tab, Control Shift T."></td>
    <td width="50%"><img src="docs/assets/screenshots/settings.png" alt="The Burrow Settings window over a terminal. It shows the profile, the shell, the colour scheme, the font size, the line spacing and the scrollback."></td>
  </tr>
  <tr>
    <td align="center">Tabs</td>
    <td align="center">Settings</td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/assets/screenshots/main-light.png" alt="The Burrow window with the light colour scheme."></td>
    <td width="50%"><img src="docs/assets/screenshots/about.png" alt="The About Burrow window. It shows the rabbit icon, the version number and the credits."></td>
  </tr>
  <tr>
    <td align="center">Light scheme</td>
    <td align="center">About</td>
  </tr>
</table>

More images are in the [gallery](docs/GALLERY.md).

A script made these images in a headless session, with software rendering and the Lapin session forced on. They show what Burrow draws. They do not replace a check on a real display. Read [how they were made](docs/GALLERY.md#how-the-images-were-made).

## Quick start

You need Arch Linux or an Arch-based system.

```bash
git clone https://github.com/znraznra/burrow
cd burrow/packaging/arch
makepkg -sfi
```

Start Burrow from the application menu, or run `lapin-ux-terminal`. Keep the `-f` flag. After a `git pull`, the version number stays the same, and `-f` forces a new build.

To remove Burrow:

```bash
sudo pacman -R lapin-ux-terminal
```

Your settings stay in `~/.config/cosmic/dev.lapinux.Terminal`. To delete them, remove that folder.

## Documentation

| Page | What it covers |
|---|---|
| [Gallery](docs/GALLERY.md) | Images of the window, with notes on how they were made |
| [Technical reference](docs/TECHNICAL.md) | Overview, privacy rule, build notes |
| [Terminal](docs/technical/terminal.md) | Names, the Lapin session check, how to rebuild the patched tree |
| [Architecture](docs/ARCHITECTURE.md) | How the pinned source and the patches fit together |
| [Roadmap](docs/ROADMAP.md) | What comes next, and what is not planned |
| [Iced port plan](docs/ICED-PORT-PLAN.md) | The planned move away from libcosmic, so that Burrow runs on any Linux distribution |
| [Work log](docs/WORKLOG.md) | The days when work on Burrow happened |
| [Testing](TESTING.md) | What to check, and what needs a real display |

## Get involved

A test on your own computer helps as much as a code change. Read [CONTRIBUTING.md](CONTRIBUTING.md) to report a problem or to send a patch. Follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Licence and credits

Burrow is GPL-3.0-only. Read [LICENSE](LICENSE). This applies to these items:

- the files of the project (but not the licence text, which belongs to the FSF)
- the patches in `packaging/lapin-ux-terminal/`
- the built program

COSMIC Terminal is also GPL-3.0-only. The terminal library of Alacritty is Apache-2.0 or MIT. COSMIC Terminal uses that library. [CREDITS.md](CREDITS.md) lists all third-party credits.

Burrow is an independent project. Microsoft, System76 and the Alacritty project are not its partners and do not endorse it. Burrow includes no Microsoft logos, artwork or proprietary fonts.
