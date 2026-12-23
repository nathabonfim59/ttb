#!/usr/bin/env bash
# Drives the interactive client inside a pane of a second daemon and reads its screen back.
# Usage: scripts/attach.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; export SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf"
outer() { TTB59_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB59_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0
mkdir "$dir/conf"; echo '{"sidebar_collapsed": true}' > "$dir/conf/config.json"
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
outer send $p "env -u TTB59_PANE -u TTB59_WS TTB59_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.2
check "opens with a status line" "$(outer capture $p)" " main "
outer send $p 'echo typed-$((40+2))' --enter; sleep 0.6
check "typing reaches the shell" "$(outer capture $p)" typed-42
outer send $p --key C-b; outer send $p '%'; sleep 1
check "ctrl-b % draws a divider" "$(outer capture $p)" "│"
check "the panes share the width" "$(inner pane ls --json)" '"cols":40'
outer send $p --key C-b; outer send $p c; sleep 1
check "ctrl-b c opens a tab" "$(outer capture $p)" "[2]"
outer send $p --key C-b; outer send $p z; sleep 0.5
outer send $p --key C-b; outer send $p ' '; sleep 0.6
check "search everywhere opens" "$(outer capture $p)" "Actions"
outer send $p 'rename tab' --enter; sleep 0.3; outer send $p 'my-name' --enter; sleep 0.9
check "renames a tab" "$(inner ls --json)" '"name":"my-name"'
outer send $p 'echo needle-1; echo other' --enter; sleep 0.5
outer send $p --key C-b; outer send $p '/'; outer send $p 'NEEDLE'; sleep 0.4
check "finds text" "$(outer capture $p)" "2/2"
outer send $p --key escape; outer send $p --key C-b; outer send $p b; sleep 1.2
check "the sidebar takes its share" "$(inner pane ls --json)" '"cols":54'
first=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); order() { inner tab ls | awk 'NR>1{printf "%s ", $1}'; }
inner send $first "printf '\\a'" --enter; sleep 0.8; check "a tab in the back shows that something happened" "$(outer capture $p)" "•"
was=$(order); outer send $p $'\e[<0;5;2M'; sleep 0.2; outer send $p $'\e[<0;5;1m'; sleep 0.8
check "a tab is dragged to another place" "$(order)" "$(echo $was | awk '{print $2, $1}')"
check "looking at it clears the mark" "$(outer send $p --key C-b; outer send $p n; sleep 1; outer capture $p | grep -c '•')" 0
outer send $p --key C-b; outer send $p d; sleep 0.8
check "ctrl-b d leaves" "$(outer wait $p --until free --timeout 3 --json)" free
check "and the shells stay" "$(inner server status)" "3 panes"
exit $bad
