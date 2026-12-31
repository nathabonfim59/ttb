#!/usr/bin/env bash
# Copy on select, with programs that have the mouse, clear the screen or print meanwhile.
# Needs sway, wl-clipboard and python3. Usage: scripts/sweep.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf"; echo '{"ui_style": "cells", "copy_on_select": true}' > "$dir/conf/config.json"
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
mouse() { { echo 'sleep 0.2'; printf '%s\n' "$@"; echo 'sleep 0.3'; } | timeout 20 python3 -I "$here/pointer.py" 1100 600; }
board() { timeout 3 wl-paste -n 2>&1; }
cd /tmp; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5; tab=$("$t" ls --json | grep -o '"active_tab":[0-9]*' | cut -d: -f2); p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
say() { "$t" send $p "$1" --enter; sleep "${2:-0.4}"; }
wipe() { "$t" send $p clear --enter; sleep 0.4; }
say "PS1='> '"; wipe; say 'echo word-one two'
# The pane begins at 238 pixels; its rows are 19 high.
mouse 'to 262 33' down up down up; check "a double click copies a word" "$(board)" "word-one"
# After two clicks a drag goes on by words, after three by rows; what the clicks took stays in.
wipe; say 'seq 3 | sed "s/$/ one two/"'; twice="down up down"; thrice="down up down up down"
sweep() { local n=$1 at=$2; shift 2; mouse "to $at" $n "$@" up; echo "[$(board)]"; }
check "a trembling hand keeps the word" "$(sweep "$twice" '271 33' 'to 273 34' 'to 276 34')" "[one]"
check "two clicks and a drag take words" "$(sweep "$twice" '271 33' 'to 290 33' 'to 309 33')" "[one two]"
check "and back past the first one too" "$(sweep "$twice" '309 33' 'to 290 33' 'to 271 33')" "[one two]"
check "three clicks and a drag down take rows" "$(sweep "$thrice" '290 33' 'to 280 40' 'to 262 52')" "[1 one two
2 one two]"
if [ -n "${2:-}" ]; then { echo 'sleep 0.2'; printf '%s\n' 'to 290 33' $thrice 'to 280 40' 'to 262 52' 'sleep 1' up; } | python3 -I "$here/pointer.py" 1100 600 & sleep 0.9; grim "$pics/rows.png"; wait $!; fi
check "and up" "$(sweep "$thrice" '271 71' 'to 280 60' 'to 300 52')" "[2 one two
3 one two]"
wl-copy "of another program"; mouse 'to 700 300' down up; check "a click that marks nothing leaves the clipboard alone" "$(board)" "of another program"
mouse 'to 262 33' down up down up; wl-copy "of another program"; mouse 'to 60 400' down up
check "nor is an old selection copied again by a click elsewhere" "$(board)" "of another program"
# What is marked here stays so when a program with the mouse starts; the program's copy must win.
mouse 'to 262 33' down up down up; "$t" send $p "python3 -I $here/sweep.py full" --enter; sleep 0.8
mouse 'to 262 14' down 'to 300 14' 'to 340 14' up; sleep 0.5; check "a program that has the mouse copies for itself" "$(board)" "from the agent"
echo '{"ui_style": "cells", "copy_on_select": true, "mouse_reporting": true}' > "$dir/conf/config.json"
"$t" send $p q; sleep 0.4; wipe; sleep 0.2
# Everything is cleared and printed again while the button is held.
say "python3 -I $here/sweep.py plain $dir/go" 0.9
grim "$pics/plain.png"; (sleep 1; rm "$dir/go") & mouse 'to 246 300' down 'to 280 300' 'to 345 300' 'sleep 1.4' up; wait $!
check "what was marked is copied though the program drew all of it again" "$(board)" "line 26 of i"
sleep 1.2; wipe; say 'echo stays-here' 0.3
# Something about the tabs changes while the button is held.
(sleep 0.9; "$t" tab rename "@$tab" other >/dev/null; "$t" tab new >/dev/null) & mouse 'to 242 33' down 'to 280 33' 'to 329 33' 'sleep 1.4' up; wait $!
check "nor does a change of the tabs lose it" "$(board)" "stays-here"
mouse 'to 60 14' down up
wipe; say 'seq 100 160' 0.5; grim "$pics/seq.png"
mouse 'to 242 200' down 'to 242 100' 'to 242 5' 'to 242 0' 'sleep 1' up; n=$(board | wc -l)
check "past the edge it scrolls" "$([ "$n" -gt 14 ] && echo more || echo "$n lines")" more
say "python3 -I $here/sweep.py osc" 0.8; check "a program here may copy" "$(board)" "by the sequence"
check "the window is still there" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
exit $bad
