#!/usr/bin/env bash
# The thumbs of lists in the window: one shows while a list is scrolled, is a narrow strip, and leaves nothing
# behind when it goes. Needs Xvfb, openbox, xdotool and imagemagick. Usage: scripts/thumbs.sh bin/ttb [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}; mkdir -p "$dir/conf" "$pics"; pics=$(realpath "$pics")
unset WAYLAND_DISPLAY TTB_PANE TTB_WS
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" HOME="$dir" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
x= wm= win=
trap '"$t" server stop >/dev/null 2>&1; kill $win $wm $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
echo '{"cursor_blink": false, "right_panel_visible": true, "right_panel_tab": "files", "smooth_scroll": false}' > "$dir/conf/config.json"
mkdir "$dir/shop"; cd "$dir/shop"; for i in $(seq 100 180); do echo "$i" > "file-$i.txt"; done
for i in $(seq 200); do echo "Paragraph $i of a long page."; echo; done > long.md
Xvfb -displayfd 3 -screen 0 1300x700x24 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 100); do [ -s "$dir/number" ] && break; sleep 0.1; done; [ -s "$dir/number" ] || { echo "FAIL no X server"; exit 1; }
export DISPLAY=:$(cat "$dir/number"); openbox >"$dir/wm.log" 2>&1 & wm=$!; sleep 0.5
"$t" window >"$dir/win.log" 2>&1 & win=$!
id=; for _ in $(seq 50); do id=$(xdotool search --class ttb 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done
[ -n "$id" ] || { echo "FAIL no window: $(cat "$dir/win.log")"; exit 1; }
xdotool windowsize --sync "$id" 1280 660; sleep 1
for i in $(seq 22); do "$t" tab new --cwd "$dir/shop" >/dev/null 2>&1; done; sleep 1.2
shot() { import -window "$id" "$pics/$1.png"; }
# How many pixels of two pictures differ, and in how wide a strip: "none" or "WxH".
strip() { convert "$pics/$1.png" "$pics/$2.png" -compose difference -composite -colorspace gray -threshold 0 -format '%[fx:mean==0?0:1] %@' info: 2>/dev/null | awk '{print $1 == 0 ? "none" : $2}'; }
wheel() { xdotool click --repeat "$2" --delay 8 "$1"; }
# look NAME X Y THERE BACK N: from the end that BACK turns to (4 is up, 5 down), looks at what shows after N turns
# and once it is gone; back at that end all has to be as it was.
look() {
    xdotool mousemove --window "$id" "$2" "$3"; wheel "$5" 40; sleep 1.7; shot "$1-start"
    wheel "$4" "$6"; sleep 0.3; shot "$1-moves"; sleep 1.5; shot "$1-rests"
    local s; s=$(strip "$1-moves" "$1-rests"); check "$1: a narrow thumb shows ($s)" "$(echo "$s" | tr '+' x | awk -Fx '{print ($1 > 1 && $1 < 9 && $2 > 20 && $2 < 600) ? "narrow" : "no"}')" narrow
    wheel "$5" 40; sleep 1.7; shot "$1-again"; check "$1: and nothing stays of it" "$(strip "$1-start" "$1-again")" none
}
# The last tab is in front, so its list is at the end.
look sidebar 100 300 4 5 2
look files 1100 300 5 4 4
# Two at once: the panel is painted again beside the thumb of the sidebar, which stays whole.
part() { convert "$pics/$1.png" -crop 8x590+205+0 +repage "$pics/$1-part.png"; }
xdotool mousemove --window "$id" 100 300; wheel 4 40; sleep 1.7; wheel 5 1; sleep 0.25; shot both-one; xdotool mousemove --window "$id" 1100 300; wheel 5 2; sleep 0.25; shot both-two; part both-one; part both-two
sleep 1.6; shot both-none; part both-none
check "two at once: there is one beside the sidebar" "$([ "$(strip both-one-part both-none-part)" != none ] && echo shows)" shows; check "two at once: it stays whole" "$(strip both-one-part both-two-part)" none
# A page: the last file, as it reads.
wheel 5 40; sleep 1.6; xdotool mousemove --window "$id" 1040 587 click 1; sleep 1; xdotool key ctrl+o; sleep 1
look page 700 300 5 4 12
xdotool key ctrl+shift+p; sleep 0.6; xdotool mousemove --window "$id" 417 112 click 1; sleep 0.4
look box 640 300 5 4 26
exit $bad
