#!/usr/bin/env bash
# Files dragged in and out of the window, to and from a GTK program, on an X server and on a Wayland
# compositor, side by side. Needs Xvfb, openbox, xdotool, sway, python3-gi and GTK 3. Usage: scripts/carry.sh bin/ttb59 [x11|wayland]
set -uo pipefail
if [ $# = 1 ]; then
    out=$(mktemp); trap 'rm -f "$out"' EXIT; "$0" "$1" wayland >"$out" 2>&1 & "$0" "$1" x11; a=$?; wait $!; b=$?; cat "$out"; exit $((a + b))
fi
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"
unset WAYLAND_DISPLAY DISPLAY TTB59_PANE TTB59_WS
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" HOME="$dir" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none" GTK_A11Y=none NO_AT_BRIDGE=1
x= wm= win= other= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $other $wm $x $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
mkdir -p "$dir/conf" "$dir/w/sub" "$dir/from"; echo '{"ui_style": "cells"}' > "$dir/conf/config.json"; echo inside > "$dir/w/sub/in.txt"; echo here > "$dir/w/b c.txt"; echo new > "$dir/from/it's.txt"; chmod 750 "$dir/from/it's.txt"
start() { python3 -I "$here/carry.py" "$dir/from/it's.txt" "$dir/got" >"$dir/other.log" 2>&1 & other=$!; for _ in $(seq 200); do grep -q ready "$dir/other.log" && break; sleep 0.1; done; sleep 0.4; }
pane() { echo %$("$t" pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); }
# Runs the same things on both; the other program is at the left, 300 wide, and ours next to it.
things() {
    drag 150 450 700 300; sleep 0.7; check "$1: a file dropped on a terminal is its path" "$("$t" capture $p)" "from/it'\\''s.txt'"
    "$t" send $p --key C-u
    # The Files tab: the folder is the first row, two rows below the tabs.
    keys; sleep 0.7; drag 150 450 1020 47; sleep 1; check "$1: on a folder it is copied" "$(stat -c %a "$dir/w/sub/it's.txt" 2>&1; ls -A "$dir/w/sub" | tr '\n' ' ')" "750
in.txt it's.txt "
    drag 150 450 1020 400; sleep 0.8; check "$1: below the files it goes to the top" "$(ls -A "$dir/w" | tr '\n' ' ')" "it's.txt"
    rm -f "$dir/got"; drag 1020 65 150 150; sleep 0.9; check "$1: a file is dragged out" "$(cat "$dir/got" 2>&1)" "file://$dir/w/b%20c.txt"
}
if [ "$2" = x11 ]; then
Xvfb -displayfd 3 -screen 0 1300x700x24 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 200); do [ -s "$dir/number" ] && break; sleep 0.1; done; export DISPLAY=:$(cat "$dir/number")
openbox >/dev/null 2>&1 & wm=$!; sleep 0.4; export GDK_BACKEND=x11; start
kill -0 $other 2>/dev/null || { echo "FAIL the other program: $(cat "$dir/other.log")"; exit 1; }
o=$(xdotool search --name '^other$' | tail -1)
"$t" new "$dir/w" --name w >/dev/null; p=$(pane); "$t" window w >"$dir/win.log" 2>&1 & win=$!
for _ in $(seq 200); do id=$(xdotool search --class ttb59 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done
xdotool windowsize --sync "$id" 980 620; xdotool windowmove "$id" 310 30; xdotool windowmove "$o" 0 30; xdotool windowsize "$o" 300 600; sleep 0.8
# xdotool counts the frame twice.
corner() { xwininfo -id "$1" | awk '/Absolute/ { printf "%s ", $NF }'; }
read -r WX WY < <(corner "$id"; echo); read -r OX OY < <(corner "$o"; echo)
# In pixels from the corner of the window each point is in.
at() { if [ "$1" -lt 305 ]; then echo $((OX + $1)) $((OY + $2)); else echo $((WX + $1 - 310)) $((WY + $2)); fi; }
drag() { xdotool mousemove $(at $1 $2) sleep 0.1 mousedown 1; local a=($(at $1 $2)) b=($(at $3 $4)); for i in 1 2 3 4 5 6 7 8 9 10; do xdotool mousemove $((a[0] + (b[0] - a[0]) * i / 10)) $((a[1] + (b[1] - a[1]) * i / 10)); sleep 0.04; done; sleep 0.2; xdotool mousemove_relative 1 1; sleep 0.15; xdotool mouseup 1; }
keys() { xdotool windowactivate --sync "$id" key ctrl+shift+e; }
things x11
drag 150 450 1020 400; sleep 0.7; xdotool windowactivate --sync "$id"; xdotool type --delay 20 'keep'; xdotool key Return; sleep 0.8; check "a taken name can be kept beside" "$(ls -A "$dir/w" | tr '\n' ' ')" "it's (2).txt"
printf new2 > "$dir/from/it's.txt"; drag 150 450 1020 400; sleep 0.7; xdotool windowactivate --sync "$id"; xdotool type --delay 20 'replace'; xdotool key Return; sleep 0.8; check "or replaced" "$(cat "$dir/w/it's.txt") $(ls -A "$dir/w" | grep -c ttb59)" "new2 0"
drag 1020 47 700 300; sleep 0.6; check "a folder dragged to our own terminal" "$("$t" capture $p)" "$dir/w/sub"
mkdir "$dir/from/dir"; echo deep > "$dir/from/dir/x"; kill $other; python3 -I "$here/carry.py" "$dir/from/dir" "$dir/got" >"$dir/other.log" 2>&1 & other=$!; sleep 1.5; o=$(xdotool search --name '^other$' | tail -1); xdotool windowmove "$o" 0 30; xdotool windowsize "$o" 300 600; sleep 0.4; read -r OX OY < <(corner "$o"; echo)
drag 150 450 1020 400; sleep 0.8; check "a folder comes in whole" "$(cat "$dir/w/dir/x" 2>&1)" deep
drag 150 450 340 300; sleep 0.8; check "on the sidebar a folder becomes a group" "$("$t" ls --json; "$t" group ls 2>/dev/null)" "$dir/from/dir"
kill $other $win; wait $other $win 2>/dev/null; echo new3 > "$dir/from/it's.txt"; start; o=$(xdotool search --name '^other$' | tail -1)
# The same on another machine, for which a stand-in ssh is enough.
mkdir -m 700 "$dir/far" "$dir/bin"; mkdir "$dir/there"; echo faraway > "$dir/there/z.txt"
printf '#!/bin/sh\n[ "$1" = -G ] && exit; for a; do c=$a; done; case $c in *bridge*) exec env -u TTB59_MACHINE TTB59_SOCKET=%s/far/s.sock %s server bridge;; esac; exit 1\n' "$dir" "$t" > "$dir/bin/ssh"; chmod +x "$dir/bin/ssh"
TTB59_SOCKET="$dir/far/s.sock" "$t" new "$dir/there" --name f >/dev/null; PATH="$dir/bin:$PATH" TTB59_MACHINE=box "$t" window f >"$dir/win.log" 2>&1 & win=$!; sleep 1.8
id=$(xdotool search --class ttb59 | tail -1); xdotool windowsize --sync "$id" 980 620; xdotool windowmove "$id" 310 30; xdotool windowmove "$o" 0 30; xdotool windowsize "$o" 300 600; sleep 0.8; read -r WX WY < <(corner "$id"; echo); read -r OX OY < <(corner "$o"; echo)
keys; sleep 0.8; drag 150 450 1020 400; sleep 1; check "a file dropped into a far folder" "$(cat "$dir/there/it's.txt" 2>&1)" new3
rm -f "$dir/got"; drag 1020 65 150 150; sleep 1.2; g=$(sed 's|^file://||' "$dir/got" 2>&1); check "and one dragged from there" "$g $(cat "$g" 2>&1)" "z.txt faraway"
# The window first: while it runs it would start that server again.
kill $win 2>/dev/null; wait $win 2>/dev/null; TTB59_SOCKET="$dir/far/s.sock" "$t" server stop >/dev/null 2>&1
cat "$dir/win.log"; exit $bad
fi
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 GDK_BACKEND=wayland
printf 'output HEADLESS-1 resolution 1300x620\ndefault_border none\nworkspace_layout default\nfor_window [title="other"] floating enable, resize set 300 600, move position 0 0\nfor_window [title="ttb59"] floating enable, resize set 980 600, move position 310 0\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 200); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done; export WAYLAND_DISPLAY=$s
start; "$t" new "$dir/w" --name w >/dev/null; p=$(pane); "$t" window w >"$dir/win.log" 2>&1 & win=$!; sleep 1.8
drag() { { echo "sleep 0.2"; echo "to $1 $2"; echo down; for i in 1 2 3 4 5 6 7 8; do echo "to $(($1 + ($3 - $1) * i / 8)) $(($2 + ($4 - $2) * i / 8))"; done; echo "to $(($3 + 1)) $(($4 + 1))"; echo "sleep 0.2"; echo up; echo "sleep 0.2"; } | timeout 20 python3 -I "$here/pointer.py" 1300 620; }
keys() { wtype -s 200 -M ctrl -M shift e -m shift -m ctrl; }
things wayland; cat "$dir/win.log"
exit $bad
