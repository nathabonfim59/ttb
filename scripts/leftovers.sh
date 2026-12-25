#!/usr/bin/env bash
# Letters that reach into the row above leave nothing there when they go: rows that were painted one
# by one look like the same rows painted all at once. Needs sway, grim and wtype.
# Usage: scripts/leftovers.sh bin/ttb [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf" "$dir/work"; echo '{"line_height": 0.9, "font_size": 15}' > "$dir/conf/config.json"
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
cd "$dir/work"; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.8; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
# How many pixels differ between what is there and all of it painted anew, as after a box that closed.
# Without a second look at the same rows nothing would show that the two are ever alike.
differ() {
    grim -t ppm "$dir/$1-a.ppm"; wtype -s 200 -M ctrl -M shift -s 50 p -m shift -m ctrl; sleep 0.5; wtype -s 200 -k Escape; sleep 0.6; grim -t ppm "$dir/$1-b.ppm"
    grim "$pics/leftovers-$1.png"; python3 -I - "$dir/$1-a.ppm" "$dir/$1-b.ppm" <<'P'
import sys
a, b = [open(x, "rb").read()[-1100 * 600 * 3:] for x in sys.argv[1:]]
print(sum(a[i:i + 3] != b[i:i + 3] for i in range(0, len(a), 3)), "differ")
P
}
cat > rows.py <<'Q'
import sys, time
w = lambda s: (sys.stdout.write(s), sys.stdout.flush(), time.sleep(0.08))
tall = "ÅÇẬ|gjpy_█▔⎿⣿Ṩ" * 4
w("\033[2J\033[H\033[?25l")
for r in range(2, 20): w("\033[%d;1H%s" % (r, tall))
if sys.argv[1] == "gone":
    for r in range(2, 20): w("\033[%d;1H\033[2K" % r)
if sys.argv[1] == "changed":
    for n in range(3):
        for r in (4, 9, 10, 15): w("\033[%d;1H\033[2K%s" % (r, ("plain %d" % n) if n % 2 == 0 else tall))
time.sleep(60)
Q
for how in there gone changed; do
    "$t" send $p "python3 -I rows.py $how" --enter; sleep 4.2; check "$how: nothing is left behind" "[$(differ $how)]" "[0 differ]"
    "$t" send $p --key C-c; sleep 0.4
done
check "the letters are there" "$(cmp -s "$dir/there-a.ppm" "$dir/gone-a.ppm" || echo other)" other
exit $bad
