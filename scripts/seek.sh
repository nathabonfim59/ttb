#!/usr/bin/env bash
# The Files and Search pages: git's marks, menus, hidden files, going to a file, and searching as you
# type. Usage: scripts/seek.sh bin/ttb59
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
# Moves to the row of the panel that shows a text, from its top.
to() { local n; key --key C-p --key C-p --key C-p --key C-p --key C-p --key C-p --key C-p --key C-p --key C-p; n=$(screen | grep -nF "$1" | head -1 | cut -d: -f1); for _ in $(seq $((n - 3))); do outer send $p --key down; done; sleep 0.3; }
git init -q -b main .; mkdir -p src/deep; printf 'let Needle = 1\nneedles\nother\n' > src/a.txt; echo 'needle here' > src/deep/b.txt; echo quiet > c.txt; echo needle > .env; echo needle > skip.log; echo '*.log' > .gitignore
git add -A; git commit -qm one; echo more >> src/deep/b.txt; echo n > new.txt
pre e; check "git's marks" "$(screen | grep new.txt)" "new.txt ?"; check "hidden files are hidden" "$(screen | grep -c gitignore)" 0
key .; check "until . shows them" "$(screen)" ".gitignore"; check "which is kept" "$(cat "$dir/conf/config.json")" '"files_show_hidden": true'; key .
to "▸ src"; key --key enter; check "a folder opens" "$(screen)" "a.txt"
key m; check "a row has a menu" "$(screen)" "New File…"; key 'new file' --enter; key 'made.txt' --enter; check "a new file" "$(ls src)" made.txt; check "opens" "$(screen)" "src/made.txt"
key --key escape; pre e; key r; to "made.txt"; key m; key 'rename' --enter; check "its name is offered" "$(screen)" "made.txt"; key --key C-u; key 'c.txt' --enter; check "renamed" "$(ls src)" "c.txt"
to "src"; key m; key 'new folder' --enter; key 'box' --enter; check "a new folder" "$(ls -d src/box)" src/box
to "  c.txt"; key m; key 'rename' --enter; key --key C-u; key 'a.txt' --enter; check "nothing is replaced" "$(screen) $(cat src/a.txt)" "already there"
to "  c.txt"; key m; key 'delete' --enter; key 'no' --enter; check "deleting needs a yes" "$(ls src)" c.txt; to "  c.txt"; key m; key 'delete' --enter; key 'yes' --enter; check "and then does" "$(ls src | grep -c c.txt)" 0
key /; key 'deepb' --enter; check "going to a file" "$(screen)" "src/deep/b.txt"
key --key escape; pre f; key 'needle'; sleep 0.6; check "searches as you type" "$(screen)" "2: needles"; check "with a count for each file" "$(screen)" "▾ src/a.txt 2"
check "hidden and ignored files are left out" "$(screen | grep -c 'env\|skip.log')" 0
esc() { outer send $p "$(printf '\033')$1"; sleep 0.8; }
esc w; check "whole words" "$(screen | grep -c needles)" 0; esc w; esc c; check "match case" "$(screen | grep -c 'let Needle')" 0; esc c
key --key C-u; key 'need.*1'; esc r; check "regular expressions" "$(screen)" "1: let Needle = 1"; key --key C-u; key 'need('; sleep 0.6; check "a wrong one says why" "$(screen | grep -ci 'unmatched\|parenthes')" 1; esc r
key --key C-u; key 'needle'; sleep 0.6; key --key down; key --key enter; check "a file folds" "$(screen)" "▸ src/a.txt 2"; key --key enter; key --key down --key down; key --key enter
check "a match opens in the editor" "$(screen)" "src/a.txt"; key 'X'; check "with the cursor on it" "$(screen)" "Xneedles"
exit $bad
