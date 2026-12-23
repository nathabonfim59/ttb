#!/usr/bin/env bash
# The Changes page filtered and as a tree, through the terminal client. Usage: scripts/changes.sh bin/ttb59
set -uo pipefail
. "$(dirname "$0")/inside.sh"
git init -q -b main; git commit -q --allow-empty -m first
page() { key --key escape; key --key escape; pre g; key r; }
down() { for _ in $(seq "$1"); do outer send $p --key down; done; sleep 0.3; }
mkdir -p deep/er; echo 1 > deep/er/one.txt; echo 2 > deep/er/two.txt; echo 3 > top.txt; page; check "changes are a list" "$(screen)" "? deep/er/one.txt"
key /; key 'two' --enter; sleep 0.3; check "a filter leaves some" "$(screen | grep -c '? deep/er/one.txt\|top.txt') $(screen)" "0 "; check "and says of how many" "$(screen)" "1/3"; page; down 2; n=$(screen | grep -n '/ two' | head -1 | cut -d: -f1); page; down $((n - 3)); key --key enter; check "enter takes it away" "$(screen)" "top.txt"
key t; sleep 0.4; check "the tree" "$(screen)" "▾ deep/er"; check "with names alone" "$(screen)" "? one.txt"; n=$(screen | grep -n 'deep/er' | head -1 | cut -d: -f1); page; down $((n - 3)); key --key enter; check "a folder folds" "$(screen | grep -c 'one.txt') $(screen)" "0 "; check "and says so" "$(screen)" "▸ deep/er"
key s; sleep 0.3; check "s stages a folder" "$(git status --porcelain | tr '\n' ' ')" "A  deep/er/one.txt A  deep/er/two.txt ?? top.txt"
exit $bad
