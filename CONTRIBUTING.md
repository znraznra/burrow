# Contributing to Burrow

Thank you for your help. Burrow is the optional terminal for [Lapin UX](https://github.com/znraznra/lapin-ux). Lapin UX is a desktop for people who want things to work. You do not have to write code to help. A test and a report of what broke help as much as a code change.

Read the [Code of Conduct](CODE_OF_CONDUCT.md) first. Do not report a security problem in a public issue. Use the [Security Policy](SECURITY.md).

## Ways to help

- **Test Burrow on your own computer.** Report what does not work. Many checks need a real display. The [testing guide](TESTING.md) lists them.
- **Improve the documents.** These are the README, the files in [`docs/`](docs/) and the testing guide.
- **Pick a bug or a feature** from the [issue list](https://github.com/znraznra/burrow/issues).
- **Answer questions** in [Discussions](https://github.com/znraznra/burrow/discussions).

## Report a bug

1. Look in the [open issues](https://github.com/znraznra/burrow/issues). If the bug is there, add what you know.
2. If it is not there, open a new issue. Use the **Bug report** template.
3. Say how you started Burrow. Say which shell and which programs were open. Say what you did before the problem appeared.
4. Attach the log file `dev.lapinux.Terminal-*.log` from `/tmp`, if the file exists.

If you are not sure that it is a bug, ask in Discussions.

## Suggest a feature

Open an issue. Use the **Feature request** template. Say what you wanted to do and where Burrow stopped you. Do not give only the feature that you want.

Some things are left out on purpose. Read "Not planned" in the [roadmap](docs/ROADMAP.md) first. For a big change, talk to us in an issue before you start work.

## Send a change

You need Arch Linux or an Arch-based system, and Rust. The first build takes a long time.

Burrow is COSMIC Terminal plus a set of patches. It does not contain a copy of the COSMIC Terminal source. A change is a patch in `packaging/lapin-ux-terminal/`. Follow these steps:

1. Fork the repository and make a branch.
2. Rebuild the patched tree at the pinned commit. [docs/technical/terminal.md](docs/technical/terminal.md) shows how.
3. Make your change in that tree and try it.
4. Run `cargo clippy --all-targets` and `cargo test` in that tree.
5. Make the patches again from that tree.
6. Open a pull request and fill in the template.

Warning: do not make the patches from an old checkout. An old checkout silently removes later fixes.

### Rules that protect other computers

Read all of [CLAUDE.md](CLAUDE.md) before you change anything. It is for people and for AI assistants.

- **Burrow writes only its own folders.** Its settings are in `~/.config/cosmic/dev.lapinux.Terminal`. Burrow must not read or change the COSMIC Terminal settings or the Alacritty settings of a user. It must not change a shared COSMIC or GTK setting. It must not change `mimeapps.list`. It can read the light or dark theme of the desktop, so that it can follow the theme.
- **The Lapin look stays behind the Lapin session gate.** Outside a Lapin session, Burrow behaves like stock COSMIC Terminal, with its own names.
- **No network access.** Burrow makes no network connections of its own.

### Before you open the pull request

- The patches apply to the pinned commit with `git am`.
- `git diff packaging/` shows only the change that you intended.
- `cd packaging/arch && makepkg -f` builds from a clean folder.
- You tried the change. Say how in the pull request.
- You attached screenshots of everything that people can see. A headless image is good. Say that it is headless. [docs/GALLERY.md](docs/GALLERY.md) shows how to make one.
- You updated the documents. Update the README if users can see the change. Add the details to [`docs/TECHNICAL.md`](docs/TECHNICAL.md) and to the file for the area under `docs/technical/`.

### Words matter

Lapin UX is a desktop that you already know how to use. It has a zero learning curve. In the README, the documents, the package descriptions, the on-screen text and the commit messages, tell what the thing does. Do not compare it to another operating system or to its version names. Call the key the **Super** key. [CLAUDE.md](CLAUDE.md) lists the few exceptions, for example the third-party credits.

Write the documents in [ASD-STE100](https://www.asd-ste100.org/) Simplified Technical English:

- Use short sentences. Write one instruction in each sentence.
- Use the active voice and the present tense.
- Use the same word for the same thing every time.
- Do not use contractions or idioms.

### Commits and issues

- Write the commit message in plain words. Say what changed and why.
- Refer to the issue with `Refs #123`. Do not use `Fixes #123`. A bug is closed only after someone confirms the fix on real hardware.
- Make one change in each pull request when you can. A small pull request gets a review sooner.

## Licence

Burrow is GPL-3.0-only. Read [LICENSE](LICENSE). This applies to the files of the project, to the patches in `packaging/lapin-ux-terminal/` and to the built program. COSMIC Terminal is also GPL-3.0-only. When you send a change, you agree to release it under GPL-3.0-only. Third-party assets keep their own licences. [CREDITS.md](CREDITS.md) lists them. Do not add anything that you have no right to share. Do not add Microsoft logos, artwork or proprietary fonts.

## Questions

Ask in [Discussions](https://github.com/znraznra/burrow/discussions). No question is too basic.
