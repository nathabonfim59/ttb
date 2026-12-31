#!/usr/bin/env bash
# What is held over a tab of the strip on top until that one opens, also when it sleeps, through the terminal client.
# Usage: scripts/linger.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf"; export SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf"
outer() { TTB_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
echo '{"tab_bar_position": "top"}' > "$dir/conf/config.json"
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
screen() { outer capture $p; }
key() { outer send $p "$@"; sleep 0.3; }
m() { key $'\e[<'"$1;$2;$3$4"; }
front() { inner ls --json | grep -o '"active_tab":[0-9]*' | cut -d: -f2; }
last() { inner tab ls --json | grep -o '"id":[0-9]*' | tail -1 | cut -d: -f2; }
# The tab of every pane, in the order the panes were made.
homes() { inner pane ls --json | grep -o '"pane":[0-9]*\|"tab":[0-9]*' | cut -d: -f2 | paste -d' ' - - | sort -n | cut -d' ' -f2 | paste -sd' '; }
asleep() { inner pane ls --json | grep -c '"asleep":true'; }
# The column in the middle of a name on top.
col() { local r; r=$(screen | head -1); r=${r%%"$1"*}; echo $((${#r} + 3)); }
key "cd $dir; env -u TTB_PANE -u TTB_WS TTB_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.3
one=$(last); inner tab rename "$one" first >/dev/null; inner tab new >/dev/null; two=$(last); inner tab rename "$two" second >/dev/null; inner tab new >/dev/null; three=$(last); inner tab rename "$three" third >/dev/null; sleep 1.2
check "three tabs on top" "$(homes)" "$one $two $three"
hold() { m 0 "$(col "$1")" 1 M; m 32 $(($(col "$1") + 4)) 2 M; m 32 "$(col "$2")" 1 M; }
hold third first; sleep 1; check "a moment opens nothing" "$(front)" "$three"
sleep 2.8; check "three seconds open the tab" "$(front)" "$one"; check "and the card names it" "$(screen)" "third → first"
key $'\e'; sleep 0.6; check "Escape brings back the tab from before" "$(front)" "$three"; m 0 "$(col first)" 1 m
check "and nothing moved" "$(homes)" "$one $two $three"
inner tab sleep "@$two" >/dev/null; sleep 0.6; check "a tab sleeps" "$(asleep)" 1
hold third second; sleep 3.8; check "it wakes when something is held over it" "$(asleep) $(front)" "0 $two"
m 0 "$(col second)" 1 m; sleep 0.8; check "let go of there, it is a split of that tab" "$(homes)" "$one $two $two"
# The pane that came is in the right half. With Alt it is held by any of its cells.
m 8 70 10 M; m 40 60 8 M; m 40 "$(col first)" 1 M; sleep 3.8; check "a split opens a tab too" "$(front)" "$one"; m 8 "$(col first)" 1 m; sleep 0.8
check "and goes into it" "$(homes)" "$one $two $one"
exit $bad
