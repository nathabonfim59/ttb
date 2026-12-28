#!/usr/bin/env bash
# The tabs of open files in the window, with the pointer: previews, another order, and closing several in a row.
# Needs Xvfb, xdotool and imagemagick. Usage: scripts/filetabs.sh bin/ttb [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}; mkdir -p "$dir/conf" "$dir/w" "$pics"
unset WAYLAND_DISPLAY TTB_PANE TTB_WS
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" HOME="$dir" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
x= win=; trap '"$t" server stop >/dev/null 2>&1; kill $win 2>/dev/null; kill -9 $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
echo '{"document_ratio": 0.8, "sidebar_collapsed": true}' > "$dir/conf/config.json"; cd "$dir/w"; git init -q .; for n in aaaa bbbb cccc dddd; do echo "$n" > $n.txt; done
export XAUTHORITY="$dir/auth"; touch "$XAUTHORITY"; key=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n'); xauth -q add :99 . "$key" 2>/dev/null
Xvfb -displayfd 3 -screen 0 1100x700x24 -auth "$XAUTHORITY" 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; [ -s "$dir/number" ] || { echo "FAIL no X server: $(cat "$dir/x.log" 2>/dev/null)"; exit 1; }
n=$(cat "$dir/number"); export DISPLAY=:$n; xauth -q add ":$n" . "$key"
"$t" window >"$dir/win.log" 2>&1 & win=$!
id=; for _ in $(seq 50); do id=$(xdotool search --class ttb 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done
[ -n "$id" ] || { echo "FAIL no window: $(cat "$dir/win.log")"; exit 1; }
xdotool windowmove "$id" 0 0; xdotool windowsize --sync "$id" 1090 640; xdotool windowfocus "$id"; sleep 1
# Which files are open in their order, as the server keeps them, once it is this; what is there after a while otherwise.
files() {
  local now; for _ in $(seq 40); do now=$(python3 -I - "$dir" <<'J'
import glob, json, sys
for f in glob.glob(sys.argv[1] + "/**/layout.json", recursive=True):
    for w in json.load(open(f))["workspaces"]:
        for t in w["tabs"]:
            if not t.get("files"): continue
            v = json.loads(t["files"]); a = v["files"]
            if v["front"]: a.insert(v["at"], v["front"])
            print(" ".join(y["path"].split("/")[-1].split(".")[0] + ("~" if y.get("preview") else "") for y in a))
J
); [ "$now" = "$1" ] && break; sleep 0.25; done; echo "$now"; }
opens() { check "$1" "[$(files "$2")]" "[$2]"; }
pic() { import -window "$id" "$pics/$1.png"; }
at() { xdotool mousemove --window "$id" "$1" "$2"; sleep 0.15; }
# A row of the tree, clicked so many times.
tree() { at 900 $((67 + 26 * $1)); xdotool click --repeat "${2:-1}" --delay 60 1; sleep 0.6; }
xdotool key ctrl+shift+e; sleep 0.8; tree 0; pic preview; opens "one click only previews a file" "aaaa~"; tree 1; opens "and the next takes its place" "bbbb~"
tree 0 2; tree 1 2; tree 2 2; tree 3 2; opens "two clicks keep them" "aaaa bbbb cccc dddd"
# The lit sign of the strip hides the panel.
at 1069 58; xdotool click 1; sleep 0.6; at 500 300; pic files
# A tab ends eleven letters after its name begins, and the first is at 238.
drag() { at 600 22; xdotool mousedown 1; for to in 560 400 300 234; do xdotool mousemove --window "$id" $to 22; sleep 0.05; done; sleep 0.2; }
drag; pic dragged; xdotool key Escape; sleep 0.1; xdotool mouseup 1; sleep 0.3; pic stopped; drag; xdotool mouseup 1; opens "a tab is dragged to the front" "dddd aaaa bbbb cccc"
at 458 22; pic shut0; xdotool click 1; sleep 0.6; pic shut1; xdotool click 1; opens "two are closed without moving the pointer" "dddd cccc"
xdotool key ctrl+shift+e; sleep 0.8; tree 0; at 500 300; xdotool click 1; xdotool type x; opens "a change keeps a file" "dddd aaaa cccc"; tree 1; opens "so the next has its own tab" "dddd aaaa bbbb~ cccc"
check "the window is still there" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
exit $bad
