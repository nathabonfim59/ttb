#!/usr/bin/env bash
# Everything that takes one line of text is edited in the same way: moving by letters and words,
# selecting, deleting, taking back, and pasting. Usage: scripts/fields.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf" "$dir/one"; export SHELL=/bin/bash HOME="$dir" TTB59_CONFIG_DIR="$dir/conf"
outer() { TTB59_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB59_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
printf 'PS1="> "\n' > "$dir/.bashrc"; git init -q "$dir/one"; printf 'red fox\nblue fox\n' > "$dir/one/a.txt"
outer new /tmp >/dev/null; p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
python3 -I - "$dir/out/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); s.settimeout(5)
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":30,"cols":130}}\n' % sys.argv[2].encode()); s.recv(4096)
P
k() { for x in "$@"; do outer send $p "$x" >/dev/null; sleep 0.12; done; }
screen() { outer capture $p; }
L=$'\e[D' R=$'\e[C' CL=$'\e[1;5D' CR=$'\e[1;5C' SL=$'\e[1;2D' SCL=$'\e[1;6D' HOME_=$'\e[H' END_=$'\e[F' SH=$'\e[1;2H' DEL=$'\e[3~' CDEL=$'\e[3;5~' BS=$'\x7f' CBS=$'\x08' ABS=$'\e\x7f' ALL=$'\x01' UNDO=$'\x1a' REDO=$'\x19' CUT=$'\x18' KILL=$'\x0b'
inner new "$dir/one" --name shop >/dev/null; outer send $p "clear; env -u TTB59_PANE -u TTB59_WS TTB59_SOCKET=$dir/in/s.sock $t attach shop" --enter; sleep 1.5
name() { inner tab ls --json | grep -o '"name":"[^"]*"' | head -1; }
# What the keys make of a new name for the tab.
named() { local what="$1" want="$2"; shift 2; k $'\x02' ,; sleep 0.2; k $'\x15' "$@"; k $'\r'; sleep 0.4; check "$what" "$(name)" "\"name\":\"$want\""; }
named "words go in where the cursor is" "one two three" "one three" "$CL" "two "
named "letters too, with the arrows" "abXcd" abcd "$L" "$L" X
named "Home and End" "<mid>" mid "$HOME_" "<" "$END_" ">"
named "Delete takes what is ahead" "bcd" abcd "$HOME_" "$DEL"
named "Ctrl-Backspace a word" "one" "one two" "$CBS"
named "Alt-Backspace too" "one" "one two" "$ABS"
named "Ctrl-Delete the word ahead" "two" "one two" "$HOME_" "$CDEL"
named "Ctrl-K the rest" "one" "one two" "$CL" "$KILL"
named "Shift selects, and typing replaces it" "one 2" "one two" "$SCL" 2
named "Shift-Home as well" "new" "old name" "$SH" new
named "Ctrl-A everything" "fresh" "stale words" "$ALL" fresh
named "a selection is left at its end" "ab!cd" abcd "$SL" "$SL" "$L" "!"
named "Ctrl-Z takes back and Ctrl-Y does it again" "keep" "keep" " this" "$CBS" "$CBS" "$UNDO" "$UNDO" "$REDO" "$REDO" "$UNDO" "$REDO" "$CBS" keep
named "letters of several bytes" "añ漢z" "ñ漢z" "$HOME_" a
named "a paste is one line" "x a b y" "xy" "$L" $'\e[200~ a\nb \e[201~'
k $'\x02' ' '; sleep 0.4; k "new tabb" "$BS"; k "$CL" "$CL"; k "zz" "$CBS"; sleep 0.3; check "Search Everywhere" "$(screen)" "› new tab"; check "and finds with all of it" "$(screen)" "New Tab"; k $'\e'
k 'echo fox-in-a-box; echo red-box' $'\r'; sleep 0.4; k $'\x02' /; k "fox-in box" "$CL" "$BS" "-a-"; sleep 0.3; check "the find bar" "$(screen)" "Find: fox-in-a-▏box"; check "finds it" "$(screen)" "/"; k $'\e'
k $'\x02' f; sleep 0.4; k "blue foxes" "$BS" "$BS" "$HOME_" "$CDEL" "red "; sleep 1.2; check "the search in files" "$(screen)" "› red fox"; check "finds with it" "$(screen)" "a.txt"; k $'\e'; k $'\e'
k $'\x02' A; sleep 0.6; k / "two one" "$CL" "$BS" "$BS" "n-"; sleep 0.3; check "the search of the inbox" "$(screen)" "/twn-▏one"; k $'\e' $'\x02' A; sleep 0.4
k $'\x02' ' '; sleep 0.3; k "ssh machines" $'\r'; sleep 0.4; k "add a" $'\r'; sleep 0.5; k "$ALL" "me far" "$CL" "at-"; sleep 0.3; check "a field of a form" "$(screen)" "me at-far"; k $'\t' "box" "$HOME_" "my-"; sleep 0.3; check "and the next one, which starts at its end" "$(screen)" "my-box"; k $'\e'
# Many lines: the editor.
inner open "$dir/one/a.txt" >/dev/null 2>&1 || true; k $'\x02' ' '; sleep 0.3; k "go to file" $'\r'; sleep 0.4; k "a.txt"; sleep 0.5; k $'\r'; sleep 0.8; k "$END_" "$CBS" "wolf" $'\x13'; sleep 0.6; check "the editor deletes words too" "$(cat "$dir/one/a.txt")" "red wolf"
exit $bad
