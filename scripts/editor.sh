#!/usr/bin/env bash
# Selecting and copying in the editor, files that change on disk, one document for each tab, edges
# that are dragged, pictures looked at closely, and all changes in one diff, through the terminal
# client. Usage: scripts/editor.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf" "$dir/w"; export SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@localhost GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@localhost
outer() { TTB_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
# Waits for something to show, at most three seconds.
soon() { for _ in $(seq 15); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
cd "$dir/w"; git init -q -b main .; printf 'one two\nthree\nfour\n' > a.txt; git add a.txt; git commit -qm first
python3 -I - pic <<'P'
import struct, sys, zlib
def chunk(k, d): return struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d))
w, h = 600, 400
raw = b"".join(b"\0" + b"\xff\x20\x40" * (w // 2) + b"\x20\x40\xff" * (w // 2) for _ in range(h))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))
P
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
python3 -I - "$dir/out/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); s.settimeout(5)
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":30,"cols":126}}\n' % sys.argv[2].encode()); s.recv(4096)
P
screen() { outer capture $p; }
key() { outer send $p "$@"; sleep 0.3; }
pre() { outer send $p --key C-b; key "$1"; }
# A mouse event: button, column and row from 1, M down or m up.
m() { outer send $p $'\e[<'"$1;$2;$3$4"; sleep 0.08; }
drag() { m 0 "$1" "$2" M; m 32 "$3" "$4" M; m 0 "$3" "$4" m; sleep 0.3; }
pick() { outer send $p --key C-b; key ' '; key "$1"; key --key enter; }
key "cd $dir/w; env -u TTB_PANE -u TTB_WS TTB_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.2
pre e; key --key enter; pre e; pre e; soon "a file beside the terminal, with line and column" " 1:1 "
# The document's text starts in column 82, its line is column 77.
key $'\e[1;2C\e[1;2C\e[1;2C'; key --key C-x; check "shift and arrows select, ctrl-x cuts" "$(screen)" "1  ▎ two"
key 'ONE'; drag 86 2 89 2; key 'TWO'; key --key C-s; check "typing replaces what the mouse selected" "$(head -1 a.txt)" "ONE TWO"
key $'\e[<0;84;3M\e[<0;84;3m\e[<0;84;3M\e[<0;84;3m'; key '3'; key --key C-s; check "a double click takes a word" "$(sed -n 2p a.txt)" 3
key --key C-z --key C-z --key C-z; key --key C-a; key --key backspace; check "ctrl-a takes everything" "$(screen)" "1:1"; key --key C-z
printf 'from outside\n' > a.txt; key --key C-s; check "saving doesn't write over another program's change" "$(cat a.txt; screen)" "again writes over"
key --key escape; key --key escape; pre e; key --key enter; pre e; pre e; soon "it opens again" "from outside"
printf 'once more\n' > a.txt; soon "a file that changed on disk is read again" "1  ▎once more"
# After two clicks a drag goes on by words, after three by lines; what the clicks took stays in.
sweep() { local n=$1 x=$2 y=$3; shift 3; for _ in $(seq 2 "$n"); do m 0 "$x" "$y" M; m 0 "$x" "$y" m; done; m 0 "$x" "$y" M; while [ $# -gt 1 ]; do m 32 "$1" "$2" M; x=$1; y=$2; shift 2; done; m 0 "$x" "$y" m; sleep 0.3; }
anew() { printf 'one two three\nfour five\nsix\n' > a.txt; soon "$1" "one two three"; }
anew "a file for dragging"; sweep 2 87 2 88 2; key X; key --key C-s; check "a trembling hand keeps the word" "$(cat a.txt)" "one X three"
anew "again"; sweep 2 87 2 85 2 83 2; key X; key --key C-s; check "two clicks and a drag back take words" "$(cat a.txt)" "X three"
anew "and again"; sweep 3 87 2 87 3 84 3; key X; key --key C-s; check "three clicks and a drag take lines" "$(cat a.txt)" "X
six"
anew "once again"; sweep 3 84 3 86 2; key X; key --key C-s; check "and up" "$(cat a.txt)" "X
six"
printf 'once more\n' > a.txt; soon "the file from before" "1  ▎once more"; key --key home
key 'x'; printf 'and more\n' > a.txt; soon "unless something was typed" "changed on disk too"
pre x; check "closing its tab asks about what isn't saved" "$(screen)" "a.txt has unsaved changes"; key --key escape
pre c; soon "another tab has no document" "[2]"; check "none at all" "[$(screen | grep -c ' 1:1 ')]" "[0]"
pre p; soon "going back brings it" "a.txt ●"; key --key C-s; key --key C-s; check "saved when asked twice" "$(cat a.txt)" "xonce more"
drag 77 10 60 10; check "the document's edge is dragged" "$(cat "$dir/conf/config.json")" '"document_ratio": 0.67'
drag 26 10 36 10; check "the sidebar's too" "$(cat "$dir/conf/config.json")" '"sidebar_columns": 36'
key --key escape; pre e; drag 83 10 73 10; check "and the panel's" "$(cat "$dir/conf/config.json")" '"right_panel_width": 54'
check "the panel is remembered" "$(cat "$dir/conf/config.json")" '"right_panel_visible": true'
drag 36 10 26 10; key --key up --key up --key up; key --key down --key enter; soon "a picture is known by its content" "PNG  600 × 400"
pre e; pre e; was=$(screen | head -1 | grep -o '[0-9]* %' | head -1); key '+'; check "plus looks closer" "$([ "$(screen | head -1 | grep -o '[0-9]* %' | head -1)" != "$was" ] && echo closer)" closer
key '1'; check "1 is its own size" "$(screen | head -1)" " 100 %   Fit"; key --key right --key down; key '0'; check "0 fits it again" "$(screen | head -1)" "$was"
m 80 100 10 M; check "ctrl and the wheel too" "$([ "$(screen | head -1 | grep -o '[0-9]* %' | head -1)" != "$was" ] && echo turned)" turned
key --key escape; printf 'brand new\n' > new.txt; pick 'open all changes'; soon "all changes are one diff" "All Changes"
check "with what was changed" "$(screen)" "+ xonce more"; check "and files git doesn't know" "$(screen)" "+ brand new"
key ' '; soon "space folds a file" "▸ "; key ' '; soon "and unfolds it" "+ xonce more"; printf 'changed since\n' > a.txt; soon "an open diff keeps up" "+ changed since"
key z; check "z folds all" "$(screen | grep -c '▾ ') $(screen | grep -c '+ brand new')" "0 0"; key z; soon "and shows all" "+ brand new"
key --key down --key down; key --key enter; soon "enter goes to the file" " 1:1 "; key --key escape
pre i; soon "info names the shell" "Shell sh"; check "and what changed" "$(screen)" "Changes +"
pre i; key 'sleep 30' --enter; pre x; check "closing names what runs" "$(screen)" "sleep is still running there"; key --key escape; key --key C-c
pick 'about ttb'; check "about" "$(screen)" "Copy Version"
exit $bad
