#!/usr/bin/env bash
# Finding your way in the window: a folder that stays at the top, the bar of a file under the pointer, and F6 from
# part to part, which a program in the terminal still gets. Needs Xvfb, xdotool and imagemagick.
# Usage: scripts/waywin.sh bin/ttb [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}; mkdir -p "$dir/conf" "$dir/w" "$pics"
unset WAYLAND_DISPLAY TTB_PANE TTB_WS
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/bash TTB_CONFIG_DIR="$dir/conf" HOME="$dir" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
x= win=; trap '"$t" server stop >/dev/null 2>&1; kill $win 2>/dev/null; kill -9 $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
printf 'PS1="> "\n' > "$dir/.bashrc"; cd "$dir/w"; git init -q .; mkdir -p src/deep; for i in $(seq -w 60); do echo "$i" > src/deep/f$i.txt; done
for i in $(seq 1000); do echo "line $i"; done > long.txt; git add -A; git -c user.name=t -c user.email=t@localhost commit -qm one
export XAUTHORITY="$dir/auth"; touch "$XAUTHORITY"; key=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n'); xauth -q add :99 . "$key" 2>/dev/null
Xvfb -displayfd 3 -screen 0 1300x700x24 -auth "$XAUTHORITY" 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; [ -s "$dir/number" ] || { echo "FAIL no X server: $(cat "$dir/x.log" 2>/dev/null)"; exit 1; }
n=$(cat "$dir/number"); export DISPLAY=:$n; xauth -q add ":$n" . "$key"
"$t" window >"$dir/win.log" 2>&1 & win=$!
id=; for _ in $(seq 50); do id=$(xdotool search --class ttb 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done
[ -n "$id" ] || { echo "FAIL no window: $(cat "$dir/win.log")"; exit 1; }
xdotool windowmove "$id" 0 0; xdotool windowsize --sync "$id" 1290 640; xdotool windowfocus "$id"; sleep 1.5
at() { xdotool mousemove --window "$id" "$1" "$2"; sleep 0.15; }
k() { xdotool key --delay 60 "$@"; sleep 0.4; }
pic() { import -window "$id" "$pics/$1.png"; }
pane=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
says() { local s; for _ in $(seq 30); do s=$("$t" capture "$pane"); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
# Whether two pictures differ, in a part of them.
same() { convert "$pics/$1.png" -crop "$3" +repage "$dir/a.png"; convert "$pics/$2.png" -crop "$3" +repage "$dir/b.png"; [ "$(compare -metric AE "$dir/a.png" "$dir/b.png" null: 2>&1 | cut -d' ' -f1)" = 0 ] && echo same || echo other; }
# A program that asks for keys gets f6, and so does a shell that has none of ttb's marks.
xdotool type --delay 20 'clear; cat -v'; k Return; k F6; k Return; says "a program gets f6" '^[[17~'; k ctrl+c
k ctrl+shift+e; at 500 300; pic panel; xdotool type --delay 30 zz; sleep 0.3; k F6; pic side
check "from the panel f6 goes on to the sidebar, with a ring around it" "$(same panel side 200x500+0+20)" other
k F6; pic shell; check "which goes with it" "$(same panel shell 60x300+0+300)" same
xdotool type --delay 30 'echo it is "the shell"'; k Return; says "then to the terminal" "it is the shell"
# A prompt that waits lets go of it, and nothing that is typed after that reaches the shell.
k ctrl+shift+e; k ctrl+shift+e; k F6; pic there; xdotool type --delay 30 'zz'; k Escape; xdotool type --delay 30 'echo it is "the prompt"'; k Return; says "a prompt lets go of f6" "it is the prompt"
"$t" capture "$pane" > "$dir/seen"; check "what was typed in the panel isn't there" "$(grep -c zz "$dir/seen")" 0
# The message of a commit, left and found again.
git config --global user.name t; git config --global user.email t@localhost; echo more >> long.txt; git add long.txt
k ctrl+shift+e; k ctrl+shift+g; sleep 1; k c; xdotool type --delay 30 'Half a me'; k F6; pic said; xdotool type --delay 30 zz; k F6; xdotool type --delay 30 'echo it is "between"'; k Return; says "f6 leaves the message" "it is between"
k F6; pic again; xdotool type --delay 30 'ssage'; k ctrl+Return; for _ in $(seq 20); do [ "$(git log --format=%s | wc -l)" = 2 ] && break; sleep 0.2; done
check "and it is found again as it was" "$(git log -1 --format=%s)" "Half a message"
# The arrow beside the button has its menu right below it, where a press takes what is under the pointer.
at 1215 155; xdotool click 1; sleep 0.6; pic menu; at 1140 295; xdotool click 1; sleep 0.8; xdotool type --delay 30 ' again'; k ctrl+Return
for _ in $(seq 20); do [[ "$(git log -1 --format=%s)" == *again ]] && break; sleep 0.2; done
check "the menu of the arrow hangs below it" "$(git log --format=%s | tr '\n' '|')" "Half a message again|one|"
check "the window is still there" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
exit $bad
