#!/usr/bin/env bash
# Ligatures, a font of its own around the terminals, and scrolling by less than a row, in the window.
# Needs sway, grim and Fira Code. Usage: scripts/fonts.sh bin/ttb59 [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf"; conf() { echo "{\"ui_style\": \"cells\", \"cursor_blink\": false, \"smooth_scroll\": true, \"font_family\": \"Fira Code\"$1}" > "$dir/conf/config.json"; }; conf ""
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
mouse() { { echo 'sleep 0.3'; printf '%s\n' "$@"; echo 'sleep 0.3'; } | timeout 20 python3 -I "$here/pointer.py" 1100 600; }
# A part of the screen as a sum, to see whether two are the same.
part() { grim -g "$1" -t ppm - | sha1sum | cut -c1-12; }
size() { "$t" pane ls --json | grep -o '"rows":[0-9]*\|"cols":[0-9]*' | cut -d: -f2 | paste -d' ' - - | sort -u | tr '\n' ' '; }
same() { [ "$1" == "$2" ] && echo same || echo different; }
cd "$dir"; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
line() { "$t" send $p "clear; printf 'abcdef\\n-> != => ===\\n'" --enter; sleep 0.5; }
line; grim "$pics/plain.png"; letters=$(part "238,6 100x18"); arrows=$(part "238,24 200x19"); was=$(size)
conf ', "font_ligatures": true'; sleep 2.4; line; grim "$pics/ligatures.png"
check "letters stay as they are" "$(same "$letters" "$(part "238,6 100x18")")" same
check "arrows become one" "$(same "$arrows" "$(part "238,24 200x19")")" different
conf ', "font_features": {"zero": 1, "calt": 0}'; sleep 2.4; line; check "a feature can be turned off" "$(same "$arrows" "$(part "238,24 200x19")")" same
# Everything around the terminals bigger than they are.
conf ', "ui_font_size": 22, "ui_font_family": "DejaVu Sans Mono"'; sleep 2.4; line; grim "$pics/around.png"
check "the terminal has other room" "$(same "$was" "$(size)")" different
"$t" send $p "clear; stty size" --enter; sleep 0.5; check "and the program knows" "$("$t" capture $p)" "$(size | sed 's/ $//')"
"$t" split $p --h >/dev/null; sleep 0.6; q=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); "$t" send $p "clear; echo word-one two" --enter; sleep 0.5
grim "$pics/split.png"; mouse 'to 400 14' down up; sleep 0.3
front() { "$t" ls --json | grep -o '"active":[0-9]*' | cut -d: -f2; }
was=$(part "344,6 368x500"); wtype -s 200 -M ctrl -M shift -k p -m shift -m ctrl; sleep 0.6; grim "$pics/over.png"; over=$(part "344,6 368x500"); wtype -s 200 -k Escape; sleep 0.5; grim "$pics/after.png"
check "the palette goes over the terminals" "$(same "$was" "$over")" different
check "and leaves nothing behind" "$(same "$was" "$(part "344,6 368x500")")" same
# The first pane is from 344 to 713 pixels, in rows of 19.
mouse "to 348 14" down up down up; grim "$pics/picked.png"; check "the pointer finds the terminal's own cells" "$("$t" pane ls --json | grep -c .) $(wtype -s 200 -M ctrl -M shift -k c -m shift -m ctrl; sleep 0.3; timeout 3 wl-paste -n 2>&1)" "word-one"
mouse 'to 717 300' down 'to 600 300' 'to 500 300' up; check "and the line between them" "$(size | tr ' ' '\n' | sort -n | head -1)" 1
"$t" send "$q" exit --enter; sleep 0.6
# Scrolling.
conf ""; sleep 2.4; "$t" send $p "clear; seq 200" --enter; sleep 0.6; end=$(part "238,6 300x500")
mouse 'to 500 300' 'slide -7'; mid=$(part "238,6 300x500"); grim "$pics/slid.png"; check "a finger moves it by less than a row" "$(same "$end" "$mid")" different
mouse 'slide 7'; sleep 1.6; check "and back to where it was" "$(same "$end" "$(part "238,6 300x500")")" same
mouse 'wheel -1'; sleep 0.5; up=$(part "238,6 300x500"); check "a notch of a wheel" "$(same "$end" "$up")" different
mouse 'wheel -1' 'wheel 1'; sleep 0.5; check "glides to whole rows" "$(same "$up" "$(part "238,6 300x500")")" same
mouse 'to 500 9' 'slide -7' 'to 501 9' 'slide -3' 'to 500 9'; check "also from the very first row" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
mouse 'to 500 300' 'slide 900'; sleep 1.6; check "down to the end" "$(same "$end" "$(part "238,6 300x500")")" same
check "the window is still there" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
exit $bad
