#!/usr/bin/env bash
# Files that are open with unsaved changes while they get another name or place in the tree: they are saved where they
# are now. In our own editor, and in Neovim where it is installed. Usage: scripts/moved.sh bin/ttb [nvim]
set -uo pipefail
here=$(realpath "$(dirname "$0")")
if [ $# = 1 ]; then "$0" "$1" own; a=$?; "$0" "$1" nvim; exit $((a + $?)); fi
if [ "$2" = nvim ]; then . "$here/nvims.sh"; conf ',"editor_neovim":true'; ins=I; else
    . "$here/inside.sh"; ins=
    soon() { for _ in $(seq 25); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.15; done; check "$1" "$s" "$2"; }
    open() { pre ' '; key 'go to file'; key --key enter; key "$1"; sleep 0.4; key --key enter; }
fi
add() { [ -z "$ins" ] && key --key home; key "$ins$1"; [ -z "$ins" ] || key --key escape; }
there() { for _ in $(seq 25); do [ "$(cat "$2" 2>/dev/null)" = "$3" ] && break; sleep 0.15; done; check "$2 $1" "$(cat "$2" 2>&1)" "$3"; }
mkdir -p w box; echo text > w/one.txt; echo rest > w/two.txt; git init -q .; ino=$(stat -c %i w/one.txt)
open 'one.txt'; soon "$2: it is open" "text"; add 'A'; soon "with a change" "●"
pre e; sleep 0.5; key m; key 'rename' --enter; key --key C-u; key 'uno.txt' --enter; sleep 0.8; key --key enter; sleep 0.5; soon "it is still the same text" "Atext"; key --key C-s
there "is saved under its new name" w/uno.txt "Atext"; check "and not under the old one" "$(ls w | tr '\n' ' ')" "two.txt uno.txt "; check "it is the same file on the disk" "$(stat -c %i w/uno.txt)" "$ino"
add 'B'; pre e; sleep 0.5; key --key C-x; for _ in 1 2 3 4 5 6; do key --key C-p; done; key --key C-v; sleep 1.2; check "ctrl-x and ctrl-v move it" "$(ls box)" uno.txt; key --key enter; sleep 0.5; soon "with its unsaved change" "BAtext"
key --key C-s; there "is saved where it is now" box/uno.txt "BAtext"; check "and not where it was" "$(ls w)" "two.txt"; check "still the same file" "$(stat -c %i box/uno.txt)" "$ino"
add 'C'; key --key C-s; there "can be saved again" box/uno.txt "CBAtext"
ln box/uno.txt hard; ln -s box/uno.txt soft; chmod 640 box/uno.txt; add 'D'; key --key C-s; there "is saved for its other names too" hard "DCBAtext"; check "a link to it stays one" "$(readlink soft)" box/uno.txt; check "its permissions stay" "$(stat -c %a box/uno.txt)" 640
pre e; sleep 0.5; key --key C-c; key --key C-v; sleep 1; check "a copy is a file of its own" "$([ "$(stat -c %i 'box/uno copy.txt')" != "$ino" ] && echo yes)" yes
open "soft"; sleep 0.8; add 'E'; key --key C-s; there "is saved through the link" box/uno.txt "EDCBAtext"; check "which is still one" "$(readlink soft)" box/uno.txt
exit $bad
