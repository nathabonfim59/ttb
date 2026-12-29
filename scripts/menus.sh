#!/usr/bin/env bash
# Menus without a field, going to a file, and fields that say what is wrong. Usage: scripts/menus.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
raw() { for x in "$@"; do outer send $p "$x" >/dev/null; sleep 0.2; done; sleep 0.3; }
# A press of the right button in a cell, counted from 1.
right() { raw $'\e['"<2;$1;$2M" $'\e['"<2;$1;$2m"; }
row_of() { screen | grep -nF -- "$1" | head -1 | cut -d: -f1; }
everywhere() { pre ' '; key "$1" --enter; }
git init -q -b main .; mkdir -p src/total src/cart; for f in src/total/index.ts src/cart/subtotal.ts src/cart/total.ts; do echo x > $f; done
printf 'Coupon one\ncoupons two\na coupon three\n' > notes.txt; git add -A; git commit -qm one; echo y >> src/cart/total.ts

# The outer terminal never says where the pointer is, so nothing may wait for it to leave a row.
inner tab rename "$(inner tab ls --json | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)" 'a tab whose name has far more words than fit there' >/dev/null; sleep 1.2; was=$(screen)
right 5 "$(row_of 'a tab whos…')"; check "a tab has a menu" "$(screen)" "Rename…"; sleep 0.6; key --key escape; sleep 1.2
check "its card doesn't stay when that closes" "$(diff <(echo "$was") <(screen) && echo same)" "same"

right 5 30; s=$(screen); check "a short menu has its entries" "$s" "New Tab With…"; check "and no field" "$(grep -c '›' <<< "$s")" 0
check "a line between its groups" "$(grep -A3 'New Tab With' <<< "$s")" "────"
raw $'\e[F'; raw $'\r'; check "End and Enter take the last entry" "$(screen)" "older"; key --key escape
right 5 30; key 'group'; s=$(screen); check "typing still filters" "$(grep -c 'New Tab With' <<< "$s")" 0; check "in a field" "$s" "› group"; key --key escape
right 5 33; check "a menu far down is whole" "$(screen)" "Open Folder as Group…"; key --key escape
pre e; key m; s=$(screen); check "what deletes is last" "$(grep -A1 'Delete…' <<< "$s" | tail -1)" "╰"; key --key escape; key --key escape

everywhere 'go to file'; s=$(screen); check "going to a file says what the keys do" "$s" "Alt-Enter open beside"; check "and how many there are" "$s" "4 files"
key 'total'; s=$(screen); check "the name comes first, then its folder" "$s" "total.ts  src/cart"; check "with git's mark" "$(grep 'total.ts  src/cart' <<< "$s" | head -1)" "M"
at=$(row_of ' total.ts  src/cart'); below=$(row_of 'subtotal.ts  src/cart'); last=$(row_of 'index.ts  src/total'); check "names before folders, beginnings before the middle" "$((at < below && below < last))" 1
key 'zz'; check "nothing matches" "$(screen)" "Nothing matches"; key --key escape
# All at once: the keys are there before the files are.
pre ' '; key 'go to file'; outer send $p $'\rsubtotal\r'; sleep 1; check "an early Enter waits for the files" "$(screen)" "src/cart/subtotal.ts"
everywhere 'go to file'; key 'index'; raw $'\e\r'; s=$(screen); check "Alt-Enter opens beside" "$s" "index.ts ×"; check "with the other still there" "$s" "subtotal.ts ×"
raw $'\e'; raw $'\e'; raw $'\e'

inner open notes.txt >/dev/null 2>&1; everywhere 'go to file'; s=$(screen); check "what was used lately is first" "$(($(grep -nF 'index.ts  src/total' <<< "$s" | cut -d: -f1) < $(grep -nF ' total.ts  src/cart' <<< "$s" | cut -d: -f1)))" 1; key 'notes' --enter
raw $'\x06'; check "finding in a file has its switches" "$(screen)" "Aa"; key 'coupon'; raw $'\ec'; raw $'\r'; check "match case" "$(screen)" "2:1"
raw $'\x06'; raw $'\x15'; key 'coupon'; raw $'\ew'; raw $'\r'; check "whole words" "$(screen)" "3:3"
raw $'\x06'; raw $'\ec' $'\ew' $'\er'; raw $'\x15'; key 'coup('; raw $'\r'; check "a wrong expression says what is wrong" "$(screen)" "a ( has no ) that closes it"
raw $'\x15'; check "until one types on" "$(screen | grep -c 'that closes it')" 0; key '^C.*e$'; raw $'\r'; check "a regular expression" "$(screen)" "1:1"
raw $'\x07'; key 'abc'; raw $'\r'; check "a line is a number" "$(screen)" "a line is a number, like 12 or 12:5"
raw $'\e'; raw $'\e'
# A question has buttons: letters are no answer, neither is a click beside it, and Enter keeps things.
cat > hold.sh <<< 'exec sleep 60'; key 'sh hold.sh' --enter; n=$(inner pane ls | grep -c .); everywhere 'close tab'; s=$(screen); check "a question says what is asked" "$s" "Close the tab?"; check "and what comes of it" "$s" "still running there"; check "without a field" "$(grep -c 'Type to search\|›' <<< "$s")" 0
key 'yes'; raw $'\e[<0;2;2M' $'\e[<0;2;2m'; check "letters and clicks beside it are no answer" "$(screen)" "Close anyway"
raw $'\r'; s=$(screen); check "Enter keeps it" "$(grep -c 'Close anyway' <<< "$s")" 0; check "and the tab is there" "$(inner pane ls | grep -c .)" "$n"
exit $bad
