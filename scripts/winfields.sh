#!/usr/bin/env bash
# The fields of the window on an X server: keys, the clipboard, and the pointer between letters that
# are as wide as they are. Needs what scripts/x11.sh needs. Usage: scripts/winfields.sh bin/ttb [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}; mkdir -p "$dir/conf" "$pics"
unset WAYLAND_DISPLAY TTB_PANE TTB_WS
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" HOME="$dir" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
x= wm= win= own=
trap '"$t" server stop >/dev/null 2>&1; kill $win $own $wm $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
key=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')
# The server picks a free number and says which; it lets in only who has the key.
export XAUTHORITY="$dir/auth"; touch "$XAUTHORITY"; xauth -q add :99 . "$key" 2>/dev/null
Xvfb -displayfd 3 -screen 0 1100x700x24 -auth "$XAUTHORITY" 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; [ -s "$dir/number" ] || { echo "FAIL no X server: $(cat "$dir/x.log" 2>/dev/null)"; exit 1; }
n=$(cat "$dir/number"); export DISPLAY=:$n
xauth -q add ":$n" . "$key"
openbox >"$dir/wm.log" 2>&1 & wm=$!; sleep 0.5
cd "$dir"; "$t" window >"$dir/win.log" 2>&1 & win=$!
id=; for _ in $(seq 50); do id=$(xdotool search --class ttb 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done
[ -n "$id" ] || { echo "FAIL no window: $(cat "$dir/win.log")"; exit 1; }; echo "ok   a window opens"
sleep 0.8; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
screen() { "$t" capture $p; }
for _ in $(seq 150); do [[ "$(screen)" == *'$'* && "$(xdotool getwindowfocus 2>/dev/null)" == "$id" ]] && break; sleep 0.1; done
xdotool windowsize --sync "$id" 1000 600; sleep 0.8; for _ in $(seq 100); do [ "$(xdotool getwindowfocus 2>/dev/null)" = "$id" ] && break; sleep 0.1; done
palette() { xdotool key ctrl+shift+p; sleep 0.4; xdotool type --delay 15 "$1"; sleep 0.5; xdotool key Return; sleep 0.6; }
rename() { palette 'rename tab'; xdotool key ctrl+a; xdotool type --delay 15 "$1"; sleep 0.3; }
rename 'left middle right'; import -window "$id" "$pics/field.png"; xdotool key --delay 40 ctrl+Left ctrl+BackSpace; xdotool type 'very '; xdotool key Return; sleep 0.5; check "words in a field of the window" "$("$t" tab ls --json)" '"name":"left very right"'
rename 'copy this'; xdotool key --delay 40 ctrl+shift+Left ctrl+c End; xdotool type ' and '; sleep 0.3; xdotool key ctrl+v; sleep 0.4; xdotool key Return; sleep 0.5; check "copied and pasted in it" "$("$t" tab ls --json)" '"name":"copy this and this"'
rename 'iiii mmmm'; xdotool key ctrl+shift+Left; sleep 0.3; import -window "$id" "$pics/field-picked.png"
# Between the second and the third m, which are wider than their cells; then twice on the word, and pulled over it.
xdotool mousemove --window "$id" 246 70 click 1; sleep 0.3; xdotool type X; xdotool key Return; sleep 0.5; check "a click puts the cursor between two letters" "$("$t" tab ls --json)" '"name":"iiii mmXmm"'
rename 'iiii mmmm'; xdotool mousemove --window "$id" 246 70 click --repeat 2 --delay 60 1; sleep 0.3; xdotool type 'word'; xdotool key Return; sleep 0.5; check "two clicks pick a word" "$("$t" tab ls --json)" '"name":"iiii word"'
rename 'iiii mmmm'; xdotool mousemove --window "$id" 272 70 mousedown 1; for to in 260 240 219; do xdotool mousemove --window "$id" $to 70; sleep 0.06; done; xdotool mouseup 1; sleep 0.2; xdotool type 'end'; xdotool key Return; sleep 0.5; check "pulling over letters picks them" "$("$t" tab ls --json)" '"name":"iiii end"'
rename 'iiii mmmm'; xdotool mousemove --window "$id" 246 70; sleep 0.2
xdotool click 1; sleep 0.08; xdotool mousedown 1; for to in 244 230 200; do xdotool mousemove --window "$id" $to 70; sleep 0.06; done; import -window "$id" "$pics/pulled.png"; xdotool mouseup 1; sleep 0.2; xdotool type 'both'; xdotool key Return; sleep 0.5; check "two clicks and a drag take words" "$("$t" tab ls --json)" '"name":"both"'
check "nothing went wrong" "$(kill -0 $win 2>/dev/null && echo up; cat "$dir/win.log")" up
exit $bad
