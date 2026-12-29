# Gallery

[Back to the README](../README.md) · [Testing](../TESTING.md) · [Technical reference](TECHNICAL.md)

These images show the Burrow window in a Lapin session. Read [How the images were made](#how-the-images-were-made) before you use them as proof of anything.

## Window

![The Burrow window with the dark colour scheme. One tab is open. The terminal shows a row of colour swatches, a file list and a short text file.](assets/screenshots/main-dark.png)

The dark colour scheme. The title bar has the app icon, the name Burrow and the window buttons. The tab bar has one tab, a plus button, Settings and the menu button. A status bar shows the profile and the number of panes.

![The Burrow window with the light colour scheme.](assets/screenshots/main-light.png)

The light colour scheme. This is the same content as the dark image.

![The Burrow window with the Paper colour scheme, a warm off-white background.](assets/screenshots/main-paper.png)

The Paper colour scheme.

## Tabs and panes

![Burrow with three tabs open. A tooltip over the plus button reads New tab, Control Shift T.](assets/screenshots/tabs.png)

Three tabs. The plus button opens a new tab.

![Burrow with three panes: one on the left, and two on the right, one above the other.](assets/screenshots/split.png)

Split panes. Split panes come from COSMIC Terminal. They are not a Burrow change.

## Menu, Settings and About

![The Burrow menu. It lists New tab, Split right, Split down, Close pane, Settings and About Burrow.](assets/screenshots/menu.png)

The menu. Each item that has a shortcut shows it on the right.

![The About Burrow window. It shows the rabbit icon, the version number and the credits.](assets/screenshots/about.png)

The About window. It shows the version, the base program and the credits. It also shows the independence notice.

![The Burrow Settings window over a terminal. It shows the profile, the shell, the colour scheme, the font size, the line spacing and the scrollback.](assets/screenshots/settings.png)

The Settings window with the dark colour scheme.

![The Burrow Settings window with the Paper colour scheme selected. The option to follow the system is off.](assets/screenshots/settings-paper.png)

The Settings window after you pick the Paper colour scheme. This turns off the option to follow the system.

## How the images were made

A script makes all of these images without a display. It needs a binary that you built. [TESTING.md](../TESTING.md#stage-b-headless-images) shows how to build it and which path to use. From the root of the checkout, run:

```bash
tools/screenshots/capture.sh packaging/arch/pkg/lapin-ux-terminal/usr/bin/lapin-ux-terminal docs/assets/screenshots
```

The script does these steps:

1. It starts a private D-Bus session and a headless GNOME Shell with one virtual monitor of 1600 by 1000 pixels.
2. It loads a small extension, `tools/screenshots/shot@burrow`. The extension takes screenshots and sends clicks and key presses.
3. It starts Burrow with `LAPIN_UX_TERMINAL=1` and software rendering (`ICED_BACKEND=tiny-skia`).
4. It sends clicks and keys, takes a screenshot at each step and crops the Burrow window.

The script keeps all its files in a temporary folder. It does not read or write your own Burrow settings.

Limits of these images:

- The Lapin session is forced on. The images do not show a real Lapin UX session.
- The renderer is software only. Colours, fonts and edges can differ on a real GPU.
- The window manager is GNOME Shell. It is not the Lapin UX or COSMIC desktop. Window borders and shadows can differ.
- There is no image of the paste question, because the headless session has no clipboard.
- There is no image of Burrow outside a Lapin session.
- The images do not replace the checks in [TESTING.md](../TESTING.md). Those checks need a real display.

The prompt in each image reads `burrow`. The script sets it, so that no user name or host name appears.
