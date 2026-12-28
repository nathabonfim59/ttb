#!/usr/bin/env bash
# The open diff of a changed file goes along with what is staged of it, and a commit outlives the client that made it, through
# the terminal client in a scratch repository. Usage: scripts/goalong.sh bin/ttb
set -uo pipefail
. "$(dirname "$0")/inside.sh"
page() { key --key escape; key --key escape; pre g; key r; }
# Shows the page anew and goes to the row with that text; the list begins on the fifth line.
to() { page; local n; n=$(screen | grep -nF -- "$1" | head -1 | cut -d: -f1); [ -n "$n" ] || { echo "no row $1"; return; }; for _ in $(seq $((n - 5))); do outer send $p --key down; done; sleep 0.3; }
# The same without closing the diff that is open.
back() { pre g; local n; n=$(screen | grep -nF -- "$1" | head -1 | cut -d: -f1); for _ in $(seq $((n - 5))); do outer send $p --key down; done; sleep 0.5; }
# An open diff goes along with what is staged of its file: the words in its header say what it is now.
git init -q -b main; seq 1 40 > way.txt; git add way.txt; git commit -qm way; page_of() { screen | awk -F'│' '{ print $2 }'; }; top() { sleep 0.3; page_of | grep -m1 "▾ $1"; }; shows() { top "$1"; page_of | grep -m1 -F -- "$2"; }
printf 'fresh one\nfresh two\n' > fresh.txt; to '] ? fresh.txt'; key --key enter; back '] ? fresh.txt'; check "a new file" "$(shows fresh.txt 'fresh two')" "Stage File"
key s; check "is staged in its diff too" "$(shows fresh.txt 'fresh two')" "Unstage File"; check "with its lines" "$(shows fresh.txt 'fresh two')" "+ fresh two"; key s; check "and back" "$(top fresh.txt | grep -c Unstage) $(shows fresh.txt 'fresh two')" "0 "
key s; echo late >> fresh.txt; sleep 2.6; check "changed from outside it has both" "$(shows fresh.txt 'late')" "late"; check "and can be staged" "$(top fresh.txt | grep -c Unstage) $(top fresh.txt)" "0 "
git reset -q; rm fresh.txt; sleep 2.8; check "nothing left closes it" "$(page_of | grep -c '▾ fresh.txt')" 0
sed -i '20s/.*/twenty/' way.txt; to 'M way.txt'; key --key enter; back 'M way.txt'; check "a changed file" "$(shows way.txt twenty)" "Stage File"
key s; check "keeps its lines when it is staged" "$(shows way.txt twenty)" "+ twenty"; check "and says so" "$(top way.txt)" "Unstage File"; key s; check "and back" "$(top way.txt | grep -c Unstage) $(shows way.txt '+ twenty')" "0 "
key s; sed -i '35s/.*/later/' way.txt; key r; check "staged in part it shows both" "$(shows way.txt '+ twenty')$(shows way.txt '+ later')" "+ later"
key s; check "all of it" "$(top way.txt)" "Unstage File"; key s; check "none of it" "$(top way.txt | grep -c Unstage) $(shows way.txt '+ later')" "0 "
git add way.txt; sleep 2.6; check "staged by git itself" "$(top way.txt)" "Unstage File"; check "and its box has a tick" "$(screen | grep -F '] M way')" "[x]"; key --key up; key s; check "by the box of its heading" "$(top way.txt | grep -c Unstage) $(shows way.txt '+ later')" "0 "
check "the keys stayed in the list" "$(key s; git diff --cached --name-only)" way.txt; git commit -qm 'way done'; sleep 2.8; check "and it closes after the commit" "$(page_of | grep -c '▾ way.txt')" 0
# ttb is closed while git is at a commit.
echo closing >> way.txt; git add way.txt; printf '#!/bin/sh\nfor i in 1 2 3; do echo "step $i"; sleep 1; done; touch "$PWD/../hooked"\n' > .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit
page; key c; key 'Made without ttb'; key --key C-s; sleep 0.4; pre d; sleep 0.4; check "ttb is closed" "$(screen | grep -c 'Commit message\|Made without')" 0; sleep 3.4
check "the commit is made all the same" "$(git log -1 --format=%s) $(ls ../hooked) $(git status --porcelain way.txt)" "Made without ttb ../hooked "; check "with no lock left" "$(ls .git/*.lock 2>/dev/null | wc -l)" 0
exit $bad
