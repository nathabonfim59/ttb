#!/usr/bin/env bash
# The window under a real pointer: grips, lines between panes, the sidebar and selecting.
# Needs sway and grim. Usage: scripts/pointer.sh bin/ttb59 [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf"; echo '{"copy_on_select": true}' > "$dir/conf/config.json"
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
# Moves and presses, one after the other; the pause lets the window find the pointer first.
mouse() { { echo 'sleep 0.3'; printf '%s\n' "$@"; echo 'sleep 0.3'; } | timeout 20 python3 -I "$here/pointer.py" 1100 600; }
sizes() { "$t" pane ls --json | grep -o '"pane":[0-9]*\|"rows":[0-9]*\|"cols":[0-9]*' | cut -d: -f2 | paste -d' ' - - - | sort -n | awk '{printf "%s%sx%s", (NR > 1 ? " " : ""), $2, $3}'; }
cd /tmp; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
"$t" split $p --h >/dev/null; "$t" send $p 'echo word-one two' --enter; sleep 0.5
check "two panes" "$(sizes)" "31x47 31x46"
# The first pane is from 238 to 661 pixels, the second from 670.
(sleep 0.9; grim "$pics/grip.png"; sleep 0.6; grim "$pics/landing.png") & shots=$!
mouse 'to 870 100' 'to 878 14' 'sleep 0.5' down 'to 700 300' 'to 450 500' 'sleep 0.6' up; wait $shots
check "a pane is dragged by its grip" "$(sizes)" "15x94 15x94"
mouse 'to 500 285' down 'to 500 200' 'to 500 150' up
check "so is the line between panes" "$(sizes | tr ' ' '\n' | sort -n | head -1)" "8x94"
"$t" send $p --key C-l; "$t" send $p 'echo word-one two' --enter; sleep 0.3
mouse 'to 262 33' down up down up
check "a double click takes a word" "$(timeout 3 wl-paste -n 2>&1)" "word-one"
exit $bad
