#!/usr/bin/env bash
# What can be done with an open file at its name: finding it in the tree and taking it along.
# Usage: scripts/named.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
git init -q -b main .; mkdir -p deep/er .hid; echo inner-text > deep/er/one.txt; echo second-text > deep/two.txt; echo secret-text > .hid/three.txt; git add .; git commit -qm one
mkdir -p "$dir/else/sub"; (cd "$dir/else"; git init -q -b main .; echo other-text > sub/four.txt; git add .; git commit -qm one); ln -s "$dir/else" "$dir/link"
i=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
# Written by the shell and followed with Ctrl and a click.
open() { inner send $i "clear; echo; echo $1" --enter; sleep 0.6; local r; r=$(screen | grep -n -m1 -- "│$dir/" | cut -d: -f1); key "$(printf '\e[<16;30;%dM\e[<16;30;%dm' "$r" "$r")"; sleep 0.8; }
row0() { screen | head -1; }
at() { row0 | sed "s/$1.*//" | wc -m; }
press() { key "$(printf '\e[<%d;%d;1M\e[<%d;1;%dm' "$1" "$2" "$1" "$2")"; sleep 0.5; }
pick() { key "$1"; key --key enter; sleep 1; }
open "$dir/repo/deep/er/one.txt"; check "a file opens" "$(screen)" inner-text; check "download is beside its name" "$(row0)" Download
press 0 $(($(at Download) + 2)); check "a click there says where it went" "$(screen)" "is in ~/Downloads"; check "and it is there" "$(cat "$dir/home/Downloads/one.txt")" inner-text
press 2 $(($(at 'one.txt') + 1)); s=$(screen); check "a right click on the name has a menu" "$s" "Show in Files"; check "with the download" "$s" "Save to Downloads"
pick 'show in files'; s=$(screen); check "the tree opens down to the file" "$s" "▾ er"; check "with the file in it" "$(echo "$s" | grep -c 'one.txt')" 2
key --key enter; sleep 0.6; check "which is the one picked" "$(screen)" inner-text
# The tree in front is put away by asking for it again.
away() { for _ in 1 2; do screen | grep -q 'Info  Files' && { key --key C-b; key e; sleep 0.4; }; done; }
away
open "$dir/repo/deep/two.txt"; press 2 $(($(at 'one.txt') + 1)); check "the name of another file brings that up" "$(screen)" "Show in Files"; key --key escape; check "with what is in it" "$(screen)" inner-text
open "$dir/repo/.hid/three.txt"; press 2 $(($(at 'three.txt') + 1)); pick 'show in files'; check "a file in a hidden folder is shown too" "$(screen)" "▾ .hid"
away; open "$dir/link/sub/four.txt"; press 2 $(($(at 'four.txt') + 1)); pick 'show in files'; s=$(screen); check "one of another project, through a link" "$s" "▾ sub"; check "is found" "$(echo "$s" | grep -c 'four.txt')" 2
exit $bad
