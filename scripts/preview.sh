#!/usr/bin/env bash
# A picture that covers the terminals: its shape, and that nothing they print shows through.
# Needs sway, grim and wtype. Usage: scripts/preview.sh bin/ttb [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf" "$dir/work"; echo '{"document_layout": "fill"}' > "$dir/conf/config.json"
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
# Pixels of a color, and the shape of what they cover in tenths.
spot() { grim -t ppm "$dir/pic.ppm"; python3 -I - "$dir/pic.ppm" "$1" <<'P'
import sys
d = open(sys.argv[1], "rb").read()[-1100 * 600 * 3:]; want = bytes.fromhex(sys.argv[2])
at = [(i // 3 % 1100, i // 3 // 1100) for i in range(0, len(d), 3) if d[i:i + 3] == want]
if not at: print("none"); sys.exit()
xs = [p[0] for p in at]; ys = [p[1] for p in at]; w = max(xs) - min(xs) + 1; h = max(ys) - min(ys) + 1
print("some", len(at), "shape", "twice as wide" if abs(w / h - 2) < 0.2 else "%d x %d" % (w, h))
P
}
cd "$dir/work"; git init -q; python3 -I - <<'P'
import struct, zlib
def part(k, d): return struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d))
for name, w, h in [("wide.png", 800, 400)]:
    open(name, "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress((b"\0" + b"\0\xc8\xff" * w) * h)) + part(b"IEND", b""))
P
printf '# Page\n\nWith text.\n' > page.md
git add .; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.8; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
open() { wtype -s 200 -M ctrl -M shift -s 50 p -m shift -m ctrl; sleep 0.5; wtype -s 200 'go to file'; sleep 0.4; wtype -s 200 -k Return; sleep 0.5; wtype -s 200 "$1"; sleep 0.7; wtype -s 200 -k Return; sleep 1; }
cat > noise <<'Q'
n=0; while :; do n=$(((n + 7) % 60)); printf '\033[48;2;255;0;255m%*s\033[0m\n' $((n + 20)) $n; sleep 0.1; done
Q
"$t" send $p 'sh noise' --enter; sleep 0.6; check "the terminal prints" "$(spot ff00ff)" some
open wide.png; grim "$pics/preview.png"; check "a picture has its shape" "$(spot 00c8ff)" "twice as wide"
for _ in 1 2 3; do sleep 0.3; spot ff00ff; done > seen; check "nothing below it shows through" "$(sort -u seen | tr '\n' ' ')" "none "; check "not once" "$(grep -c none seen)" 3
wtype -s 200 -k Escape; sleep 0.8; check "closed, the terminal is back" "$(spot ff00ff)" some; check "without the picture" "$(spot 00c8ff)" none
open page.md; for _ in 1 2 3; do sleep 0.3; spot ff00ff; done > seen; check "nor through a page" "$(sort -u seen | tr '\n' ' ')" "none "
exit $bad
