#!/usr/bin/env bash
# Keys go on working when the keyboard's layout comes anew after a clipboard manager asked for copies that were
# replaced meanwhile. Needs sway, wl-clipboard, wtype and python3. Usage: scripts/layout.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway= look=
trap '"$t" server stop >/dev/null 2>&1; kill $win $look $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf"; echo '{"program_clipboard": true}' > "$dir/conf/config.json"
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
cd "$dir"; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
typed() { "$t" send $p clear --enter; sleep 0.3; wtype -s 200 "echo $1" -k Return; sleep 0.5; "$t" capture $p; }
pipes() { ls -l /proc/$win/fd | grep -c pipe; }
check "keys are typed" "$(typed before)" before
# What a clipboard manager does: it asks for every copy at once.
wl-paste --watch cat >/dev/null 2>&1 & look=$!; sleep 0.3; was=$(pipes)
cat > many.py <<'P'
import base64, sys, time
for i in range(400):
    sys.stdout.write("\x1b]52;c;" + base64.b64encode(b"copy %d" % i).decode() + "\x07"); sys.stdout.flush(); time.sleep(0.004)
P
"$t" send $p "python3 -I many.py" --enter; sleep 3.5
check "the last copy is the one that counts" "$(timeout 3 wl-paste -n)" "copy 399"
check "nothing is left of the others" "$(($(pipes) - was)) more" "0 more"
for i in 1 2 3; do check "keys are typed after a new layout, $i" "$(typed "after-$i")" "after-$i"; done
exit $bad
