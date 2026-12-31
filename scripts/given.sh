#!/usr/bin/env bash
# Paths that a variable gets, as agents show the commands they run, clicked with Ctrl; and folders, in the
# workspace and elsewhere. Usage: scripts/given.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
i=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
git init -q -b main "$dir/repo"; git init -q "$dir/other"
mkdir -p "$dir/repo/sub/deep" "$dir/repo/sub/work" "$dir/apart/of it" "$dir/repo/.shy/deep"; echo with-space > "$dir/repo/sub/deep/my file.txt"; echo from-outside > "$dir/apart/five.txt"; echo x > "$dir/repo/.shy/deep/six.txt"; mkdir -p "$dir/other/in/ner"; echo x > "$dir/other/in/ner/seven.txt"; echo x > "$dir/other/in/eight.txt"
printf '%s\n' "Run(R=$dir/repo/sub/work; export N=1; V=b_2" "Run(S=$dir/apart/five.txt; go" "Run(T=$dir/apart/five.txt)" "N=1;U=$dir/apart/five.txt;go" 'W="sub/deep/my file.txt" go' "Run(X=$dir/apart; go" "Run(Y=$dir/other/in; go" "Run(Z=$dir/repo/.shy/deep)" > "$dir/repo/says"
at() { inner send $i "clear; cat says" --enter; sleep 0.5; local n; n=$(screen | grep -n -- "$2" | head -1); local text=${n#*:}; local before=${text%%"$2"*}; outer send $p "$(printf '\e[<%d;%d;%dM\e[<%d;%d;%dm' "$1" $((${#before} + 3)) "${n%%:*}" "$1" $((${#before} + 3)) "${n%%:*}")"; sleep 0.9; }
# No panel was open yet.
at 16 "R=$dir"; s=$(screen); check "a folder given to a variable, before the panel was ever open" "$s" "▾ work"
for v in S T U; do at 16 "$v=$dir"; check "a file given to a variable ($v)" "$(screen)" from-outside; key --key escape; done
at 16 "deep/my file"; check "one in quotes given to a variable" "$(screen)" with-space; key --key escape
at 16 "X=$dir"; s=$(screen); check "a folder outside the workspace" "$s" "▸ of it"
at 16 "Y=$dir"; s=$(screen); check "one in another repository" "$s" "eight.txt"
at 16 "Z=$dir"; s=$(screen); check "a hidden one of this one" "$s" "six.txt"
exit $bad
