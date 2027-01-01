#!/usr/bin/env bash
# The page for the phone, in Safari of a simulated iPhone; on a Mac with Xcode. Usage: scripts/iphone.sh bin/ttb PICTURES-FOLDER
set -uo pipefail
t=$(realpath "$1"); mkdir -p "$2"; pics=$(realpath "$2"); here=$(realpath "$(dirname "$0")"); dir=$(mktemp -d); mkdir "$dir/conf" "$dir/work"; port=$((20000 + $$ % 20000))
export TTB_SOCKET="$dir/s.sock" TTB_CONFIG_DIR="$dir/conf" SHELL=/bin/sh
# The first start of a simulator takes minutes, longer than safaridriver waits. One that was off is switched off again.
phone=$(xcrun simctl list devices available | grep -E '^ +iPhone' | tail -1 | grep -oE '[0-9A-F-]{36}'); [ -n "$phone" ] || { echo "FAIL there is no iPhone to simulate"; exit 1; }
xcrun simctl list devices | grep "$phone"; xcrun simctl list devices | grep "$phone" | grep -q Booted && was=on || was=off
timeout 500 xcrun simctl bootstatus "$phone" -b | tail -3; open -a Simulator; timeout 60 xcrun simctl openurl "$phone" about:blank; sleep 20; xcrun simctl io "$phone" screenshot "$pics/iphone-start.png" 2>&1 | tail -1
served= other= plain=; trap 'kill $served $other $plain 2>/dev/null; "$t" server stop >/dev/null 2>&1; rm -rf "$dir"; [ $was = off ] && xcrun simctl shutdown "$phone"' EXIT
cd "$dir/work" || exit 1; git init -q -b main; git -c user.name=x -c user.email=x@example.com commit -q --allow-empty -m one; echo 'new line' > fresh.txt; mkdir sub; echo inside > sub/deep.txt
"$t" new "$dir/work" --name desk >/dev/null
mkfifo "$dir/keys"; sleep 900 > "$dir/keys" & other=$!
"$t" phone --port $port < "$dir/keys" > "$dir/said" 2>&1 & served=$!
for _ in $(seq 40); do grep -q '^Code' "$dir/said" && break; sleep 0.1; done
code() { grep -oE '#[A-Z0-9]{8}' "$dir/said" | tail -1; }
# A finger, without a driver: the page opens as from the camera, and the mouse presses the blue button on the screen of
# the Simulator. Where that is: the button's place in a picture of the phone, as a part of the screen in the window.
# A page with nothing but such a button tells what this Simulator makes of a touch.
cat > "$dir/plain.py" <<'P'
import http.server, sys
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        print("asked", self.path, flush=True); self.send_response(200); self.send_header("Content-Type", "text/html"); self.end_headers()
        self.wfile.write(b"""<!doctype html><meta name=viewport content="width=device-width"><title>plain</title><p>plain<p><button style="width:90%;height:44px;margin-top:180px;border:0;background:#7cb7ff">Press</button>
<script>for (const k of ["pointerdown", "pointerup", "pointercancel", "touchend", "touchcancel", "click"]) addEventListener(k, () => fetch("/" + k))</script>""")
    def log_message(self, *a): pass
http.server.HTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
P
python3 -I "$dir/plain.py" $((port + 1)) > "$dir/plain" & plain=$!
touch_blue() {
timeout 60 xcrun simctl openurl "$phone" "$1"
for _ in $(seq 25); do
sleep 3; xcrun simctl io "$phone" screenshot "$pics/iphone-touch-$2.png" >/dev/null 2>&1
sips -s format bmp "$pics/iphone-touch-$2.png" --out "$dir/touch.bmp" >/dev/null
at=$(python3 -I - "$dir/touch.bmp" <<'P'
import struct, sys
b = open(sys.argv[1], "rb").read(); start, = struct.unpack_from("<I", b, 10); w, h = struct.unpack_from("<ii", b, 18); n = struct.unpack_from("<H", b, 28)[0] // 8
row, up = (w * n + 3) // 4 * 4, h > 0; h = abs(h); xs, ys = [], []
for y in range(0, h, 4):
    line = []
    for x in range(0, w, 4):
        o = start + (h - 1 - y if up else y) * row + x * n; blue, green, red = b[o], b[o + 1], b[o + 2]
        if (blue > 230 and 90 < red < 160 and 150 < green < 210) or (red < 75 and 90 < green < 130 and 140 < blue < 185): line.append(x)
    # Safari's own signs are blue too, but not that wide.
    if len(line) > w / 8: xs += line; ys.append(y)
print((min(xs) + max(xs)) / 2 / w, (min(ys) + max(ys)) / 2 / h) if xs else print("none")
P
)
[ "$at" = none ] || break
done
[ "$at" = none ] && { echo "no button came for $2"; return; }
echo "the button is at $at"; screencapture -x "$pics/iphone-window-$2.png"
timeout 60 osascript -l JavaScript - $at <<'J' 2>&1
ObjC.import('CoreGraphics'); ObjC.import('unistd')
function run(a) {
  const p = Application('System Events').processes['Simulator']; p.frontmost = true; $.usleep(1500000)
  const w = p.windows[0]; let at = w.position(), size = w.size(), how = 'window'
  const groups = w.uiElements().filter((e) => { try { return e.role() === 'AXGroup' } catch (x) { return false } })
  for (const g of groups) { const s = g.size(); if (s[0] > 100 && s[1] > 200) { at = g.position(); size = s; how = 'screen'; break } }
  const x = at[0] + size[0] * +a[0], y = at[1] + size[1] * +a[1]
  // The first one only closes the tip that a new Safari shows.
  for (const k of [5, 1, 2, 0, 1, 2]) { if (!k) { $.usleep(1500000); continue }
    $.CGEventPost(0, $.CGEventCreateMouseEvent($(), k, { x, y }, 0)); $.usleep(120000) }
  return how + ' ' + at + ' ' + size + ' pressed at ' + x + ' ' + y
}
J
}
touch_blue "http://127.0.0.1:$((port + 1))/" plain; sleep 2; echo "a plain page got: $(tr '\n' ' ' < "$dir/plain")"
touch_blue "http://127.0.0.1:$port/$(code)" ttb
for _ in $(seq 20); do "$t" phone ls | grep -q iPhone && break; sleep 0.5; done; sleep 2; xcrun simctl io "$phone" screenshot "$pics/iphone-touched.png" >/dev/null 2>&1; screencapture -x "$pics/iphone-window-after.png"
touched=0; if "$t" phone ls | grep -q iPhone; then echo "ok   a touch on Pair pairs the iPhone"; else echo "FAIL a touch on Pair pairs the iPhone: $("$t" phone ls)"; touched=1; fi
# Each code works once, and Enter for a new one takes a terminal: another start has one too.
kill $served; wait $served 2>/dev/null
"$t" phone --port $port < "$dir/keys" > "$dir/said" 2>&1 & served=$!
for _ in $(seq 40); do grep -q '^Code' "$dir/said" && break; sleep 0.1; done
code=$(code); python3 -I "$here/iphone.py" "http://127.0.0.1:$port/$code" "$pics" "$phone" "http://127.0.0.1:$((port + 1))/"; bad=$?
echo "paired: $("$t" phone ls)"; exit $((bad | touched))
