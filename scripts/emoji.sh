#!/usr/bin/env bash
# Emoji in the window: in color, joined, and whole again when copied.
# Needs sway, grim and a font with colors. Usage: scripts/emoji.sh bin/ttb59 [picture.png]
set -uo pipefail
t=$(realpath "$1"); pic=${2:-}; dir=$(mktemp -d); chmod 700 "$dir"
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf"; echo '{"cursor_blink": false, "font_size": 26}' > "$dir/conf/config.json"
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
# How many pixels to the right of the side bar are neither gray nor bluish like the theme.
vivid() { grim -t ppm "$dir/a.ppm"; python3 -I -c 'import sys
d = open(sys.argv[1], "rb").read(); h = len(d) - 1100 * 600 * 3; n = 0
for y in range(100):
    for x in range(480, 1100):
        r, g, b = d[h + (y * 1100 + x) * 3:][:3]
        n += max(r, g) > b + 60
print("many" if n > int(sys.argv[2]) else "few %d" % n)' "$dir/a.ppm" "$1"; }
cd "$dir"; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
printf 'plain \xe2\x9d\xa4 text\n' > plain; printf '|😀|👨‍👩‍👧‍👦|👍🏽|🇧🇷|🏴󠁧󠁢󠁳󠁣󠁴󠁿|❤️|1️⃣|👩🏽‍❤️‍💋‍👨🏽|é̂|\n' > all
"$t" send $p "PS1='> '; clear; cat plain" --enter; sleep 0.8; check "a sign without color stays so" "$(vivid 40)" few
"$t" send $p "clear; cat all" --enter; sleep 1.5; check "emoji are in color" "$(vivid 1500)" many; [ -n "$pic" ] && grim "$pic"
check "and copied whole" "$("$t" capture $p)" "$(cat all)"
# A new window gets them from the server.
kill $win; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5; check "also after coming back" "$(vivid 1500)" many
check "the window is still there" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
exit $bad
