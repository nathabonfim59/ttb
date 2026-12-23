#!/usr/bin/env bash
# Tabs on top, the scrollbar, the sign of a zoomed pane, shortcuts within groups and a prefix of
# one's own, through the terminal client. Usage: scripts/strip.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf"; export SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf"
outer() { TTB59_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB59_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
echo '{"tab_bar_position": "top", "prefix": "ctrl-a"}' > "$dir/conf/config.json"
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
screen() { outer capture $p; }
key() { outer send $p "$@"; sleep 0.35; }
m() { key $'\e[<'"$1;$2;$3$4"; }
front() { inner ls --json | grep -o '"active_tab":[0-9]*' | cut -d: -f2; }
tabs() { inner ls --json | grep -o '"id":[0-9]*,"name"' | cut -d: -f2 | cut -d, -f1 | tr '\n' ' '; }
key "cd $dir; env -u TTB59_PANE -u TTB59_WS TTB59_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.3
key --key C-a; key c; sleep 0.5; key --key C-a; key ','; key 'second' --enter; sleep 0.8
check "tabs show on top, with a prefix of one's own" "$(screen | head -1)" "second"
check "and there is no sidebar" "$(screen | grep -c 'Agents')" 0
two=$(front); m 0 3 1 M; m 0 3 1 m; sleep 0.4; check "a click shows a tab" "$([ "$(front)" != "$two" ] && echo other)" other
c=$(screen | head -1 | grep -bo '+' | tail -1 | cut -d: -f1); m 0 $((c + 1)) 1 M; m 0 $((c + 1)) 1 m; sleep 0.6; check "the + opens one" "$(inner pane ls --json | grep -o '"tab":[0-9]*' | sort -u | wc -l)" 3
key --key C-a; key '%'; key --key C-a; key z; sleep 0.4
check "a zoomed pane says so" "$(screen | sed -n 2p)" "Zoomed · 2 of 2"
key --key C-a; key n; check "the zoom stays with its tab" "$(screen | sed -n 2p | grep -c Zoomed)" 0
key --key C-a; key p; check "and is there on the way back" "$(screen | sed -n 2p)" "Zoomed"
m 0 70 2 M; m 0 70 2 m; sleep 0.4; check "a click on the sign ends it" "$(screen | sed -n 2p | grep -c Zoomed)" 0
key --key C-a; key c; sleep 0.5; key 'seq 1 300' --enter; sleep 0.4
check "no scrollbar at the end" "$(screen | grep -c '▐')" 0
m 64 20 10 M; check "it shows while scrolling" "$(screen | grep -c '▐')" 1
b=$(screen | grep -n '▐' | cut -d: -f1); m 0 80 "$b" M; m 32 80 2 M; m 0 80 2 m
check "dragged to the top" "$(screen | sed -n 2,8p)" "seq 1 300"
sleep 1.6; check "it fades" "$(screen | grep -c '▐')" 0
# Other languages.
echo '{"gui_language": "zh-CN", "prefix": "ctrl-a"}' > "$dir/conf/config.json"; sleep 2.4
check "the interface in Chinese" "$(screen)" "终端  智能体"
key --key C-a; key ' '; key '拆分'; check "search finds the Chinese name" "$(screen)" "向右拆分"
key --key escape; key --key C-a; key ' '; key 'split ri'; check "and the English one" "$(screen)" "向右拆分"; key --key escape
echo '{"gui_language": "ru-RU", "prefix": "ctrl-a"}' > "$dir/conf/config.json"; sleep 2.4
key --key C-a; key ' '; sleep 0.3; check "and in Russian" "$(screen)" "Действия"; key --key escape
m 0 14 23 M; m 0 14 23 m; sleep 1; check "a click on the longer words of the switch" "$(screen | grep -c 'New Tab\|Новая вкладка')" 0
exit $bad
