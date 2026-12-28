#!/usr/bin/env bash
# Finding your way: folders and names that stay at the top, the marks on the bar of a file, and F6 from one part
# of the window to the next, in a terminal. Usage: scripts/way.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
soon() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
gone() { for _ in $(seq 25); do s=$(screen); [[ "$s" != *"$2"* ]] && break; sleep 0.2; done; check "$1" "$(grep -cF "$2" <<<"$s")" 0; }
act() { pre ' '; key "$1"; sleep 0.3; key --key enter; sleep 0.4; }
F6=$'\e[17~' BACK=$'\e[17;2~'
git init -q -b main .; mkdir -p src/deep; for i in $(seq -w 60); do echo "$i" > src/deep/f$i.txt; done
{ echo 'struct Disc;'; echo 'impl Shape for Disc {'; for f in one two three; do echo "    fn $f(&self) {"; for i in $(seq 60); do echo "        $f$i();"; done; echo '    }'; done; echo '}'; } > shape.rs
git add -A; git commit -qm one; sed -i 's/ two30/ needle/; s/ three50/ needle/' shape.rs
# The tree: the folders of the first row stay, and a click on one goes to it.
row() { screen | grep -nF "$1" | head -1 | cut -d: -f1; }
click() { key $'\e[<0;'"$1;$2M"; key $'\e[<0;'"$1;$2m"; }
pre e; soon "the tree opens" "▸ src/deep"; key --key enter; soon "with what is in it" "f05.txt"
for _ in 1 2 3 4 5 6 7 8 9; do key $'\e[<65;130;12M'; done; soon "the list scrolls" "f40.txt"
top=$(row 'src'); check "its folder stays at the top" "$(screen | sed -n "$((top + 1))p")" ".txt"; check "in place of what was there" "$(screen | grep -c 'f01.txt')" 0
click 125 "$top"; soon "a click on it goes there" "f01.txt"; check "and what is below it is what a click opens" "$(screen | grep -c 'f40.txt')" 0
for _ in 1 2 3 4 5 6 7 8 9; do key $'\e[<65;130;12M'; done; soon "scrolled again" "f40.txt"
echo '{"files_sticky_folders": false}' > "$dir/conf/config.json"; sleep 2.4; gone "the setting turns it off" "src/deep"; echo '{}' > "$dir/conf/config.json"; sleep 2.4; key --key escape
# A file: the names around its first line, and the marks.
pre e; act 'go to file'; key 'shape.rs:110'; sleep 0.4; key --key enter; soon "the function stays at the top" "fn two(&self) {"; check "below what it is in" "$(screen)" "impl Shape for Disc {"; check "and not the one before it" "$(screen | grep -c 'fn one')" 0
check "changes are on the bar" "$(screen | grep -c '▎ │')" 2
key $'\x06'; key 'needle' --enter; soon "what is found is on the bar" "━"
key $'\x06'; key --key C-u; key --enter; gone "and gone with nothing to look for" "━"; key --key escape
echo '{"editor_sticky_names": false}' > "$dir/conf/config.json"; sleep 2.4; act 'go to file'; key 'shape.rs:110'; sleep 0.4; key --key enter; sleep 0.5; gone "the setting turns the names off" "impl Shape for Disc {"; echo '{}' > "$dir/conf/config.json"; sleep 2.4
for _ in 1 2 3; do key --key escape; done
# F6. A program in the terminal gets it; ctrl-b makes it ours.
key 'clear; cat -v' --enter; key "$F6"; key --enter; soon "a program gets f6" "^[[17~"; key --key C-c; key 'clear' --enter
pre e; pre e; pre "$F6"; soon "ctrl-b f6 goes on to the next part" "›"; key --key escape; gone "escape leaves the sidebar" "›"
pre e; pre e; pre "$BACK"; sleep 0.3; pre "$BACK"; key 'echo the shell again' --enter; soon "and back again" "the shell again"
# From the message of a commit: what was typed before F6 stays in it, and it goes on where it was.
key 'clear' --enter; pre g; key c; key "Half a me$F6"; soon "f6 leaves the message" "›"; check "with what was typed" "$(screen)" "Half a me"; key 'zz'; key "$F6"; key 'echo in "the shell now"' --enter; soon "to the shell" "in the shell now"
pre "$F6"; key 'ssage'; key "$BACK"; key 'echo and "once more"' --enter; soon "and back" "and once more"; pre "$F6"; key ' of two'; soon "it is as it was left" "Half a message of two"; check "nothing else is in it" "$(screen | grep -c '17~\|zz')" 0
exit $bad
