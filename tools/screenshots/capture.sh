#!/usr/bin/env bash
# Takes the screenshots in docs/assets/screenshots without a display.
#
# It starts a private D-Bus session and a headless GNOME Shell with one virtual monitor. A small
# extension (shot@burrow) lets this script take screenshots and send clicks and keys. Burrow runs
# with software rendering and the Lapin session forced on (LAPIN_UX_TERMINAL=1).
# Everything lives in a temporary folder. The script does not touch your own settings.
#
# Usage: tools/screenshots/capture.sh [PATH_TO_lapin-ux-terminal] [OUTPUT_DIR]
# Needs: gnome-shell, dbus-daemon, gdbus, ImageMagick (magick), bash.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
APP=${1:-$(command -v lapin-ux-terminal || true)}
[ -x "$APP" ] || { echo "Give the path of the lapin-ux-terminal binary as the first argument." >&2; exit 1; }
OUT=${2:-$here/../../docs/assets/screenshots}
WORK=$(mktemp -d)
DISPLAY_NAME=burrow-shot-$$   # one name for each run, so two runs never share a socket
DBUS_PID=
SHELL_PID=

cleanup() {
    pkill_mine lapin-ux-termin
    [ -n "$SHELL_PID" ] && kill "$SHELL_PID" 2>/dev/null || true
    [ -n "$DBUS_PID" ] && kill "$DBUS_PID" 2>/dev/null || true
    sleep 2
    rm -rf "$WORK" "${XDG_RUNTIME_DIR:?}/$DISPLAY_NAME" "$XDG_RUNTIME_DIR/$DISPLAY_NAME.lock"
}
trap cleanup EXIT

# Lists the processes of this run. They carry our Wayland display name.
mine() {
    local p
    for p in $(pgrep -x "$1" || true); do
        if grep -qaxF "WAYLAND_DISPLAY=$DISPLAY_NAME" < <(tr '\0' '\n' <"/proc/$p/environ" 2>/dev/null); then
            echo "$p"
        fi
    done
}

# Stops only the processes of this run.
pkill_mine() {
    local p
    for p in $(mine "$1"); do kill "$p" 2>/dev/null || true; done
    sleep 1
}

export XDG_CONFIG_HOME=$WORK/cfg XDG_DATA_HOME=$WORK/data XDG_CACHE_HOME=$WORK/cache GSETTINGS_BACKEND=keyfile
HOME_DEMO=$WORK/home
CFG=$XDG_CONFIG_HOME/cosmic/dev.lapinux.Terminal/v1
mkdir -p "$XDG_CONFIG_HOME/glib-2.0/settings" "$XDG_DATA_HOME/gnome-shell/extensions" "$XDG_CACHE_HOME" \
    "$HOME_DEMO/demo/src" "$HOME_DEMO/demo/docs" "$CFG" "$OUT"
cp -R "$here/shot@burrow" "$XDG_DATA_HOME/gnome-shell/extensions/"

cat >"$XDG_CONFIG_HOME/glib-2.0/settings/keyfile" <<'KEYS'
[org/gnome/shell]
enabled-extensions=['shot@burrow']
disable-user-extensions=false
disable-extension-version-validation=true
KEYS

# Demo files. The prompt has no user name or host name, so the images show neither.
echo 'hello from the burrow' >"$HOME_DEMO/demo/notes.txt"
touch "$HOME_DEMO/demo/src/main.rs" "$HOME_DEMO/demo/docs/README.md"
cat >"$HOME_DEMO/.bashrc" <<'RC'
PS1='\[\e[1;34m\]burrow\[\e[0m\]:\[\e[1;32m\]\w\[\e[0m\]$ '
alias ls='ls --color=auto'
cd ~/demo
RC
cat >"$HOME_DEMO/demo/palette.sh" <<'PAL'
#!/bin/bash
for i in 0 1 2 3 4 5 6 7; do printf '\e[4%dm  %d  \e[0m' $i $i; done; echo
for i in 0 1 2 3 4 5 6 7; do printf '\e[10%dm  %d  \e[0m' $i $((i+8)); done; echo
printf '\e[1mbold\e[0m \e[3mitalic\e[0m \e[4munderline\e[0m \e[9mstrike\e[0m \e[31mred\e[0m \e[32mgreen\e[0m \e[33myellow\e[0m \e[34mblue\e[0m \e[35mmagenta\e[0m \e[36mcyan\e[0m\n'
PAL
chmod +x "$HOME_DEMO/demo/palette.sh"

# The default profile starts bash with the demo prompt and sets the tab title.
echo "{0:(name:\"Default\",command:\"bash --rcfile $HOME_DEMO/.bashrc -i\",tab_title:\"Burrow demo\",working_directory:\"\",drain_on_exit:false)}" >"$CFG/profiles"
echo 'Some(0)' >"$CFG/default_profile"

out=$(dbus-daemon --session --fork --print-address --print-pid)
DBUS_SESSION_BUS_ADDRESS=$(echo "$out" | head -1)
export DBUS_SESSION_BUS_ADDRESS
DBUS_PID=$(echo "$out" | tail -1)

rm -f "$XDG_RUNTIME_DIR/$DISPLAY_NAME" "$XDG_RUNTIME_DIR/$DISPLAY_NAME.lock"
gnome-shell --headless --wayland --no-x11 --virtual-monitor 1600x1000 \
    --wayland-display=$DISPLAY_NAME >"$WORK/shell.log" 2>&1 &
SHELL_PID=$!
for _ in $(seq 120); do grep -q "GNOME Shell started" "$WORK/shell.log" && break; sleep .5; done
sleep 3

call() { gdbus call --session --dest dev.burrow.Shot --object-path /dev/burrow/Shot --method "dev.burrow.Shot.$1" "${@:2}" >/dev/null; }
click() { call Click "$1" "$2"; sleep .6; }
key() { call Key "$1" "${2:-0}"; sleep .4; }
typ() { call Type "$1"; sleep .4; }
launch() {
    HOME=$HOME_DEMO WAYLAND_DISPLAY=$DISPLAY_NAME LAPIN_UX_TERMINAL=1 ICED_BACKEND=tiny-skia \
        "$APP" >"$WORK/app.log" 2>&1 &
}
fresh() {
    pkill_mine lapin-ux-termin
    launch
    sleep 5
    # Burrow forks into the background, so look for the process, not for the PID of the launcher.
    if [ -z "$(mine lapin-ux-termin)" ]; then
        echo "Burrow did not start. Its output:" >&2
        cat "$WORK/app.log" >&2
        exit 1
    fi
    click 800 500
}
# The window is 1022 x 766 pixels, centred at 289,133 on the 1600 x 1000 monitor.
snap() {
    call Take "$WORK/raw.png"; sleep 1
    magick "$WORK/raw.png" -crop 1022x766+289+133 +repage -strip -colors 256 "PNG8:$1"
}
demo() { typ $'clear; ./palette.sh\n'; typ $'ls -lgo\n'; typ $'cat notes.txt\n'; sleep 1; }

fresh; demo; snap "$OUT/main-dark.png"
click 1182 195; sleep 1; typ $'echo second tab\n'; click 1182 195; sleep 1; typ $'ls src docs\n'; sleep 1; snap "$OUT/tabs.png"
fresh; typ $'ls\n'; key 0x52 5; sleep 1; typ $'echo right pane\n'; key 0x44 5; sleep 1; typ $'echo bottom pane\n'; sleep 1; snap "$OUT/split.png"
fresh; click 1286 195; sleep 1; snap "$OUT/menu.png"
click 1087 411; sleep 1.5; snap "$OUT/about.png"
fresh; click 1234 195; sleep 1.5; snap "$OUT/settings.png"
click 1016 552; sleep 1; snap "$OUT/settings-paper.png"
click 1091 844; sleep 1; click 800 500; demo; snap "$OUT/main-paper.png"
pkill_mine lapin-ux-termin
rm -f "$CFG"/syntax_theme_* "$CFG"/color_scheme*
echo 'Light' >"$CFG/app_theme"
fresh; demo; snap "$OUT/main-light.png"
echo "Wrote the images to $OUT"
