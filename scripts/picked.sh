#!/usr/bin/env bash
# Ctrl-Enter in the switcher opens what is picked in a window of its own, here and on another machine, which is a
# stand-in ssh. Needs what scripts/x11.sh needs. Usage: scripts/picked.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir -m 700 "$dir/conf" "$dir/bin" "$dir/far" "$dir/work"
unset WAYLAND_DISPLAY TTB_PANE TTB_WS TTB_MACHINE TTB_VIA DISPLAY
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" HOME="$dir/work" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
far() { TTB_SOCKET="$dir/far/s.sock" "$t" "$@"; }
x=; trap 'far server stop >/dev/null 2>&1; "$t" server stop >/dev/null 2>&1; sleep 0.3; kill $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
cat > "$dir/bin/ssh" <<S
#!/bin/bash
[ "\$1" = -G ] && exit 0
[ "\$1" = -S ] && [ "\$2" = -O ] && exit 1
case "\$*" in *gone.test*) echo "no route to host" >&2; exit 255;; esac
case "\${@: -1}" in
  *bridge*) TTB_SOCKET="$dir/far/s.sock" exec "$t" server bridge;;
  *"ls --json"*) TTB_SOCKET="$dir/far/s.sock" exec "$t" ls --json;;
  *) exit 1;;
esac
S
chmod +x "$dir/bin/ssh"; ln -s "$t" "$dir/bin/ttb"; export PATH="$dir/bin:$PATH"
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
export XAUTHORITY="$dir/auth"; touch "$XAUTHORITY"; key=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')
Xvfb -noreset -displayfd 3 -screen 0 1280x800x24 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; [ -s "$dir/number" ] || { echo "FAIL no X server: $(cat "$dir/x.log")"; exit 1; }
n=$(cat "$dir/number"); xauth -q add ":$n" . "$key"; export DISPLAY=:$n
windows() { xdotool search --class ttb 2>/dev/null | wc -l; }
# Waits until there are so many windows, for ten seconds at most.
until_windows() { for _ in $(seq 100); do [ "$(windows)" = "$1" ] && break; sleep 0.1; done; sleep 0.5; windows; }
k() { xdotool windowfocus "$id"; xdotool key --delay 40 "$@"; sleep 0.5; }
used() { "$@" ls | grep -c window; }
"$t" new "$dir/work" --name first >/dev/null; p=$("$t" pane ls --all --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); "$t" new "$dir/work" --name second >/dev/null; far new "$dir/work" --name over-there >/dev/null
"$t" machine add box me@box.test >/dev/null
"$t" window first >"$dir/win.log" 2>&1 &
check "one window" "$(until_windows 1)" 1; id=$(xdotool search --class ttb | tail -1); sleep 0.5
"$t" send "%$p" "clear; read x; echo en''tered" --enter; sleep 0.5; k ctrl+Return; check "in a terminal the key is the program's" "$("$t" capture "%$p")" entered; check "and opens nothing" "$(windows)" 1
k ctrl+shift+o; xdotool type second; sleep 0.4; k ctrl+Return; check "ctrl-enter in the switcher opens a window" "$(until_windows 2)" 2
check "each workspace has one" "$(used "$t")" 2; check "nothing went wrong" "[$(cat "$dir/win.log")]" "[]"
k ctrl+shift+o; xdotool type 'new workspace'; sleep 0.4; k ctrl+Return; k Escape; check "a new workspace is asked for its name first" "$(windows)" 2
echo '{"keybindings": {"OpenPickedWindow": ["ctrl-alt-x"]}}' > "$dir/conf/config.json"; sleep 2.3
k ctrl+shift+o; xdotool type second; sleep 0.4; k ctrl+Return; check "a key that was given up does nothing" "$(windows)" 2; k Escape
# A machine is asked once it was connected to.
k ctrl+shift+o; xdotool type '@box '; sleep 0.4; k Return; sleep 2; k ctrl+alt+x; check "its new key opens one on another machine" "$(until_windows 3)" 3
check "which shows the workspace there" "$(used far)" 1; check "and this one stays" "$(used "$t")" 2
echo '{}' > "$dir/conf/config.json"; sleep 2.3
k ctrl+shift+o; xdotool type 'on box'; sleep 0.4; k ctrl+Return; xdotool type made-there; sleep 0.3; k Return; check "a new workspace there gets a window" "$(until_windows 4)" 4; check "with its name" "$(far ls)" made-there; check "and is shown" "$(used far)" 2
k ctrl+shift+p; xdotool type 'new window'; sleep 0.6; k Return; check "a new window from Search Everywhere" "$(until_windows 5)" 5; check "has a workspace of its own" "$("$t" ls | tail -n +2 | wc -l) $(used "$t")" "3 3"
# One that wasn't connected to yet: its row to connect, and one that can't be reached says so here.
"$t" machine add fresh me@fresh.test >/dev/null; "$t" machine add gone me@gone.test >/dev/null
k ctrl+shift+o; xdotool type '@fresh '; sleep 0.5; k ctrl+Return; check "a machine is connected to in a window of its own" "$(until_windows 6)" 6
k ctrl+shift+p; xdotool type 'me@typed.test'; sleep 0.5; k ctrl+Return; check "so is an address typed in Search Everywhere" "$(until_windows 7)" 7
k ctrl+shift+o; xdotool type '@fres'; sleep 0.5; k ctrl+Return; check "and a machine in the list of them" "$(until_windows 8)" 8
k ctrl+shift+o; xdotool type '@gone '; sleep 0.5; k ctrl+Return; sleep 3; check "one that can't be reached opens none" "$(windows)" 8; check "and this window still works" "$(used "$t")" 3; check "nothing went wrong there either" "[$(cat "$dir/win.log")]" "[]"
[ $bad = 0 ] || { "$t" ls; far ls; cat "$dir/win.log"; import -window root "${PICS:-$dir}/picked.png"; }
exit $bad
