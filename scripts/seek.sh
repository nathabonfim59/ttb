#!/usr/bin/env bash
# The Files and Search pages: git's marks, menus, hidden files, going to a file, and searching as you
# type. Usage: scripts/seek.sh bin/ttb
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
to "  c.txt"; key m; key 'rename' --enter; key --key C-u; key 'a.txt' --enter; check "nothing is replaced" "$(screen) $(cat src/a.txt)" "a.txt is already there"
key x; check "which is said until the name is another one" "$(screen | grep -c 'already there')" 0; key --key C-u; key 'a/b'; check "a name that can't be is told too" "$(screen)" "A name can't have / in it"
key --enter; check "and isn't taken" "$(ls src | tr '\n' ' ')" "a.txt box c.txt deep "; key --key escape; check "escape leaves everything as it was" "$(ls src | tr '\n' ' ')$(screen | grep -c "can't have")" "a.txt box c.txt deep 0"
to "  c.txt"; key m; key 'rename' --enter; key 'd'; check "the name is typed over, not its ending" "$(screen)" " d.txt"; key --key escape
# A link that leads nowhere and a file that came a moment ago are there as well.
ln -s nowhere src/gone.txt; key r; to "  c.txt"; key m; key 'rename' --enter; echo late > src/late.txt; key --key C-u; key 'late.txt' --enter; check "nor what came since" "$(cat src/late.txt) $(ls src/c.txt)" "late src/c.txt"; check "and it says so" "$(screen)" "already there"
key --key C-u; key 'gone.txt' --enter; check "nor a link that leads nowhere" "$(readlink src/gone.txt) $(ls src/c.txt)" "nowhere src/c.txt"; key --key escape; rm src/gone.txt src/late.txt; key r
to "  c.txt"; key m; key 'delete' --enter; key 'yes' --enter; check "deleting isn't what Enter does" "$(ls src)" c.txt; to "  c.txt"; key m; key 'delete' --enter; key --key right; key --key enter; check "its button does" "$(ls src | grep -c c.txt)" 0
# Copy, cut and paste.
printf 'one\n' > src/twin.md; mkdir -p src/pack/in; echo x > src/pack/in/x.txt; echo y > src/pack/y.txt; key r; to "  twin.md"; key --key C-c; key --key C-v; sleep 0.8; check "ctrl-c and ctrl-v make a copy beside it" "$(cat 'src/twin copy.md')$(screen)" "one"; check "which is shown" "$(screen)" "twin copy.md"
key --key C-v; sleep 0.8; check "and another one" "$(ls src)" "twin copy 2.md"
to "▸ box"; key --key C-v; sleep 0.8; check "on a folder it goes into it, with its own name" "$(ls src/box)" "twin.md"
to "▸ pack"; key --key C-c; key --key C-v; sleep 0.8; check "a folder goes with all that is in it" "$(cat 'src/pack copy/in/x.txt')" x
to "▸ pack copy"; key --key C-x; key --key escape; key --key C-v; sleep 0.8; check "escape forgets what was cut" "$(ls -d 'src/pack copy') $(screen)" "No file was copied yet"
to "  twin copy 2.md"; key --key C-x; to "▾ box"; key --key C-v; sleep 0.8; check "ctrl-x and ctrl-v move it" "$(ls src/box | tr '\n' ' ')$(ls src | grep -c 'copy 2')" "twin copy 2.md twin.md 0"
to "    twin.md"; key --key C-x; to "  twin.md"; echo late > src/twin.md; key --key C-v; sleep 0.8; check "what is there isn't replaced" "$(cat src/twin.md src/box/twin.md | tr '\n' ' ')$(screen)" "late one "; key --key escape; pre e
to "  a.txt"; key m; check "the menu has them" "$(screen)" "Duplicate"; key 'duplicate' --enter; sleep 0.8; check "and duplicates at once" "$(cat 'src/a copy.txt')" "needles"; check "no leftovers" "$(ls -A src src/box | grep -c '^.ttb')" 0
rm -r src/pack "src/pack copy" src/box/* src/twin* "src/a copy.txt"; key r
key /; key 'deepb' --enter; check "going to a file" "$(screen)" "src/deep/b.txt"
# The tree goes along with the file in front, and the shell keeps its keys. An empty folder says so.
key --key escape; key --key escape; pre e; key r; to "▾ src"; key --key enter; check "a folder folds" "$(screen | grep -c 'a.txt')" 0; key --key escape
pre e; key /; key 'deepb' --enter; check "the folders above the file in front open" "$(screen | grep -A9 '▾ src')" "b.txt"; key --key escape
mkdir -p one/two/three/empty; mkdir one/two/three/other; echo x > one/two/three/other/x.txt; pre e; key r; to "one/two/three"; check "folders with one folder in them share a row" "$(screen)" "▸ one/two/three"
key --key enter; to "▸ empty"; key --key enter; check "an empty folder says that it is" "$(screen)" "Empty"
to "▾ one/two/three"; key m; key 'new file' --enter; key 'in three.txt' --enter; check "what is new is made in the last of them" "$(ls one/two/three)" "in three.txt"; key --key escape
pre e; key r; to "▾ one/two/three"; key m; key 'rename' --enter; key 'four' --enter; check "and another name is for that one" "$(ls one/two)$(ls one)" "fourtwo"; check "which stays open" "$(screen)" "▾ one/two/four"
echo '{"files_join_folders": false}' > "$dir/conf/config.json"; sleep 2.4; check "a setting gives each a row" "$(screen)" "▾ two"; echo '{}' > "$dir/conf/config.json"; sleep 2.4; key --key escape
pre f; key 'needle'; sleep 0.6; check "searches as you type" "$(screen)" "2: needles"; check "with a count for each file" "$(screen)" "▾ src/a.txt 2"
check "hidden and ignored files are left out" "$(screen | grep -c 'env\|skip.log')" 0
esc() { outer send $p "$(printf '\033')$1"; sleep 0.8; }
esc w; check "whole words" "$(screen | grep -c needles)" 0; esc w; esc c; check "match case" "$(screen | grep -c 'let Needle')" 0; esc c
key --key C-u; key 'need.*1'; esc r; check "regular expressions" "$(screen)" "1: let Needle = 1"; key --key C-u; key 'need('; sleep 0.6; check "a wrong one says why" "$(screen)" "a ( has no ) that closes it"; esc r
key --key C-u; key 'needle'; sleep 0.6; key --key down; key --key enter; check "a file folds" "$(screen)" "▸ src/a.txt 2"; key --key enter; key --key down --key down; key --key enter
check "a match opens in the editor" "$(screen)" "src/a.txt"; key 'X'; check "with the cursor on it" "$(screen)" "Xneedles"
exit $bad
