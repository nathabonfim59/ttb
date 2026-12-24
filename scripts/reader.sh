#!/usr/bin/env bash
# What a screen reader finds in the window on Linux, through the desktop's own accessibility bus. Needs
# sway, wtype, dbus, at-spi2-core and gir1.2-atspi-2.0. Usage: scripts/reader.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); here=$(realpath "$(dirname "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf" "$dir/demo"
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/bus"
# The accessibility bus leaves its address on the X display, where one of another run would be found.
unset DISPLAY XAUTHORITY
win= sway= daemon= ear=; trap '"$t" server stop >/dev/null 2>&1; kill $ear $win $sway $daemon 2>/dev/null; wait 2>/dev/null; for m in doc gvfs; do fusermount3 -u "$dir/$m" 2>/dev/null; done; rm -rf "$dir"' EXIT
dbus-daemon --session --nofork --nopidfile --address="unix:path=$dir/bus" >"$dir/bus.log" 2>&1 & daemon=$!
printf 'output HEADLESS-1 resolution 1100x640\ndefault_border none\n' > "$dir/cfg"; echo '{"show_tray_icon": false}' > "$dir/conf/config.json"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
read_it() { timeout 15 python3 -I "$here/reader.py" "$@" 2>&1; }
cd "$dir/demo"; git init -q -b main; echo one > app.txt
"$t" window >"$dir/win.log" 2>&1 & win=$!; sleep 1.5
# Somebody turns a reader on while the window is there.
busctl --user --address="$DBUS_SESSION_BUS_ADDRESS" set-property org.a11y.Bus /org/a11y/bus org.a11y.Status IsEnabled b true; sleep 0.8
all=$(read_it tree); echo "$all" > "${2:-/dev/null}"
check "the window is there" "$all" "frame 'ttb59' [active]"; check "with its tabs" "$all" "list 'Tabs'"; check "the one in front" "$all" "page tab 'demo, main' [selected]"; check "and the terminal, which has the keys" "$all" "[focused]"
read_it focus 13 > "$dir/heard" & ear=$!; sleep 1.5
wtype -s 200 -M ctrl -M shift -s 50 p -m shift -m ctrl; sleep 0.5; wtype -s 200 'new tab'; sleep 0.8
all=$(read_it tree); check "the search is a dialog" "$all" "dialog 'Search Everywhere"; check "says what is typed" "$all" "= new tab"; check "and its rows" "$all" "list item 'New Tab"
wtype -s 200 -k Escape; sleep 0.4; wtype -s 200 'echo heard-$((4+3))' -k Return; sleep 0.8
wtype -s 200 -M ctrl -M shift -s 50 p -m shift -m ctrl; sleep 0.5; wtype -s 200 'new tab'; sleep 0.8
wtype -s 200 -k Down; sleep 0.5; wtype -s 200 -k Escape; sleep 0.6
wtype -s 200 -M ctrl -M shift -s 50 e -m shift -m ctrl; sleep 1; wait $ear; ear=
check "it hears each row that is picked" "$(grep -c "focus list item" "$dir/heard" | grep -vx '[01]' >/dev/null && echo several; cat "$dir/heard")" several; check "what a program writes is told" "$(cat "$dir/heard")" "heard-7"; check "and the terminal again" "$(cat "$dir/heard")" "focus terminal"
check "the terminal has its text" "$(read_it tree)" "heard-7"; check "files are told by name" "$(read_it tree)" "app.txt"
n=$("$t" pane ls --all --json | grep -o '"pane":' | wc -l); wtype -s 200 -M ctrl -M shift -s 50 p -m shift -m ctrl; sleep 0.5; wtype -s 200 'new tab'; sleep 0.8; read_it press "New Tab"; sleep 1
check "a press in the search takes the row" "$(($("$t" pane ls --all --json | grep -o '"pane":' | wc -l) - n))" 1; wtype -s 200 -M ctrl -s 50 d -m ctrl; sleep 1
read_it press "app.txt"; sleep 1; check "a press opens a file" "$(read_it tree)" "document frame 'app.txt"
check "nothing went wrong" "$(cat "$dir/win.log"; kill -0 $win && echo up)" up
exit $bad
