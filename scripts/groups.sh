#!/usr/bin/env bash
# Pinned groups and the list of agents in the sidebar, through the terminal client.
# Usage: scripts/groups.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; export SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf"
outer() { TTB_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; mkdir "$dir/conf" "$dir/plain" "$dir/pinned" "$dir/bin"; echo '{}' > "$dir/conf/config.json"
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
printf '#!/bin/bash\nexec -a codex sleep 40\n' > "$dir/bin/codex"; chmod +x "$dir/bin/codex"
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
screen() { outer capture $p; }
key() { outer send $p "$@"; sleep 0.3; }
# Number of the first line of the screen with a text, from 1.
line() { screen | grep -n -m1 -- "$1" | cut -d: -f1; }
drag() { key $'\e[<0;5;'"$1"M; key $'\e[<0;5;'"$2"m; sleep 0.6; }
menu() { key $'\e[<2;5;'"$1"M; key "$2"; key --key enter; sleep 0.6; }
key "cd $dir/plain; env -u TTB_PANE -u TTB_WS PATH=$dir/bin:\$PATH TTB_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.3
key --key C-b; key ' '; key 'new group'; key --key enter; key 'Mine'; key --key enter; sleep 0.8
check "a group by name shows while empty" "$(screen)" "◆ Mine"
check "with a row to open a tab" "$(screen)" "+ New Tab"
drag "$(line plain)" "$(line '◆ Mine')"
check "a tab dragged onto it goes in" "$(inner ls --json)" '"name":"Mine"'
check "and the empty row goes" "$(screen | grep -c '+ New Tab')" 0
drag "$(line '◆ Mine')" "$(line '◆ Mine')"
check "a click on the header folds it" "$(screen)" "▸ Mine 1"
drag "$(line 'Mine 1')" "$(line 'Mine 1')"
check "and opens it again" "$(screen | grep -c '▸ Mine')" 0
key --key C-b; key ' '; key 'open folder as'; key --key enter; key "$dir/pinned"; key --key enter; sleep 0.8
check "a folder becomes a group" "$(screen)" "◆ pinned"
key "$(printf '\e[<0;5;%dM' "$(line '+ New Tab')")"; sleep 1.2
check "its row opens a tab in that folder" "$(inner pane ls --json)" "$dir/pinned\""
key "$(printf '\e[<0;5;%dm' 1)"
drag "$(line '◆ pinned')" "$(line '◆ Mine')"
check "headers change places" "$([ "$(line '◆ pinned')" -lt "$(line '◆ Mine')" ] && echo yes)" yes
check "an empty row stands between groups" "$(screen | sed -n "$(($(line '◆ Mine') - 1))p" | cut -c1-16 | tr -d ' ' | grep -c .)" 0
# While a button is down the thing goes with the pointer, and Escape puts it back.
hold() { key $'\e[<0;5;'"$1"M; key $'\e[<32;7;'"$2"M; }
order=$(inner tab ls --json); from=$(line '  plain'); to=$(line '◆ pinned'); hold "$from" "$to"
check "a tab that is held says where it goes" "$(screen)" "plain → pinned"; check "and marks it" "$(screen | sed -n "${to}p" | cut -c1-3)" "▌"
key --key escape; check "Escape puts it back" "$(screen | grep -c '→ pinned')" 0; key $'\e[<0;7;'"$to"m; sleep 0.4; check "and nothing moved" "$([ "$order" = "$(inner tab ls --json)" ] && echo same)" same
from=$(line '◆ Mine'); hold "$from" "$(line '◆ pinned')"; check "a group that is held shows where it lands" "$(screen | sed -n 1p)" "▔▔▔"; key $'\e[<32;7;'"$from"M; key $'\e[<0;7;'"$from"m; sleep 0.4
check "back on itself it isn't folded" "$(screen | grep -c '▸ Mine')" 0
drag "$(line '  pinned')" "$(line '  pinned')"
# The same with nothing but the mouse: rows of a menu are clicked, a click beside it closes it.
at() { local l; l=$(screen | grep -n -m1 -- "$1"); local n=${l%%:*} text=${l#*:}; local before=${text%%"$1"*}; key "$(printf '\e[<0;%d;%dM\e[<0;%d;%dm' $((${#before} + 2)) "$n" $((${#before} + 2)) "$n")"; sleep 0.5; }
key $'\e[<2;5;'"$(line '  plain')"M; check "a right click shows a menu" "$(screen)" "Move to Group…"
at 'Move to Group…'; check "a click on a row takes it" "$(screen)" "New Group…"
at 'New Group…'; key 'Clicked'; key --key enter; sleep 0.8; check "a group is made for a tab with the mouse" "$(screen)" "◆ Clicked"
check "and the tab is in it" "$(inner tab ls --json)" '"name":"Clicked"'
key $'\e[<2;5;'"$(line '  plain')"M; at 'Move to Group…'; at '│ Mine'; sleep 0.4; check "a click moves it to another" "$(inner tab ls --json | grep -c '"name":"Clicked"')" 0
key $'\e[<2;5;'"$(line '◆ Clicked')"M; key $'\e[<0;2;1M\e[<0;2;1m'; check "a click beside it closes the menu" "$(screen | grep -c 'Delete Group')" 0
key $'\e[<2;5;'"$(line '◆ Clicked')"M; at 'Delete Group'; check "and a click deletes a group" "$(screen | grep -c '◆ Clicked')" 0
menu "$(line '◆ Mine')" rename; key "Renamed"; key --key enter; sleep 0.6
check "the menu renames a group" "$(screen)" "◆ Renamed"
paint() { menu "$(line '◆ Renamed')" color; key "$1"; key --key enter; sleep 0.5; }
paint red; check "a group gets a color" "$(W=$(inner ws ls --json 2>/dev/null | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2) TTB_SOCKET="$dir/in/s.sock" python3 -I -c 'import json,os,socket
s = socket.socket(socket.AF_UNIX); s.connect(os.environ["TTB_SOCKET"]); s.settimeout(5); s.sendall(b"{\"id\":1,\"method\":\"ws.view\",\"params\":{\"ws\":\"%d\"}}\n" % int(os.environ["W"])); print(s.makefile().readline())')" '"color":"red"'
paint another; key '#12ab9'; key --key enter; sleep 0.4; check "what isn't one is said" "$(screen)" "a color looks like"
paint another; key '#12ab90'; key --key enter; sleep 0.5; check "or any other" "$(outer capture $p --ansi 2>/dev/null || screen)" "Renamed"
menu "$(line '◆ pinned')" delete
check "and deletes one" "$(screen | grep -c '◆ pinned')" 0
check "whose tabs stay" "$(inner server status)" "2 panes"
key 'codex' --enter; sleep 1.5
key --key C-b; key ' '; key 'tabs or agents'; key --key enter; sleep 0.8
check "the list of agents has the agent" "$(screen | sed 's/│.*//')" codex
check "and not the other tab" "$(screen | sed 's/│.*//' | grep -c '◆')" 0
g=$(inner tab ls --json | grep -o '"group":{"id":[0-9]*' | head -1 | grep -o '[0-9]*$'); [ -n "$g" ] || { inner tab ls --json; }
check "a tab goes into a group from the command line" "$(inner tab new --group "$g" >/dev/null; inner tab ls --json | grep -o "\"group\":{\"id\":$g," | wc -l | awk '{print ($1 > 1) ? "yes" : "no " $1}')" yes
# Two tabs in the group, in front the one that isn't its last: a new tab starts where the last is.
key --key C-b; key ' '; key 'tabs or agents'; key --key enter
mkdir "$dir/first" "$dir/last"; inner tab new --group "$g" --cwd "$dir/last" >/dev/null; f=$(inner tab new --group "$g" --cwd "$dir/first" | grep -o '@[0-9]*' | head -1)
inner tab move "$f" 0 >/dev/null; sleep 1.5
folders() { inner pane ls --json | grep -o "\"cwd\":\"$dir/$1\"" | wc -l; }
key --key C-b; key c; sleep 1.2; check "a new tab starts where the last one of its group is" "$(folders first) $(folders last)" "1 2"
echo '{"new_tab_group_folder":false}' > "$dir/conf/config.json"; sleep 2.5; key --key C-b; key p; sleep 0.6
key --key C-b; key c; sleep 1.2; check "or where the one in front is, by a setting" "$(folders first) $(folders last)" "2 2"
echo '{}' > "$dir/conf/config.json"; sleep 2
# More tabs than the sidebar has lines for: the wheel stops when the last is at the bottom.
for _ in $(seq 30); do inner tab new --cwd "$dir/plain" >/dev/null; done
inner tab rename "$(inner tab ls | grep -o '^@[0-9]*' | tail -1)" the-last >/dev/null; sleep 1.2
# What the list says, without the thumb that shows while it is scrolled.
bar() { screen | sed 's/│.*//; s/▐/ /'; }
check "the last of many tabs is in view, being in front" "$(bar)" the-last
key "$(for _ in $(seq 60); do printf '\e[<64;5;5M'; done)"; sleep 0.5; top=$(bar); check "from the top it is below the end" "$(grep -c the-last <<<"$top")" 0
key "$(for _ in $(seq 60); do printf '\e[<65;5;5M'; done)"; sleep 0.5; low=$(bar)
check "the wheel goes to it" "$low" the-last
check "and leaves the list full" "$(head -n "$(grep -n the-last <<<"$low" | cut -d: -f1)" <<<"$low" | grep -c '[^ ]')" "$(grep -c '[^ ]' <<<"$(head -n -2 <<<"$top")")"
key "$(for _ in $(seq 60); do printf '\e[<64;5;5M'; done)"; sleep 0.5; check "and back to the first" "$(bar)" "$top"
key --key C-b; key c; sleep 0.6; key --key C-b; key ','; key 'fresh-one' --enter; sleep 1.2; check "a new tab comes into view" "$(bar)" fresh-one
key "$(for _ in $(seq 60); do printf '\e[<64;5;5M'; done)"; sleep 1.2; check "and lets the list be turned away from it" "$(bar)" "$top"
key --key C-b; key p; sleep 0.6; key --key C-b; key n; sleep 0.6; check "until it is in front again" "$(bar)" fresh-one
echo '{"sidebar_group_mark":"bar"}' > "$dir/conf/config.json"; sleep 2.5; key "$(for _ in $(seq 60); do printf '\e[<64;5;5M'; done)"; sleep 0.5
check "a setting makes the mark of groups a bar at the edge" "$(bar)" "▌Renamed"
echo '{"sidebar_group_mark":"underline"}' > "$dir/conf/config.json"; sleep 2.5; check "or a line, with the name where it is without a mark" "$(bar | grep -c '^ Renamed') $(bar | grep -c '[◆▌]')" "1 0"
echo '{"sidebar_group_colors":false}' > "$dir/conf/config.json"; sleep 2.5; check "and another only takes the colors" "$(bar)" "◆ Renamed"
key $'\e[<2;5;'"$(line '◆ Renamed')"M; check "with none to choose in the menu" "$(screen | grep -c 'Color…')" 0; key --key Escape
inner server stop >/dev/null; sleep 0.5
check "groups are kept on disk" "$(grep -rhs '"groups"' "$dir" --include=layout.json)" '"name":"Renamed"'
check "with their color" "$(grep -rhs '"groups"' "$dir" --include=layout.json)" '"color":"#12ab90"'
exit $bad
