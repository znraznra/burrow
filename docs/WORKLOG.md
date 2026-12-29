# Work log

[Back to the README](../README.md) · [Roadmap](ROADMAP.md)

This page lists the days when work on Burrow happened. The list comes from the commit history of `main`. Burrow started as Lapin Terminal, in Lapin UX issue znraznra/lapin-ux#225. It moved to this repository before the work was merged there.

| Day | What moved | Phase |
|---|---|---|
| Mon 30 Nov 2026 | Alacritty v0.17.0 as a patch set. It had its own names, configuration folder, socket and log, a session gate and an Arch package with its own dependencies. A weekly check tested the patches on the latest Alacritty release. | Build |
| Mon 7 Dec 2026 | The project moved to its own repository. It got the Lapin UX layout: README, contribution and security guides, templates and a technical reference. | Docs |
| Mon 7 Dec 2026 | The project moved to COSMIC Terminal epoch-1.11.0. It got its own names, the Lapin look from the prototype (title bar, tabs, menu, Settings, About) and a window that asks before it pastes text with a line break. The weekly check now follows the tags of COSMIC Terminal. | Build |
| Thu 24 Dec 2026 | The project got the name Burrow: the project, the repository `znraznra/burrow` and the window title. The package, the command and the settings keep their names until the move to iced. The plan is in ICED-PORT-PLAN.md. | Docs |
