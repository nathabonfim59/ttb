#!/usr/bin/env bash
# Files dragged in and out of the window, to and from a GTK program, on an X server and on a Wayland
# compositor, side by side. Needs Xvfb, openbox, xdotool, sway, python3-gi and GTK 3. Usage: scripts/carry.sh bin/ttb [x11|wayland]
set -uo pipefail
if [ $# = 1 ]; then
    out=$(mktemp); trap 'rm -f "$out"' EXIT; "$0" "$1" wayland >"$out" 2>&1 & "$0" "$1" x11; a=$?; wait $!; b=$?; cat "$out"; exit $((a + b))
fi
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"
unset WAYLAND_DISPLAY DISPLAY TTB_PANE TTB_WS
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" HOME="$dir" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none" GTK_A11Y=none NO_AT_BRIDGE=1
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
    drag 1020 65 700 300; sleep 0.6; check "$1: dragged to our own terminal it is its path" "$("$t" capture $p)" "'$dir/w/b c.txt'"
    "$t" send $p --key C-u
}
if [ "$2" = x11 ]; then
Xvfb -displayfd 3 -screen 0 1300x700x24 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 200); do [ -s "$dir/number" ] && break; sleep 0.1; done; export DISPLAY=:$(cat "$dir/number")
openbox >/dev/null 2>&1 & wm=$!; sleep 0.4; export GDK_BACKEND=x11; start
kill -0 $other 2>/dev/null || { echo "FAIL the other program: $(cat "$dir/other.log")"; exit 1; }
o=$(xdotool search --name '^other$' | tail -1)
"$t" new "$dir/w" --name w >/dev/null; p=$(pane); "$t" window w >"$dir/win.log" 2>&1 & win=$!
for _ in $(seq 200); do id=$(xdotool search --class ttb 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done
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
printf new2 > "$dir/from/it's.txt"; drag 150 450 1020 400; sleep 0.7; xdotool windowactivate --sync "$id"; xdotool type --delay 20 'replace'; xdotool key Return; sleep 0.8; check "or replaced" "$(cat "$dir/w/it's.txt") $(ls -A "$dir/w" | grep -c ttb)" "new2 0"
drag 1020 47 700 300; sleep 0.6; check "a folder dragged to our own terminal" "$("$t" capture $p)" "$dir/w/sub"
mkdir "$dir/from/dir"; echo deep > "$dir/from/dir/x"; kill $other; python3 -I "$here/carry.py" "$dir/from/dir" "$dir/got" >"$dir/other.log" 2>&1 & other=$!; sleep 1.5; o=$(xdotool search --name '^other$' | tail -1); xdotool windowmove "$o" 0 30; xdotool windowsize "$o" 300 600; sleep 0.4; read -r OX OY < <(corner "$o"; echo)
drag 150 450 1020 400; sleep 0.8; check "a folder comes in whole" "$(cat "$dir/w/dir/x" 2>&1)" deep
drag 150 450 340 300; sleep 0.8; check "on the sidebar a folder becomes a group" "$("$t" ls --json; "$t" group ls 2>/dev/null)" "$dir/from/dir"
kill $other $win; wait $other $win 2>/dev/null; echo new3 > "$dir/from/it's.txt"; start; o=$(xdotool search --name '^other$' | tail -1)
# The same on another machine, for which a stand-in ssh is enough.
mkdir -p -m 700 "$dir/far" "$dir/bin"; mkdir -p "$dir/there/big" "$dir/farhome" "$dir/third"; echo faraway > "$dir/there/z.txt"; head -c 14000000 /dev/urandom > "$dir/there/big/x"
# box is where the workspace is; box.test is reached from a pane there, and keeps what is typed.
cat > "$dir/bin/ssh" <<S
#!/bin/bash
[ "\$1" = -G ] && exit
h=$dir/farhome; case "\$*" in *" box "*) ;; *box.test*) h=$dir/third;; esac
case "\${@: -1}" in
    *bridge*) exec env -u TTB_MACHINE TTB_SOCKET=$dir/far/s.sock $t server bridge;;
    sftp) cd "\$h" && HOME=\$h exec /usr/lib/openssh/sftp-server;;
    "sh -c"*) cd "\$h" && HOME=\$h exec sh -c "\${@: -1}";;
    *box.test) exec -a ssh python3 -c 'import sys; open("$dir/over", "w").write(sys.stdin.readline())' me@box.test;;
esac
exit 1
S
chmod +x "$dir/bin/ssh"; far() { TTB_SOCKET="$dir/far/s.sock" "$t" "$@"; }
PATH="$dir/bin:$PATH" TTB_SOCKET="$dir/far/s.sock" "$t" new "$dir/there" --name f >/dev/null; q=%$(far pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); PATH="$dir/bin:$PATH" TTB_MACHINE=box "$t" window f >"$dir/win.log" 2>&1 & win=$!; sleep 1.8
id=$(xdotool search --class ttb | tail -1); xdotool windowsize --sync "$id" 980 620; xdotool windowmove "$id" 310 30; xdotool windowmove "$o" 0 30; xdotool windowsize "$o" 300 600; sleep 0.8; read -r WX WY < <(corner "$id"; echo); read -r OX OY < <(corner "$o"; echo)
keys; sleep 0.8; drag 150 450 1020 400; sleep 1; check "a file dropped into a far folder" "$(cat "$dir/there/it's.txt" 2>&1)" new3
rm -f "$dir/got"; drag 1020 83 150 150; sleep 0.8; check "one from there isn't fetched by dragging it" "$(ls "$dir/got" "$dir"/ttb-drag.* 2>&1 | grep -vc 'No such')" 0
before=$(ls "$dir/there"); drag 1020 83 1020 -20; sleep 0.8; check "nor goes anywhere when let go outside" "$(ls "$dir/there")" "$before"
drag 1020 83 700 300; sleep 0.8; check "on the terminal it is its path" "$(far capture $q)" "$dir/there/z.txt"; check "still without a copy" "$(ls -d "$dir"/ttb-drag.* 2>&1)" "No such"; far send $q --key C-u
echo '{"ui_style": "cells", "files_drag_downloads": true}' > "$dir/conf/config.json"; sleep 1.5
drag 1020 83 150 150; sleep 1.2; g=$(sed 's|^file://||' "$dir/got" 2>&1); check "with the setting it is" "$g $(cat "$g" 2>&1)" "z.txt faraway"
drag 1020 83 700 300; sleep 1.2; check "and still its own path on the terminal" "$(far capture $q)" "$dir/there/z.txt"; far send $q --key C-u
drag 1020 47 700 300; sleep 1.2; check "a folder too large to fetch as well" "$(far capture $q)" "$dir/there/big"; far send $q --key C-u
drag 150 450 700 300; for _ in $(seq 40); do s=$(far capture $q | tr -d '\n'); [[ "$s" == *pasted/* ]] && break; sleep 0.2; done
check "a file of this computer is taken there" "$s" "$dir/farhome/.cache/ttb/pasted/"; check "whole" "$(cat "$dir"/farhome/.cache/ttb/pasted/*/"it's.txt" 2>&1)" new3; far send $q --key C-u
far send $q 'ssh me@box.test' --enter; sleep 1; drag 150 450 700 300; for _ in $(seq 40); do far capture $q | tr -d '\n' | grep -q third/.cache && break; sleep 0.2; done; far send $q '' --enter; sleep 0.5
check "and on to where the pane is in ssh" "$(cat "$dir/over" 2>&1)" "$dir/third/.cache/ttb/pasted/"; check "whole too" "$(cat "$dir"/third/.cache/ttb/pasted/*/"it's.txt" 2>&1)" new3
# The window first: while it runs it would start that server again.
kill $win 2>/dev/null; wait $win 2>/dev/null; TTB_SOCKET="$dir/far/s.sock" "$t" server stop >/dev/null 2>&1
cat "$dir/win.log"; exit $bad
fi
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 GDK_BACKEND=wayland
printf 'output HEADLESS-1 resolution 1300x620\ndefault_border none\nworkspace_layout default\nfor_window [title="other"] floating enable, resize set 300 600, move position 0 0\nfor_window [title="ttb"] floating enable, resize set 980 600, move position 310 0\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 200); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done; export WAYLAND_DISPLAY=$s
start; "$t" new "$dir/w" --name w >/dev/null; p=$(pane); "$t" window w >"$dir/win.log" 2>&1 & win=$!; sleep 1.8
drag() { { echo "sleep 0.2"; echo "to $1 $2"; echo down; for i in 1 2 3 4 5 6 7 8; do echo "to $(($1 + ($3 - $1) * i / 8)) $(($2 + ($4 - $2) * i / 8))"; done; echo "to $(($3 + 1)) $(($4 + 1))"; echo "sleep 0.2"; echo up; echo "sleep 0.2"; } | timeout 20 python3 -I "$here/pointer.py" 1300 620; }
keys() { wtype -s 200 -M ctrl -M shift e -m shift -m ctrl; }
things wayland; cat "$dir/win.log"
exit $bad
