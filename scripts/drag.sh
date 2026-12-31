#!/usr/bin/env bash
# Dragging panes, tabs and the lines between panes, long lines in the editor, and links with a
# command, through the terminal client. Usage: scripts/drag.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf" "$dir/bin" "$dir/w"; export SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf"
outer() { TTB_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
printf '#!/bin/sh\necho "$@" > %s/opened\n' "$dir" > "$dir/bin/myedit"; chmod +x "$dir/bin/myedit"
echo '{"link_file_command": "myedit {path} --line={line} --column={column}"}' > "$dir/conf/config.json"
printf 'first words of a line that is much too long for the room there is, so it has to go on and on until its very END\nsecond\n' > "$dir/w/long.txt"
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
python3 -I - "$dir/out/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); s.settimeout(5)
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":30,"cols":126}}\n' % sys.argv[2].encode()); s.recv(4096)
P
screen() { outer capture $p; }
key() { outer send $p "$@"; sleep 0.35; }
# A mouse event: button, column and row from 1, M down or m up.
m() { key $'\e[<'"$1;$2;$3$4"; }
drag() { m "$1" "$2" "$3" M; m $(($1 + 32)) "$4" "$5" M; m $(($1 + 32)) "$4" "$5" M; at=$(screen); m "$1" "$4" "$5" m; sleep 0.4; }
# Every pane as rows x columns, in the order they were made.
sizes() { inner pane ls --json | grep -o '"pane":[0-9]*\|"rows":[0-9]*\|"cols":[0-9]*' | cut -d: -f2 | paste -d' ' - - - | sort -n | awk '{printf "%s%sx%s", (NR > 1 ? " " : ""), $2, $3}'; }
key "cd $dir/w; env -u TTB_PANE -u TTB_WS PATH=$dir/bin:\$PATH TTB_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.3
key --key C-b; key '%'; sleep 0.4
check "two panes side by side" "$(sizes)" "29x50 29x49"
# The panes go from column 27 to 126. 8 is Alt.
key "trap 'echo sized' WINCH" --enter; m 0 77 10 M; for to in 70 64 58 52; do m 32 $to 10 M; done; check "a line that is held moves" "$(screen | sed -n 5p | grep -c '│.*│')" 1; check "and nothing is told yet" "$(sizes)" "29x50 29x49"
m 0 52 10 m; sleep 0.4; key "" --enter; check "a line between panes is dragged" "$(sizes)" "29x25 29x74"
check "its program heard once" "$(inner capture %$(inner pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2) | grep -c '^sized')" 1
drag 0 52 10 77 10; check "and back" "$(sizes)" "29x50 29x49"
drag 8 110 10 50 27; check "a pane dropped below another splits it" "$(sizes)" "14x100 14x100"
drag 8 60 25 126 15; check "at the edge it gets that whole side" "$(sizes)" "29x50 29x49"
drag 8 100 10 50 15; key 'echo in-$((40+2))' --enter; check "in the middle they trade places" "$(sizes)" "29x49 29x50"
drag 8 50 10 5 2; check "a pane that is held says what it becomes" "$at" "→ New Tab"; check "a pane dropped on the sidebar gets its own tab" "$(sizes)" "29x100"
check "a new tab" "$(inner pane ls --json | grep -o '"tab":[0-9]*' | sort -u | wc -l)" 2
drag 0 5 1 126 15
check "a tab dropped on the panes joins them" "$(inner pane ls --json | grep -o '"tab":[0-9]*' | sort -u | wc -l) $(sizes)" "1 29x"
check "side by side" "$(sizes | tr ' ' '\n' | sort | tr '\n' ' ')" "29x49 29x50"
check "and keeps running" "$(screen)" "in-42"
key 'clear; echo long.txt:2:3' --enter
r=$(screen | grep -n 'long.txt:2:3' | tail -1 | cut -d: -f1); c=$(screen | sed -n "${r}p" | grep -bo 'long.txt' | head -1 | cut -d: -f1)
# The line characters before it are three bytes each.
b=$(screen | sed -n "${r}p" | cut -b1-"$c" | wc -m); m 16 $((b + 2)) "$r" M; m 16 $((b + 2)) "$r" m; sleep 0.4
check "ctrl-click runs the command of your own" "$(cat "$dir/opened" 2>&1)" "$dir/w/long.txt --line=2 --column=3"
key --key C-b; key e; key --key down; key --key up; key --key enter
check "a long line goes past the edge" "$(screen | grep -c 'END')" 0
key $'\ez'; check "alt-z wraps it" "$(screen)" "END"
check "and is remembered" "$(cat "$dir/conf/config.json")" '"editor_soft_wrap": true'
key --key down; key '#'; key --key C-s; check "down goes one row, not one line" "$(head -1 "$dir/w/long.txt")" "#"
exit $bad
