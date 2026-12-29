#!/usr/bin/env bash
# The boxes of the Changes page and the message of a commit, compared with what git itself says, through the terminal
# client in scratch repositories. Usage: scripts/commits.sh bin/ttb
set -uo pipefail
. "$(dirname "$0")/inside.sh"
page() { key --key escape; key --key escape; pre g; key r; }
# Shows the page anew and goes to the row with that text; the list begins on the fifth line.
to() { page; local n; n=$(screen | grep -nF -- "$1" | head -1 | cut -d: -f1); [ -n "$n" ] || { echo "no row $1"; return; }; for _ in $(seq $((n - 5))); do outer send $p --key down; done; sleep 0.3; }
staged() { git -c core.quotePath=false diff --cached --name-status --no-renames | tr '\t\n' '  '; }
git init -q -b main; mkdir -p 'a dir'
printf 'x\n' > 'a dir/two words.txt'; printf 'x\n' > 'quo"te.txt'; printf 'x\n' > 'ünï.txt'; printf 'x\n' > $'new\nline.txt'; printf 'x\n' > '*.txt'; printf 'x\n' > ':(top)m.txt'; printf 'x\n' > '-dash.txt'
to 'two words'; key s; check "in a repository without a commit" "$(staged)" "A a dir/two words.txt "; check "only that one has a tick" "$(screen | grep -c '\[x\]') $(screen)" "1 "
key s; check "and off again" "[$(staged)]" "[]"
for x in 'quo"te.txt' 'ünï.txt' '*.txt' ':(top)m.txt' '-dash.txt'; do to "] ? $x"; key s; check "the box of $x is about it alone" "$(git diff --cached --name-only -z | tr '\0' '|')" "$x|"; [ "$(git diff --cached --name-only -z | tr -cd '\0' | wc -c)" = 1 ] || { echo "FAIL more than one"; bad=1; }; key s; done
to 'new\nline'; key s; check "a name of two lines" "$(git diff --cached --name-only -z | tr '\0\n' '|~')" "new~line.txt|"
to 'New Files'; check "a part of a group" "$(screen | grep 'New Files')" "[-]"; key s; check "a heading ticks all of it" "$(git diff --cached --name-only -z | tr -cd '\0' | wc -c) $(screen | grep 'New Files')" "7 "; check "with a tick" "$(screen | grep 'New Files')" "[x]"
key c; key 'All kinds of names'; key --enter; key --enter; key 'With more to say'; check "enter makes a line, no commit" "$(git log 2>&1 | wc -l)" 1; key --key C-s; sleep 0.5
check "the first commit" "$(git log -1 --format='%s|%b')" "All kinds of names|With more to say"; check "the field is empty again" "$(screen)" "Commit message"
seq 1 30 > part.txt; echo gone > gone.txt; seq 1 9 > old.txt; git add -A; git commit -qm more
sed -i '2s/.*/two/' part.txt; git add part.txt; sed -i '28s/.*/late/' part.txt; rm gone.txt; git mv old.txt newer.txt; echo no > stray.txt
to 'part.txt'; check "one row for a file staged in part" "$(screen | grep -c 'part.txt') $(screen | grep 'part.txt')" "1 "; check "with a dash" "$(screen | grep 'part.txt')" "[-]"
key s; check "the rest is staged" "$(git diff --cached --stat -- part.txt | tail -1)$(git diff -- part.txt)" "2 insertions(+), 2 deletions(-)"
key s; check "and all of it comes back" "[$(git diff --cached --name-only -- part.txt)]$(git diff --stat -- part.txt | tail -1)" "[] 1 file changed, 2 insertions(+), 2 deletions(-)"
to 'gone.txt'; key s; check "a deleted file" "$(git diff --cached --name-status -- gone.txt | tr '\t' ' ')" "D gone.txt"
to 'newer.txt'; check "a renamed one has a tick" "$(screen | grep 'newer.txt')" "[x] R"; key s; check "both its names come off" "$(staged)" "D gone.txt "; [ "$(staged)" = "D gone.txt " ] || { echo "FAIL $(staged)"; bad=1; }
key --key enter; sleep 0.3; check "enter shows what changed" "$(screen)" "▾ newer.txt"
printf '#!/bin/sh\necho "the hook says no"\nexit 1\n' > .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit
page; key c; key 'Kept whatever comes'; key --key C-s; sleep 0.8; check "a hook refuses" "$(screen)" "the hook says no"; check "nothing was made" "$(git log -1 --format=%s)" more; check "the message stays" "$(screen)" "Kept whatever comes"
key --key escape; key --key escape; pre e; pre e; pre g; check "also when the page was left" "$(screen)" "Kept whatever comes"
printf '#!/bin/sh\nsleep 2\n' > .git/hooks/pre-commit
page; key c; key --key C-s; check "a slow hook holds nothing up" "$(screen)" "Committing"; sleep 2.4; rm .git/hooks/pre-commit; check "then it is made" "$(git log -1 --format=%s) $(git show --format= --name-status HEAD | tr '\t\n' '  ')" "Kept whatever comes D gone.txt "
key --key escape; page; key C; s=$(screen); at() { grep -nF -- "$1" <<<"$s" | head -1 | cut -d: -f1; }; check "the menu of the button hangs below it" "$(($(at 'and Push') - $(at 'C …')))" 2; key 'amend' --enter; sleep 0.3; check "amending has the last message" "$(screen)" "Kept whatever comes"; key ' and more'; key --key C-s; sleep 0.6; check "and replaces it" "$(git log --format=%s | head -2 | tr '\n' '|')" "Kept whatever comes and more|more|"
echo more >> part.txt; echo star > '*.md'; echo keep > b.md; to '] ? *.md'; key x; key --key right; key --key enter; check "a name with a star is deleted alone" "$(ls ./*.md | tr '\n' ' ')" "./b.md "; check "and the rest is left" "$(git diff --name-only)" part.txt; git checkout -q part.txt
# A repository inside of this one, known by its commit.
git -c protocol.file.allow=always submodule add -q "$PWD/.git" sub >/dev/null 2>&1; git commit -qam sub; echo dirt >> sub/part.txt
to 'sub'; key s; check "of a submodule only a commit can be staged" "$(screen)" "repository of its own"
git -C sub -c user.name=S -c user.email=s@x commit -qam inside; key r; key s; check "and is" "$(git diff --cached --name-only)" "sub"
git reset -q --hard; git checkout -q -b side; seq 5 20 > part.txt; git commit -qam side; git checkout -q main; seq 1 3 > part.txt; git commit -qam ours; git merge side >/dev/null 2>&1
to '! part.txt'; key s; check "marks of a conflict are asked about" "$(screen)" "marks of the conflict"; check "and nothing is staged yet" "$(git ls-files -u | wc -l)" 3
key --key down; key --enter; sleep 0.3; check "until one says so" "$(git ls-files -u | wc -l)" 0
exit $bad
