#!/usr/bin/env bash
# Paths that a program prints without saying where it was, clicked with Ctrl; and the key that lets
# an open file fill the window. Usage: scripts/paths.sh bin/ttb59
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
mkdir -p "$dir/repo/sub/deep/src" "$dir/repo/sub/work" "$dir/next/lib" "$dir/home/x" "$dir/repo/node_modules/pkg/only"
echo in-deep > "$dir/repo/sub/deep/src/one.txt"; echo in-sub > "$dir/repo/sub/up.txt"; mkdir "$dir/repo/top"; echo in-top > "$dir/repo/top/two.txt"
echo next-door > "$dir/next/lib/three.txt"; echo also > "$dir/next/lib/four.txt"; echo made > "$dir/repo/node_modules/pkg/only/gone.txt"
git init -q -b main "$dir/repo"; git init -q "$dir/next"
i=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
# Prints a path at the top and clicks it: the row and column are counted in the outer pane.
click() { inner send $i "clear; echo $1" --enter; sleep 0.5; local at; at=$(screen | grep -n "$1" | grep -v echo | head -1); local row=${at%%:*} text=${at#*:}; local before=${text%%"$1"*}
  outer send $p "$(printf '\e[<16;%d;%dM\e[<16;%d;%dm' $((${#before} + 3)) "$row" $((${#before} + 3)) "$row")"; sleep 0.9; }
inner send $i "cd sub/work" --enter; sleep 0.4
click top/two.txt; check "counted from a folder above" "$(screen)" "in-top"; key --key escape
inner send $i "cd ../.." --enter; sleep 0.4
click src/one.txt; check "from one further down" "$(screen)" "in-deep"; key --key escape
click lib/three.txt; check "from the repository next door" "$(screen)" "next-door"; key --key escape
click lib/four.txt; check "and the next one from there too" "$(screen)" "also"; key --key escape
click only/gone.txt; s=$(screen); check "not from what tools made, and it says so" "$s" "can't find only/gone.txt"
click src/one.txt; inner send $i "clear; echo term''inal-here" --enter; sleep 0.5; s=$(screen)
check "the file is beside the terminal" "$(grep -c in-deep <<<"$s") $(grep -c terminal-here <<<"$s")" "1 1"
pre z; sleep 0.4; s=$(screen); check "ctrl-b z lets it fill the window" "$(grep -c in-deep <<<"$s") $(grep -c terminal-here <<<"$s")" "1 0"
pre z; sleep 0.4; s=$(screen); check "and docks it again" "$(grep -c in-deep <<<"$s") $(grep -c terminal-here <<<"$s")" "1 1"
# Names that aren't words of their own.
key --key escape; echo "with-space" > "$dir/repo/sub/deep/my file.txt"; seq 1 90 | sed 's/^/line-/' > "$dir/repo/long.txt"
printf '%s\n' '--file=sub/deep/src/one.txt' 'x "sub/deep/my file.txt" y' 'long.txt(52,1): bad' 'see https://e.test/x' > "$dir/repo/says"
at() { inner send $i "clear; cat says" --enter; sleep 0.5; local n; n=$(screen | grep -n -- "$2" | head -1); local text=${n#*:}; local before=${text%%"$2"*}; outer send $p "$(printf '\e[<%d;%d;%dM\e[<%d;%d;%dm' "$1" $((${#before} + 3)) "${n%%:*}" "$1" $((${#before} + 3)) "${n%%:*}")"; sleep 0.9; }
at 16 src/one.txt; check "one behind an option" "$(screen)" in-deep; key --key escape
at 16 "file.txt"; check "one with a space, in quotes" "$(screen)" with-space; key --key escape
at 16 "long.txt"; check "one with its line in brackets" "$(screen)" line-52; key --key escape
at 2 "one.txt"; s=$(screen); check "a right click offers to open it" "$s" "Show in File Manager"; check "and to copy the whole path" "$s" "Copy Path"; key --key enter; sleep 0.5; check "enter opens it" "$(screen)" in-deep; key --key escape
at 2 "e.test"; check "an address has its own" "$(screen)" "Copy Link"; key --key escape
at 2 "bad"; check "other text has none" "$(screen | grep -c 'Copy Path\|Copy Link')" 0
exit $bad
