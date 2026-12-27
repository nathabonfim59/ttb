#!/usr/bin/env bash
# The editor: several files and several cursors, replacing, names, whole lines, encodings, an
# .editorconfig and saving under another name. Usage: scripts/writing.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
git init -q -b main .
printf 'fn one() {\n    cat(1)\n}\n\nfn two() {\n    cat(2)\n    cat(3)\n}\n' > a.rs; printf 'second file\n' > b.txt; printf 'caf\xe9 \x80 5\n' > old.txt
printf 'root = true\n[*]\nindent_size = 2\ntrim_trailing_whitespace = true\n' > .editorconfig
i=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
# Prints a name and clicks it with Ctrl, which opens the file.
open() { inner send "$i" "clear; echo $1" --enter; sleep 0.5; local n; n=$(screen | grep -n -- "$1" | grep -v echo | head -1); local text=${n#*:}; local before=${text%%"$1"*}
  outer send $p "$(printf '\e[<16;%d;%dM\e[<16;%d;%dm' $((${#before} + 2)) "${n%%:*}" $((${#before} + 2)) "${n%%:*}")"; sleep 0.8; }
save() { key --key C-s; sleep 0.2; }
open ./a.rs; place() { echo "$(screen | head -1 | grep -o "[a-z]*\.[a-z][a-z]*" | tail -1) $(screen | tail -1 | grep -o " [0-9]*:[0-9]* ")"; }; check "a file opens" "$(place)" "a.rs  1:1 "
key --key C-t; s=$(screen); check "its names are listed" "$s" "fn two()"; key 'two' --enter; check "and gone to" "$(place)" "a.rs  5:1 "
key --key C-g; key '2:5' --enter; check "a line and column" "$(place)" " 2:5 "
key --key C-d; key --key C-d; key --key C-d; key 'dog'; save; check "three cursors type the same" "$(grep -c 'dog(' a.rs) $(grep -c 'cat(' a.rs)" "3 0"
key --key escape; key --key C-z; save; check "undone as one" "$(grep -c 'cat(' a.rs)" 3
key --key C-r; key 'cat' --key tab; key 'cow' --enter; save; check "all are replaced" "$(grep -c 'cow(' a.rs)" 3; key --key C-z
key --key C-g; key 2 --enter; key $'\x1f'; save; check "a line becomes a comment" "$(sed -n 2p a.rs)" "    // cat(1)"; key $'\x1f'; save; check "and is none again" "$(sed -n 2p a.rs)" "    cat(1)"
key $'\e[1;3B'; save; check "a line moves down" "$(sed -n 3p a.rs)" "    cat(1)"; key $'\e[1;3A'; key --key C-k; save; check "and is deleted" "$(grep -c 'cat(1)' a.rs)" 0; key --key C-z; save
key --key C-g; key 1 --enter; key --key tab; key '  '; save; check "tab goes by .editorconfig" "$(head -1 a.rs | cat -A)" "    fn one"; key $'\e[F'; key '   '; save; check "and so do spaces at the end" "$(head -1 a.rs)|" "{|"; key $'\e[H'; key --key delete --key delete --key delete --key delete; save
key --key C-f; key 'cat' --enter; check "searching counts" "$(screen)" "of 3"; key $'\eOR'; check "f3 goes on" "$(screen)" "2 of 3"; key $'\e[1;2R'; check "and back" "$(screen)" "1 of 3"
# Another file beside it, with changes in the first.
key 'zz'; pre .; sleep 0.3; open ./b.txt; s=$(screen); check "another file opens beside it" "$s" "second file"; check "the one before stays, unsaved" "$s" "a.rs ●"
# The end of each tab closes it: at once, or after a question when something would be lost.
shut() { local n q; n=$(screen | head -1); q=${n%%"$1"*}; key "$(printf '\e[<0;%d;1M\e[<0;%d;1m' $((${#q} + ${#1})) $((${#q} + ${#1})))"; }
shut 'a.rs ●'; s=$(screen); check "its dot asks before closing it" "$s" "a.rs has unsaved changes"; check "and can save it first" "$s" "Save and Close"; key --key enter; check "enter keeps it" "$(screen | head -1)" "a.rs ●"
shut 'b.txt ×'; check "one without changes closes, and the other stays in front" "$(screen | head -1 | grep -c 'b.txt ×') $(screen | grep -c 'fn two')" "0 1"; pre .; sleep 0.3; open ./b.txt
key $'\e[5;3~'; check "alt and page up goes back" "$(screen)" "fn two"; check "with what was typed" "$(screen)" "zz"; save; key --key escape; check "closing shows the other" "$(screen)" "second file"
key $'\es'; key --key C-u; key 'sub.txt' --enter; check "saved under another name" "$(cat sub.txt)" "second file"; check "which is open now" "$(screen | head -1)" "sub.txt"
key $'\es'; key --key C-u; key 'b.txt' --enter; check "not over a file without asking" "$(screen)" "b.txt is there already"; key --key escape
key --key escape; open ./old.txt; s=$(screen); check "old encodings are read" "$s" "café € 5"; check "and named" "$s" "windows-1252"; key 'é'; save; check "and written as they were" "$(od -An -tx1 old.txt | tr -d '\n')" "e9 63 61 66 e9 20 80 20 35 0a"
key '日'; save; check "what it doesn't have is refused" "$(screen)" "can't be written as windows-1252"; key --key C-z; key --key escape --key escape
# What the title says is done by a click there, too.
# Wide enough for all the hints beside a long name.
sized() { python3 -I -c 'import socket, sys; s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); s.settimeout(5); s.sendall(b"{\"id\":1,\"method\":\"pane.resize\",\"params\":{\"pane\":%s,\"rows\":36,\"cols\":%s}}\n" % (sys.argv[2].encode(), sys.argv[3].encode())); s.recv(4096)' "$dir/out/s.sock" "${p#%}" "$1"; sleep 0.6; }
key --key enter; sized 200; open ./b.txt; key 'cc'; n=$(screen | head -1); q=${n%%"^S save"*}; key "$(printf '\e[<0;%d;1M\e[<0;%d;1m' $((${#q} + 4)) $((${#q} + 4)))"; check "a click on a hint does it" "$(cat b.txt)" "ccsecond file"
n=$(screen | head -1); q=${n%%"^F find"*}; key "$(printf '\e[<0;%d;1M\e[<0;%d;1m' $((${#q} + 4)) $((${#q} + 4)))"; check "and another asks" "$(screen)" "Find in this file"; key --key escape --key escape; sized 140
# Marks for what git doesn't have yet.
printf 'one\ntwo\nthree\nfour\n' > g.txt; git add g.txt; git commit -qm g; printf 'one\nTWO\nthree\nfour\nfive\n' > g.txt
key --key enter; open ./g.txt; s=$(screen); check "a changed line is marked" "$s" "▎TWO"; check "a new one as well" "$s" "▎five"; check "and the others aren't" "$(grep -c '▎three' <<<"$s")" 0
key $'\e[18~'; check "f7 goes to a change" "$(screen | tail -1)" " 2:1 "; key $'\e[18~'; check "and to the next" "$(screen | tail -1)" " 5:1 "; key $'\e[18~'
n=$(screen | grep '▎TWO'); q=${n%%"▎TWO"*}; key "$(printf '\e[<0;%d;3M\e[<0;%d;3m' $((${#q} + 1)) $((${#q} + 1)))"; check "a click on the mark shows what was there" "$(screen)" "−  two"
key --key enter; save; check "and puts it back" "$(sed -n 2p g.txt)" two; check "without its mark" "$(screen | grep -c '▎two')" 0; key --key escape
# One click in the tree previews a file, in a tab that has none open yet.
soon() { for _ in $(seq 15); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
top() { screen | head -1; }
spot() { local n q; n=$(screen | grep -n -- " $1" | tail -1); q=${n#*:}; q=${q%%" $1"*}; echo "$((${#q} + 2));${n%%:*}"; }
click() { local at; at=$(spot "$1"); key "$(for _ in $(seq "${2:-1}"); do printf '\e[<0;%sM\e[<0;%sm' "$at" "$at"; done)"; sleep 0.3; }
pre c; pre e; soon "the tree is there" "old.txt"
click sub.txt; soon "one click opens a file" "second file"; click g.txt; soon "and another one" "three"; check "in its place" "$(top | grep -c sub.txt)" 0
click b.txt 2; soon "two clicks keep one" "second file"; check "which took the place as well" "$(top | grep -c g.txt)" 0; click g.txt; soon "so the next is beside it" "b.txt × │ g.txt"
key 'k'; sleep 0.3; click sub.txt; soon "a change keeps one too" "g.txt ● │ sub.txt"; check "in all three" "$(top)" "b.txt × │ g.txt ● │ sub.txt"
# The one in front is dragged before the first, and back again with Escape on the way.
col() { local q; q=$(top); q=${q%%" $1"*}; echo $((${#q} + 2)); }
from=$(col sub.txt); to=$(($(col b.txt) - 1)); key "$(printf '\e[<0;%d;1M\e[<32;%d;1M' "$from" "$to")"; check "a line shows where a tab lands" "$(top)" "│b.txt"; key --key escape; key "$(printf '\e[<0;%d;1m' "$to")"; check "escape stops it" "$(top)" "b.txt × │ g.txt ● │ sub.txt"
key "$(printf '\e[<0;%d;1M\e[<32;%d;1M\e[<0;%d;1m' "$from" "$to" "$to")"; check "a tab is dragged to another place" "$(top)" "sub.txt × │ b.txt × │ g.txt ●"
click '▾'; soon "a list has all open files" "Open Files"; check "with those that changed" "$s" "g.txt ●"; key --key escape
n=$(screen | tail -1); q=${n%% 1:1 *}; key "$(printf '\e[<0;%d;36M\e[<0;%d;36m' $((${#q} + 3)) $((${#q} + 3)))"; check "a click on the place asks for a line" "$(screen)" "Go to line"; key --key escape
exit $bad
