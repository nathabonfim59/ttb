#!/usr/bin/env bash
# Themes in the window: gradients, pictures, files of iTerm2 and the color editor.
# Needs sway, grim and wtype. Usage: scripts/themes.sh bin/ttb59 [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
mkdir -p "$dir/conf/themes"; echo '{"ui_style": "cells"}' > "$dir/conf/config.json"
python3 -I - "$dir" <<'P'
import struct, sys, zlib
d = sys.argv[1]; w, h = 40, 30
raw = b"".join(b"\0" + (b"\xff\0\0" * 20 + b"\0\xff\0" * 20) for _ in range(h))
part = lambda k, b: struct.pack(">I", len(b)) + k + b + struct.pack(">I", zlib.crc32(k + b))
open(d + "/wall.png", "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress(raw)) + part(b"IEND", b""))
ansi = 'ansi:\n  normal: [%s]\n  bright: [%s]\n' % ((", ".join(['"#101010"'] * 8),) * 2)
rest = 'foreground: "#ffffff"\naccent: "#3fdd8c"\n' + ansi
open(d + "/conf/themes/fade.yaml", "w").write('name: Fade\nbackground: { top: "#000000", bottom: "#0000fe" }\n' + rest)
open(d + "/conf/themes/wall.yaml", "w").write('name: Wall\nbackground: "#000000"\nbackground_image:\n  path: "%s/wall.png"\n  opacity: 0.5\n' % d + rest)
open(d + "/conf/themes/broken.yaml", "w").write('name: Broken\n')
c = lambda r, g, b: "<dict><key>Blue Component</key><real>%s</real><key>Green Component</key><real>%s</real><key>Red Component</key><real>%s</real></dict>" % (b, g, r)
open(d + "/conf/themes/Sea.itermcolors", "w").write("<plist><dict>" + "".join("<key>Ansi %d Color</key>%s" % (i, c(0, 0, 1)) for i in range(16)) + "<key>Background Color</key>" + c(0, 0.2, 0.2) + "<key>Foreground Color</key>" + c(1, 1, 1) + "</dict></plist>")
P
# The color of a pixel, as rrggbb.
at() { grim -t ppm "$dir/pic.ppm"; python3 -I -c 'import sys; d=open(sys.argv[1],"rb").read(); i=len(d)-1100*600*3+(int(sys.argv[3])*1100+int(sys.argv[2]))*3; print(d[i:i+3].hex())' "$dir/pic.ppm" "$1" "$2"; }
theme() { echo "{\"ui_style\": \"cells\", \"theme_preset\": \"$1\"${2:-}}" > "$dir/conf/config.json"; sleep 2.4; }
keys() { wtype -s 200 "$@"; }
theme fade; cd /tmp; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 2.2
check "a gradient begins with its first color" "$(at 1098 0)" "000000"
check "and ends with the second" "$(at 1098 599)" "0000fe"
check "with what is between halfway" "$(at 1098 300)" "00007f"
theme wall; check "a picture shows through on the left" "$(at 300 500)" "7f0000"
check "and on the right" "$(at 1000 500)" "007f00"; grim "$pics/wall.png"
theme Sea; check "a file of iTerm2 is a theme" "$(at 1000 500)" "003333"
theme nord; check "a built-in theme" "$(at 1000 500)" "2e3440"
keys -M ctrl -M shift p -m shift -m ctrl; keys 'edit theme col'; keys -k Return; sleep 0.3; grim "$pics/colors.png"
keys 'background'; keys -k Return; keys '#102030'; keys -k Return; sleep 0.4
check "the editor changes a copy" "$(cat "$dir/conf/themes/my_nord.yaml" 2>&1)" 'background: "#102030"'
keys -k Escape; sleep 0.3; check "and the window at once" "$(at 1000 500)" "102030"
keys -M ctrl -M shift p -m shift -m ctrl; keys 'change theme'; keys -k Return; keys 'broken'; sleep 0.3; grim "$pics/broken.png"; keys -k Escape
theme dark ', "window_opacity": 0.5'; check "an opacity lets the desktop through" "$(at 1000 500)" "2a2b2d"
theme dark ', "gui_language": "ja-JP"'; keys -M ctrl , -m ctrl; sleep 0.4; grim "$pics/words.png"
check "the window is still there" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
exit $bad
