# Credits

Burrow is based on [COSMIC Terminal](https://github.com/pop-os/cosmic-term)
by System76. Burrow is a set of patches on COSMIC Terminal. COSMIC Terminal is
GPL-3.0-only. For this reason, the patches in `packaging/lapin-ux-terminal/` and
the built program are GPL-3.0-only. The Rust crates of COSMIC Terminal keep their
own licences. The other files in this repository are also GPL-3.0-only.

| Component | Use | Licence | How it gets here | Source |
|---|---|---|---|---|
| COSMIC Terminal | The terminal itself, at the pinned commit `699ac42` (epoch-1.11.0) | GPL-3.0-only | `makepkg` downloads it, then applies the patches | [pop-os/cosmic-term](https://github.com/pop-os/cosmic-term) |
| libcosmic | Widgets, window, theme | MPL-2.0 | `cargo` downloads it at the version in the `Cargo.lock` of COSMIC Terminal | [pop-os/libcosmic](https://github.com/pop-os/libcosmic) |
| Alacritty's terminal library (`alacritty_terminal`) | Terminal emulation | Apache-2.0 | `cargo` downloads it at the version in the `Cargo.lock` of COSMIC Terminal | [alacritty/alacritty](https://github.com/alacritty/alacritty) |
| Other Rust crates used by COSMIC Terminal | Text shaping, fonts, GPU drawing and Wayland | Various, mostly MIT and Apache-2.0 | `cargo` downloads them at the versions in `Cargo.lock` | [crates.io](https://crates.io), or the Git repository named in each crate's `source` entry in COSMIC Terminal's [`Cargo.lock`](https://github.com/pop-os/cosmic-term/blob/699ac42384b917029082d45a01a9261a4ba75c45/Cargo.lock) (for example `cosmic-files` and libcosmic) |
| Lapin UX | The desktop that this terminal is made for. Lapin UX does not install Burrow. | GPL-3.0-only | not part of this package | [znraznra/lapin-ux](https://github.com/znraznra/lapin-ux) |

Burrow was first built on Alacritty v0.17.0. At that time, its name was Lapin Terminal. This was
from 30 November to 7 December 2026.

## Trademarks

Microsoft, Windows, Fluent and Selawik are trademarks of Microsoft. COSMIC is a
trademark of System76. Alacritty is the name of the upstream project.

Burrow (formerly Lapin Terminal) is an independent open-source project. Microsoft,
System76, the Alacritty project and other trademark owners are not its partners.
They do not sponsor it and do not endorse it. Burrow includes no Microsoft logos,
artwork or proprietary fonts.
