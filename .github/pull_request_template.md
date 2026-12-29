## What changed and why

<!-- Write a few plain sentences. Link the issue with "Refs #123". Do not use "Fixes". A bug is closed only after someone checks the fix on real hardware. -->

Refs #

## How I tried it

- [ ] The patches apply at the pinned commit. `cargo clippy --all-targets` and `cargo test` pass in the patched tree.
- [ ] I ran Burrow on a real screen. I say what I did and what I saw.
- [ ] I did not try it on a screen (documents or tooling only).

<!-- What did you click, type or run? What did you see? -->

## Screenshots

<!-- Add images of everything that people can see. A headless image from tools/screenshots/capture.sh is good. Say that it is headless. Delete this section if nothing changed visually. -->

## What needs a check on real hardware

<!-- List what you cannot check yourself: the real window, fractional scaling, more than one monitor, the clipboard, touch. Write "nothing" if there is nothing. -->

## Checklist

- [ ] I rebuilt the patches from the pinned commit. `git diff packaging/` shows only the intended change. (CodeRabbit does not review `.patch` files.)
- [ ] `makepkg -f` builds. `shellcheck` and `desktop-file-validate` show no problems.
- [ ] I updated the documents. I updated the README if users can see the change. I updated `docs/TECHNICAL.md` or the file for the area under `docs/technical/`.
- [ ] My words tell what the thing does. They do not compare it to another operating system (see CONTRIBUTING.md).
- [ ] I read the [Code of Conduct](../CODE_OF_CONDUCT.md). My change can be released under GPL-3.0-only.
