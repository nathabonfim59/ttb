#!/usr/bin/env bash
# A real input method in a window of an X server: Chinese through IBus. Needs Xvfb, openbox, xdotool,
# ibus and ibus-libpinyin. Usage: scripts/ibus.sh bin/ttb [picture.png]
set -uo pipefail
t=$(realpath "$1"); pic=${2:-}; dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf" "$dir/work"
unset WAYLAND_DISPLAY TTB_PANE TTB_WS XMODIFIERS
export HOME="$dir" XDG_RUNTIME_DIR="$dir" XDG_CONFIG_HOME="$dir/.config" XDG_CACHE_HOME="$dir/.cache" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/bus" GSETTINGS_BACKEND=memory
x= wm= win= bus= imd=
# The bus starts parts of IBus by itself; they have this folder in their environment.
parts() { grep -lzxF "XDG_RUNTIME_DIR=$dir" /proc/[0-9]*/environ 2>/dev/null | cut -d/ -f3 | grep -vx "$$"; }
trap '"$t" server stop >/dev/null 2>&1; kill $win $imd $wm $(XDG_RUNTIME_DIR= parts) $bus $x 2>/dev/null; wait 2>/dev/null; for m in doc gvfs; do fusermount3 -u "$dir/$m" 2>/dev/null; done; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
soon() { local what=$1 want=$2 got; shift 2; for _ in $(seq 40); do got=$("$@" 2>&1); [[ "$got" == *"$want"* ]] && break; sleep 0.25; done; check "$what" "$got" "$want"; }
export XAUTHORITY="$dir/auth"; touch "$XAUTHORITY"; key=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n'); xauth -q add :99 . "$key" 2>/dev/null
Xvfb -displayfd 3 -screen 0 1100x700x24 -auth "$XAUTHORITY" 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; [ -s "$dir/number" ] || { echo "FAIL no X server: $(cat "$dir/x.log" 2>/dev/null)"; exit 1; }
n=$(cat "$dir/number"); export DISPLAY=:$n; xauth -q add ":$n" . "$key"
dbus-daemon --session --nofork --nopidfile --address="unix:path=$dir/bus" >"$dir/bus.log" 2>&1 & bus=$!
for _ in $(seq 30); do [ -S "$dir/bus" ] && break; sleep 0.1; done
openbox >"$dir/wm.log" 2>&1 & wm=$!
ibus-daemon >"$dir/ibus.log" 2>&1 & imd=$!
soon "IBus runs" xkb ibus list-engine --name-only
cd "$dir/work"; "$t" window >"$dir/win.log" 2>&1 & win=$!
id=; for _ in $(seq 50); do id=$(xdotool search --class ttb 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done
[ -n "$id" ] || { echo "FAIL no window: $(cat "$dir/win.log")"; exit 1; }
sleep 1.5; p=%$("$t" pane ls --all --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
screen() { "$t" capture $p; }
xdotool type --delay 12 'echo "Plain: AbC $((40+2))"'; xdotool key Return; soon "letters it doesn't want are typed" "Plain: AbC 42" screen
xdotool type --delay 1 'echo aBcDeFgHiJ_kLmNoPqRsT-uVwXyZ:~!@'; xdotool key Return; soon "typed fast too" $'\naBcDeFgHiJ_kLmNoPqRsT-uVwXyZ:~!@' screen
xdotool type 'cat'; xdotool key Return; sleep 0.3; xdotool key ctrl+d; xdotool type 'echo after'; xdotool key Return; soon "and so are other keys, in order" "after" screen
soon "the Chinese one is on" libpinyin sh -c 'ibus engine libpinyin >/dev/null 2>&1; ibus engine'
xdotool type --delay 40 'nihao'; sleep 1
check "what is composed isn't typed yet" "$(screen | tail -1)" '$'; case "$(screen)" in *nihao*|*你*) echo "FAIL it was typed"; bad=1 ;; esac
[ -n "$pic" ] && import -window root "$pic"
xdotool key space; soon "a choice is typed" '$ 你好' screen
xdotool key ctrl+u; xdotool type --delay 40 'zhongguo'; xdotool key BackSpace; sleep 0.3; xdotool key Escape; sleep 0.5
xdotool type --delay 40 'zai'; xdotool key space; xdotool type --delay 40 'jian'; xdotool key space; soon "keys while composing are its own" '在' screen
xdotool key ctrl+u; ibus engine xkb:us::eng >/dev/null 2>&1; sleep 0.5
kill $imd; sleep 1; xdotool type --delay 30 'echo without it'; xdotool key Return; soon "without it typing goes on" "without it" screen
check "nothing went wrong" "$(cat "$dir/win.log"; kill -0 $win && echo up)" up
[ $bad = 0 ] || tail -5 "$dir/ibus.log" "$dir/bus.log"
exit $bad
