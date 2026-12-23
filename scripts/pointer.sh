#!/usr/bin/env bash
# The window under a real pointer: grips, lines between panes, the sidebar and selecting.
# Needs sway and grim. Usage: scripts/pointer.sh bin/ttb59 [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf"; echo '{"ui_style": "cells", "copy_on_select": true}' > "$dir/conf/config.json"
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
# Tabs on top, the switcher and keys one after the other.
keys() { wtype -s 200 "$@"; }
front() { "$t" ls --json | grep -o '"active_tab":[0-9]*' | cut -d: -f2; }
echo '{"ui_style": "cells", "tab_bar_position": "top", "keybindings": {"NewTab": "ctrl-g n", "RenameTab": "ctrl-g ctrl-r"}}' > "$dir/conf/config.json"; sleep 1.6
one=$(front); keys -M ctrl g -m ctrl -s 100 n; sleep 0.4; two=$(front)
check "keys one after the other run an action" "$([ "$one" != "$two" ] && echo new)" new
keys -M ctrl g -m ctrl -s 100 n; sleep 0.4; three=$(front); q=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
"$t" send "$q" 'od -An -c' --enter; keys -M ctrl g -m ctrl x; keys -k Return; keys -M ctrl d -m ctrl; sleep 0.4
check "keys that lead nowhere reach the program" "$("$t" capture "$q")" '\a   x'
(sleep 0.75; grim "$pics/switcher.png") & shots=$!
keys -M ctrl -k Tab -s 200 -k Tab -s 600 -m ctrl; wait $shots; sleep 0.3
check "ctrl-tab walks the recent tabs, and letting go picks" "$(front)" "$one"
keys -M ctrl -k Tab -m ctrl; sleep 0.4; check "a short one goes back" "$(front)" "$three"
mouse 'to 40 14' down up; check "a click on the strip shows a tab" "$(front)" "$one"
echo '{"ui_style": "cells", "tab_group_shortcuts": true}' > "$dir/conf/config.json"; git init -q "$dir/repo"; "$t" send $p "cd $dir/repo; printf '\\033]7;file://localhost%s\\007\\033]0;in repo\\007' \"\$PWD\"" --enter; sleep 2
keys -M alt -M shift 2 -m shift -m alt; sleep 0.4; check "alt-shift-2 goes to the tab last used in the second group" "$(front)" "$three"
keys -M alt 1 -m alt; sleep 0.4; check "and alt-1 to the first tab of that group" "$(front)" "$two"
# The key that zooms a pane lets an open file fill the window, and docks it again.
echo '{"ui_style": "cells", "font_size": 9, "sidebar_collapsed": true}' > "$dir/conf/config.json"; echo in-file > "$dir/repo/f.txt"; "$t" "$dir/repo" >/dev/null 2>&1; sleep 2.4; f=$("$t" pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
wide() { "$t" pane ls --json | grep -o "\"pane\":$f,.*" | grep -o '"cols":[0-9]*' | head -1 | cut -d: -f2; }
"$t" send "%$f" 'clear; echo ./f.txt' --enter; sleep 0.5; was=$(wide)
keys -M ctrl -s 2000 -m ctrl & held=$!; sleep 0.4; mouse 'to 40 14' 'to 32 12' down up; wait $held; sleep 0.4; now=$(wide); grim "$pics/docked.png"
check "ctrl and a click open a file beside the terminal" "$([ "$now" -lt "$was" ] && echo narrower)" narrower
zoom() { keys -M ctrl -M shift -k Return -m shift -m ctrl; sleep 0.5; grim "$pics/$1.png"; }
zoom filled; zoom again
check "ctrl-shift-enter lets it fill the window" "$(cmp -s "$pics/docked.png" "$pics/filled.png" || echo other)" other
check "and docks it again" "$(cmp -s "$pics/docked.png" "$pics/again.png" && echo same)" same
keys -k Escape; sleep 0.3
check "the window is still there" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
# The agents' inbox, with a stand-in that asks and has no hooks.
printf '#!%s\nimport time\nprint("\\033[2J\\033[HRun the tests?\\n❯ 1. Yes\\n  2. No", flush=True)\ntime.sleep(60)\n' "$(command -v python3)" > "$dir/aider"; chmod +x "$dir/aider"
"$t" send $p --key C-c; "$t" send $p "$dir/aider" --enter; "$t" wait $p --until waiting --timeout 5 >/dev/null; "$t" send "$q" --key C-c; "$t" send "$q" "$dir/aider" --enter; "$t" wait "$q" --until waiting --timeout 5 >/dev/null; sleep 0.4
size() { "$t" pane ls --json | grep -o "\"pane\":${1#%},.*" | grep -o '"cols":[0-9]*' | head -1; }
was=$(size $p); keys -M ctrl -M shift y -m shift -m ctrl; sleep 0.6; grim "$pics/inbox.png"
check "a key opens the inbox with an agent's terminal" "$([ "$(size $p)" != "$was" ] && echo laid)" laid
keys -M ctrl -M alt -M shift y -m shift -m alt -m ctrl; sleep 0.4; grim "$pics/board.png"
exit $bad
