#!/usr/bin/env bash
# The page of all commits: searching them, the files of a commit, branches that were squashed into the
# main one, what moves in the meantime, many commits, and the history of a file.
# Usage: scripts/history.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
# Runs an action by its name.
act() { pre ' '; key "$1"; key --key enter; }
git init -q -b main; echo one > a.txt; git add a.txt; git commit -qm first; echo two > b.txt; git add b.txt; git commit -qm second
git checkout -qb side; echo pick > p.txt; git add p.txt; git commit -qm picked; git checkout -q main; echo main > a.txt; git commit -qam ours
act 'commit history'; check "both branches show" "$(screen)" "picked"
key /; key 'pick'; sleep 1; check "a search finds the commit" "$(screen)" "picked"; check "and no other" "$(screen | grep -c ' second ')" 0
key --key C-u; key 'file:p.txt'; sleep 1; check "by a file" "$(screen)" "picked"; check "only that" "$(screen | grep -c ' second ')" 0
key --key C-u; key "$(git rev-parse --short main~1)"; sleep 1; check "by its SHA" "$(screen)" "second"; check "alone too" "$(screen | grep -c ' picked ')" 0
key --key C-u; key 'pick'; sleep 1; key --key enter; sleep 0.4; check "with its details" "$(screen)" "p.txt"; key --key Tab; key --key enter; sleep 0.5; check "whose files open" "$(screen)" "+ pick"; key --key escape; sleep 0.3; check "and lead back" "$(screen)" "All Branches"; key --key Left
key --key escape; key --key escape
git checkout -q main; git checkout -qb squashed; echo q1 > q.txt; git add q.txt; git commit -qm half-one; echo q2 >> q.txt; git commit -qam half-two; git checkout -q main; git merge -q --squash squashed >/dev/null; git commit -qm 'both halves'
act 'commit history'; sleep 1.5; check "a branch that was squashed in is folded" "$(screen | grep -c half-two)" 0; check "and counted" "$(screen)" "1 merged"; key b; check "until one asks for it" "$(screen)" "half-two"
git commit -q --allow-empty -m from-outside; sleep 4; check "the page sees what others do" "$(screen)" "from-outside"; key --key escape
git mv q.txt r.txt; git commit -qm moved; act 'go to file'; key 'r.txt'; key --key enter; act 'file history'; sleep 0.6; s=$(screen); check "a file has a history" "$s" "both halves"; check "also from before it was renamed" "$s" "moved"; check "and nothing else" "$(grep -c from-outside <<<"$s")" 0
key --key down; key --key enter; sleep 0.5; check "with what a commit did to it" "$(screen)" "+ q2"; key --key escape
# More commits than are read at first: the end of the list reads on.
{ for i in $(seq 700); do m="number $i."; printf 'commit refs/heads/many\ncommitter t <t@localhost> %s +0000\ndata %s\n%s\n\n' $((1600000000 + i * 3000)) ${#m} "$m"; done; } | git fast-import --quiet; git checkout -q -f many
key --key escape; act 'commit history'; key a; for _ in 1 2 3; do key --key end; sleep 0.6; done; check "the last of many commits" "$(screen)" "number 1."
check "nobody crashed" "$(screen)" "History"
exit $bad
