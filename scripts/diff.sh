#!/usr/bin/env bash
# A drawn diff, through the terminal client: numbers and folds, staging and discarding one change, two columns, and
# what it says of files without text to compare. Usage: scripts/diff.sh bin/ttb
set -uo pipefail
. "$(dirname "$0")/inside.sh"
git init -q -b main; git config diff.noprefix true; git config color.ui always; git config diff.context 9
seq 1 30 | sed 's/^/line /' > a.txt; printf 'x\000y' > pic.bin; echo go > run.sh; echo same > old.txt; printf 'end' > bare.txt; git add -A; git commit -qm first
sed -i 's/^line 5$/line five/; s/^line 20$/line twenty/; s/^line 28$/line 28 more/' a.txt
page() { key --key escape; key --key escape; pre g; key r; }
act() { pre ' '; key "$1"; key --key enter; }
wait_for() { for _ in $(seq 25); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
page; key --key down --key down --key down; key --key enter; wait_for "a header names the file and counts" "▾ a.txt  +3 −3"
check "old and new lines have a sign" "$s" "5    - line 5"; check "and their number" "$s" "5 + line five"; check "nothing of git's text" "$(grep -c '@@\|^index\|+++' <<<"$s") lines" "0 lines"
check "what is the same is folded" "$s" "8 unchanged lines"; check "to the end of the file too" "$s" "1 unchanged line"
key n; check "the change at the cursor has buttons" "$(screen | grep 'line 5')" "Stage   Discard"
key s; wait_for "s stages one change" "[-] M a.txt"; check "and goes to the next one" "$(grep "line 20 " <<<"$s")" "Stage   Discard"; check "and it stays in view" "$s" "▾ a.txt  +3 −3"; check "and only that one" "$(git diff --cached --no-color -U0 | grep -c '^[-+]line')" 2; check "of the lines meant" "$(git diff --cached --no-color)" "+line five"
key x; check "x asks first" "$(screen)" "Discard this change to a.txt"; key 'no' --enter; check "and no is no" "$(sed -n 20p a.txt)" "line twenty"
key x; key --key right; key --key enter; wait_for "yes discards it" "+2 −2"; check "that change alone" "$(sed -n '5p;20p;28p' a.txt | tr '\n' ,)" "line five,line 20,line 28 more,"
act 'open all changes'; wait_for "all changes know what is staged" "All Changes"; key n; check "which can be unstaged" "$(screen | grep 'line 5')" "Unstage"
key s; sleep 0.6; check "and is" "[$(git diff --cached --name-only)]" "[]"; check "its button turns" "$(screen | grep 'line 5')" "Stage   Discard"
key --key home; key --key up --key up --key up --key up --key up --key up --key up; key s; sleep 0.6; check "a header stages the file" "$(git status --porcelain a.txt)" "M  a.txt"
n=$(screen | grep -n 'unchanged lines' | head -1 | cut -d: -f1); key $'\e[<0;60;'"$n"$'M\e[<0;60;'"$n"'m'; wait_for "a click opens what is folded" "line 12"
printf 'a\000b' > pic.bin; chmod +x run.sh; git mv old.txt new.txt; printf 'end\n' > bare.txt; : > none.txt; head -c 4200000 /dev/zero > big.dat; rm -f far.txt; key --key escape; act 'open all changes'
key z; key z; sleep 0.5; all=$(screen); for _ in 1 2 3; do key --key pagedown; all+=$(screen); done
for x in "a binary file|there is no text to compare" "a mode|Can be run now" "a new name|Renamed from old.txt" "a line end|The last line has an end now" "an empty file|An empty file" "a large one|Too large to be shown here"; do check "${x%|*} is said in words" "$all" "${x#*|}"; done
key --key escape; git reset -q --hard; rm -f none.txt big.dat; sed -i 's/^line 5$/line five/' a.txt; echo '{"document_layout": "fill", "diff_view": "unified"}' > "$dir/conf/config.json"; sleep 1.3; pre g; pre g; act 'open all changes'; key --key C-o; sleep 0.4; check "old beside new" "$(screen | grep 'line five')" "line 5 "
key --key C-o; sleep 0.4; s=$(screen); check "ribbons join both sides" "$(grep 'line five' <<<"$s")" "line 5 "; check "with the numbers beside them" "$(grep -c 'line 5  .* 5   *5  line five' <<<"$s")" 1; check "and a header on each" "$(grep -o 'a\.txt' <<<"$(grep '▾' <<<"$s")" | wc -l) names" "2 names"
sed -i '8i line new\nline newer' a.txt; sleep 3; s=$(screen); check "the old side has no gap for new lines" "$(grep -c 'line 8  .* 8 .* 8  line new *$' <<<"$s")" 1; check "which are beside what comes next" "$(grep 'line newer' <<<"$s")" "line 9 "; sed -i '8,9d' a.txt; sleep 3
key --key C-o; sleep 0.3; check "and one again" "$(screen | grep 'line five' | grep -c 'line 5 ') both" "0 both"
key --key escape; git commit -qam second; act 'commit history'; key --key enter; wait_for "a commit is drawn too" "+ line five"; key n; check "and only read" "$(screen | grep -c 'Stage   Discard') buttons" "0 buttons"; key s; check "which it says" "$(screen)" "can only be read"
# A file in conflict, and one whose folder has a letter that git would write as numbers.
key --key escape; git checkout -q -b other HEAD~1; sed -i 's/^line 5$/line 5 theirs/' a.txt; mkdir 'é b'; echo hi > 'é b/ü.txt'; git add -A; git commit -qm theirs; git merge main >/dev/null 2>&1; act 'open all changes'; wait_for "a conflict is one" "a.txt"; key n; key s; check "and isn't staged by halves" "$(screen)" "in conflict: choose a side first"
git merge --abort; key --key escape; echo more >> 'é b/ü.txt'; act 'open all changes'; wait_for "names keep their letters" "ü.txt  é b"; key n; key s; sleep 0.6; check "and can be staged" "$(git -c core.quotePath=false status --porcelain)" "M  \"é b/ü.txt\""
exit $bad
