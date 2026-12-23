#!/usr/bin/env bash
# Pinned groups and the list of agents in the sidebar, through the terminal client.
# Usage: scripts/groups.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; export SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf"
outer() { TTB59_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB59_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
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
key "cd $dir/plain; env -u TTB59_PANE -u TTB59_WS PATH=$dir/bin:\$PATH TTB59_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.3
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
menu "$(line '◆ pinned')" delete
check "and deletes one" "$(screen | grep -c '◆ pinned')" 0
check "whose tabs stay" "$(inner server status)" "2 panes"
key 'codex' --enter; sleep 1.5
key --key C-b; key ' '; key 'tabs or agents'; key --key enter; sleep 0.8
check "the list of agents has the agent" "$(screen | sed 's/│.*//')" codex
check "and not the other tab" "$(screen | sed 's/│.*//' | grep -c '◆')" 0
g=$(inner tab ls --json | grep -o '"group":{"id":[0-9]*' | head -1 | grep -o '[0-9]*$'); [ -n "$g" ] || { inner tab ls --json; }
check "a tab goes into a group from the command line" "$(inner tab new --group "$g" >/dev/null; inner tab ls --json | grep -o "\"group\":{\"id\":$g," | wc -l | awk '{print ($1 > 1) ? "yes" : "no " $1}')" yes
inner server stop >/dev/null; sleep 0.5
check "groups are kept on disk" "$(grep -rhs '"groups"' "$dir" --include=layout.json)" '"name":"Renamed"'
exit $bad
