#!/usr/bin/env bash
# Tabs and groups of repositories dragged in the sidebar, and what shows while they are held, through the terminal
# client. Usage: scripts/dragged.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; export SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf"
outer() { TTB_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; mkdir "$dir/conf"; echo '{}' > "$dir/conf/config.json"
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
for r in one two three; do mkdir "$dir/$r"; git -C "$dir/$r" init -q -b master; done
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
screen() { outer capture $p; }
key() { outer send $p "$@"; sleep 0.25; }
line() { screen | sed 's/│.*//' | grep -n -m1 -- "$1" | cut -d: -f1; }
# The sidebar's names from top to bottom.
side() { screen | sed 's/│.*//; s/[+●]//g' | awk '{$1 = $1} $0 != "" && !/Terminal|main|New Tab/' | sed 's/ master$//' | paste -sd' '; }
move() { key $'\e[<0;6;'"$1"M; key $'\e[<32;8;'"$2"M; held=$(screen); }
drop() { key $'\e[<0;8;'"$1"m; sleep 0.9; }
key "cd $dir/one; env -u TTB_PANE -u TTB_WS TTB_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.3
name() { inner tab rename "$(inner tab ls --json | grep -o '"id":[0-9]*' | tail -1 | cut -d: -f2)" "$1" >/dev/null; }
name a1; for x in one:a2 two:b1 two:b2 three:c1; do inner tab new --cwd "$dir/${x%:*}" >/dev/null; name "${x#*:}"; done; sleep 1.5
check "three groups" "$(side)" "one a1 a2 two b1 b2 three c1"
a=$(line ' three'); b=$(line ' one'); move "$a" "$b"; check "a line shows where a group lands" "$held" "▔▔▔"; drop "$b"
check "up it goes before the group it is on" "$(side)" "three c1 one a1 a2 two b1 b2"
a=$(line ' three'); b=$(line 'a2'); move "$a" "$b"; check "between two groups the line is in the gap" "$(sed -n "$((b + 1))p" <<<"$held")" "────"; drop "$b"
check "down it goes after it, wherever on it that is" "$(side)" "one a1 a2 three c1 two b1 b2"
a=$(line 'a1'); b=$(line 'a2'); move "$a" "$b"; check "what is held goes with the pointer" "$(sed -n "$((b + 1))p" <<<"$held")" " a1 "; drop "$b"
check "a tab changes places in its group" "$(side)" "one a2 a1 three c1 two b1 b2"
a=$(line 'a1'); b=$(line 'b1'); move "$a" "$b"; check "in the group of another folder it has no place" "$(grep -c '→' <<<"$held")" 0; drop "$b"
check "and stays" "$(side)" "one a2 a1 three c1 two b1 b2"
inner group new Mine >/dev/null; sleep 1
a=$(line 'b1'); b=$(line 'Mine'); move "$a" "$b"; check "over a pinned group it says so" "$held" "b1 → Mine"; drop "$b"
check "and goes in" "$(side)" "◆ Mine b1 one a2 a1 three c1 two b2"
a=$(line 'b1'); b=$(line 'c1'); move "$a" "$b"; check "out of it, it goes where its folder is" "$held" "b1 → two"; check "which is marked" "$held" "▌two"; drop "$b"
check "and it does" "$(side)" "one a2 a1 three c1 two b1 b2"
a=$(line ' two'); b=$(line 'Mine'); move "$a" "$b"; drop "$b"; check "a group with a folder is pinned beside one" "$(side)" "◆ two b1 b2 ◆ Mine"
exit $bad
