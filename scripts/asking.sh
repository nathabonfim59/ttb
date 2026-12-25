#!/usr/bin/env bash
# The notice of a program on another machine that wants to copy, and each of its answers.
# Needs sway, wl-clipboard, wtype, grim and python3. Usage: scripts/asking.sh bin/ttb [FOLDER for pictures]
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf"; echo '{}' > "$dir/conf/config.json"; cp "$here/farcopy.py" "$dir/farbox"; cp "$here/farcopy.py" "$dir/other"
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
mouse() { { echo 'sleep 0.2'; printf '%s\n' "$@"; echo 'sleep 0.5'; } | timeout 20 python3 -I "$here/pointer.py" 1100 600; }
board() { timeout 3 wl-paste -n 2>&1; }
cd "$dir"; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5; pane() { "$t" pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2; }
p=%$(pane)
# far MACHINE TEXT: a program there copies it.
far() { "$t" send $p "clear; bash -c 'exec -a ssh python3 $1 \"$2\" ${3:-0.8}'" --enter; sleep 1.3; }
pic() { grim "$pics/$1.png"; }
own() { wl-copy mine; sleep 0.2; }
# The buttons in the notice, by pixels.
allow='to 850 527' more='to 957 527' no='to 1018 527'
mouse 'to 600 300' down up; own
far farbox one; pic ask; check "nothing is copied before one says so" "$(board)" mine
mouse "$no" down up; check "nor after saying no" "$(board)" mine
far farbox two; mouse "$allow" down up; check "allowed, it is copied at once" "$(board)" two
far farbox three; check "and so is what comes next in this tab" "$(board)" three
own; far other four; check "another machine is asked about by itself" "$(board)" mine
mouse "$more" down up; wtype -s 200 -k Down -s 60 -k Return; sleep 0.5; check "once" "$(board)" four
own; far other five; check "is only once" "$(board)" mine
mouse "$more" down up; pic menu; wtype -s 200 -k Down -s 60 -k Down -s 60 -k Return; sleep 0.8; check "always copies too" "$(board)" five
check "and is kept, for a machine that wasn't saved" "$(cat conf/servers.json)" '"remote_clipboard_write": true'
"$t" machine clipboard other off >/dev/null; own; far other six
mouse "$more" down up; wtype -s 200 -k Up -s 60 -k Return; sleep 0.5; far other seven; pic hushed; check "don't ask again" "$(board)" mine
mouse "$allow" down up; check "leaves nothing to press" "$(board)" mine
check "typing goes on to the terminal meanwhile" "$("$t" tab new >/dev/null; sleep 0.8; p=%$(pane); "$t" send $p "cd $dir" --enter; far farbox eight 5; wtype -s 200 'typed' -k Return; sleep 0.5; "$t" capture $p)" typed
check "the window is still there" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
exit $bad
