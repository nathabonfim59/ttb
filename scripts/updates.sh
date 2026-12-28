#!/usr/bin/env bash
# Finding, checking and installing new versions, from a folder that stands in for GitHub, and a
# window that starts itself again. Needs Xvfb, xdotool, curl and python3.
# Usage: scripts/updates.sh bin/ttb
set -uo pipefail
dir=$(mktemp -d); chmod 700 "$dir"; mkdir -p "$dir/conf" "$dir/bin" "$dir/feed/tags" "$dir/real"
# Copies, so that no other check's programs look like these.
real="$dir/real/ttb"; cp "$1" "$real"
unset WAYLAND_DISPLAY TTB_PANE TTB_WS TTB_MACHINE
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" HOME="$dir" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none" TTB_UPDATE_URL="file://$dir/feed"
x= win= proxy=; t="$dir/bin/ttb"; cp "$real" "$t"
# A window that started again isn't our child, so it is found by its folder.
trap '"$t" server stop >/dev/null 2>&1; pkill -f "^$dir/.* window" 2>/dev/null; kill $win $proxy $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
soon() { local what=$1 want=$2 got; shift 2; for _ in $(seq 40); do got=$("$@" 2>&1); [[ "$got" == *"$want"* ]] && break; sleep 0.2; done; check "$what" "$got" "$want"; }
here_now=$("$t" version | cut -d' ' -f2)
# release VERSION WHERE [what it says its version is] [what it does instead of a window]
release() {
    local v=$1 f=ttb-$1-linux-x86_64.tar.gz; rm -rf "$dir/make"; mkdir -p "$dir/make/ttb-$v"
    printf '#!/bin/sh\n[ "$1" = version ] && { echo "ttb %s"; exit; }\n[ "$1" = window ] && { %s; }\nexec "%s" "$@"\n' "${3:-$v}" "${4:-:}" "$real" > "$dir/make/ttb-$v/ttb"; chmod 755 "$dir/make/ttb-$v/ttb"
    tar -C "$dir/make" -czf "$dir/feed/$f" "ttb-$v"; (cd "$dir/feed" && sha256sum "$f" > SHA256SUMS)
    printf '{"tag_name":"v%s","assets":[{"name":"%s","browser_download_url":"%s/%s"},{"name":"SHA256SUMS","browser_download_url":"%s/SHA256SUMS"}]}' "$v" "$f" "${base:-file://$dir/feed}" "$f" "${base:-file://$dir/feed}" > "$dir/feed/$2"
}
check "nothing there" "$("$t" update --check 2>&1)" "ttb:"
release "$here_now" latest; check "the latest already" "$("$t" update)" "is the latest version"
release 99.0.0 latest; check "a new one is out" "$("$t" update --check)" "99.0.0 is out"
check "looking changes nothing" "$("$t" version)" "$here_now"
echo x >> "$dir/feed/ttb-99.0.0-linux-x86_64.tar.gz"; check "a wrong checksum" "$("$t" update 2>&1)" "doesn't match its checksum"
release 99.0.0 latest 98.0.0; check "a package that lies" "$("$t" update 2>&1)" "has version 98.0.0"
release 99.0.0 latest "" ; check "neither was installed" "$("$t" version)$(ls -A "$dir/bin" | grep -v "^ttb59\$")" "ttb ${here_now}ttb"
check "fetching alone" "$("$t" update --stage --json)" '"state":"ready","version":"99.0.0"'
mv "$dir/feed/ttb-99.0.0-linux-x86_64.tar.gz" "$dir/feed/away"; check "is not done twice" "$("$t" update)" "99.0.0 is installed"
check "it is in place" "$("$t" version) $(ls -A "$dir/bin" | grep -v "^ttb59\$")" "ttb 99.0.0 ttb"
cp "$real" "$t.x"; mv "$t.x" "$t"
release 98.0.0-nightly.20270101 tags/nightly; echo '{"update_channel": "nightly"}' > "$dir/conf/config.json"
check "the nightly channel" "$("$t" update --check)" "98.0.0-nightly.20270101 is out"
# Through a proxy, which is asked for an address that only it knows.
cat > "$dir/proxy.py" <<'P'
import http.server, os, sys, urllib.parse
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        ok = u.netloc == "updates.invalid"
        self.send_response(200 if ok else 404); self.end_headers()
        if ok: self.wfile.write(open(os.path.join(sys.argv[1], os.path.basename(u.path)), "rb").read())
    def log_message(self, *a): pass
s = http.server.HTTPServer(("127.0.0.1", 0), H)
open(sys.argv[2], "w").write(str(s.server_port)); s.serve_forever()
P
python3 -I "$dir/proxy.py" "$dir/feed" "$dir/port" & proxy=$!
for _ in $(seq 50); do [ -s "$dir/port" ] && break; sleep 0.1; done
base=http://updates.invalid release 97.0.0 latest; echo "{\"http_proxy\": \"http://127.0.0.1:$(cat "$dir/port")\"}" > "$dir/conf/config.json"
check "through a proxy" "$(TTB_UPDATE_URL=http://updates.invalid "$t" update --stage)" "97.0.0 is ready"
echo '{"auto_download_updates": false}' > "$dir/conf/config.json"; rm -rf "$dir/state/update"
# In the window.
Xvfb -displayfd 3 -screen 0 1100x700x24 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; export DISPLAY=:$(cat "$dir/number")
do_it() { xdotool key ctrl+shift+p; sleep 0.3; xdotool type --delay 15 "$1"; sleep 0.2; xdotool key Return; sleep 0.3; }
windows() { pgrep -f "^$dir/.* window" | wc -l; }
release 99.0.0 latest "" "echo no >&2; exit 1"
"$t" window >"$dir/win.log" 2>&1 & win=$!
for _ in $(seq 50); do [ -n "$(xdotool search --class ttb 2>/dev/null)" ] && break; sleep 0.1; done; sleep 1.5
check "it only looks when told so" "$(ls "$dir/state/update" 2>&1)" "No such file"
do_it 'install update'; sleep 2.5
check "a version whose window fails is taken back" "$("$t" version) $(ls -A "$dir/bin" | grep -v "^ttb59\$") $(kill -0 $win && echo open)" "ttb $here_now ttb open"
p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); "$t" send $p 'marker=still-here' --enter
release 99.1.0 latest; do_it 'install update'; for _ in $(seq 40); do kill -0 $win 2>/dev/null || break; sleep 0.2; done
check "a good one takes over" "$("$t" version) $(ls -A "$dir/bin" | grep -v "^ttb59\$") $(kill -0 $win 2>/dev/null && echo old || echo gone)" "ttb 99.1.0 ttb gone"
soon "its window is there" 1 windows; "$t" send $p 'echo $marker' --enter; sleep 0.4; check "and the shells went on" "$("$t" capture $p)" "still-here"
pkill -f "^$dir/real/ttb window"; "$t" window >"$dir/win.log" 2>&1 & win=$!; sleep 1.2
do_it 'restart the server'; xdotool key Return; sleep 2.5; check "the server starts again from the window" "$(kill -0 $win && echo open; "$t" server status)" "up "
check "with its window still open" "$(kill -0 $win 2>&1 && echo open; cat "$dir/win.log")" open
p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); check "with the shell as it was" "$("$t" send $p 'echo [$marker]' --enter; sleep 0.4; "$t" capture $p)" "[still-here]"
exit $bad
