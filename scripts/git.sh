#!/usr/bin/env bash
# The Changes page and the history beyond staging: conflicts, stash, discarding, publishing and what
# a commit's menu does, through the terminal client in scratch repositories.
# Usage: scripts/git.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
# Runs an action by its name.
act() { pre ' '; key "$1"; key --key enter; }
# On the Changes page: shows it anew, and takes the row that many below the top.
page() { key --key escape; key --key escape; pre g; key r; }
down() { for _ in $(seq "$1"); do outer send $p --key down; done; sleep 0.3; }
pre g; check "a folder that is no repository" "$(screen)" "Initialize repository"
down 1; key --key enter; check "becomes one" "$(git rev-parse --is-inside-work-tree 2>&1)" true
git checkout -q -b main 2>/dev/null; printf 'one\n' > a.txt; git add a.txt; git commit -qm first; git init -q --bare "$dir/far.git"; git remote add origin "$dir/far.git"
act 'commit all'; check "a message is asked for" "$(screen)" "Commit message"; key --key escape; key --key escape
echo two > b.txt; act 'commit and push'; key 'not yet'; key --key C-s; check "nothing staged is said" "$(screen)" "Nothing is staged"; check "and nothing is committed" "$(git log --format=%s | wc -l)" 1
key --key C-u; key --key escape; act 'commit all'; key 'second'; key --key C-s; sleep 0.4; check "commit all stages first" "$(git log -1 --format=%s) $(git status --porcelain)" "second "
page; check "a branch nobody has" "$(screen)" "Publish Branch"; down 1; key --key enter; sleep 1; check "is published" "$(git -C "$dir/far.git" log -1 --format=%s main 2>&1)" second
echo x >> a.txt; echo new > n.txt; act 'stash all'; check "the stash takes everything" "$(git status --porcelain)$(git stash list | wc -l)" 1
act 'bring back'; check "and gives it back" "$(git status --porcelain | tr -d '\n')" " M a.txt?? n.txt"
act 'discard all'; check "discarding asks first" "$(screen)" "be undone"; key --key down; key --key enter; check "known files only" "$(git status --porcelain)" "?? n.txt"
echo x >> a.txt; act 'discard all'; key --key down; key --key down; key --key enter; check "or everything" "[$(git status --porcelain)]" "[]"
git checkout -q -b side; echo side > a.txt; git commit -qam side; echo pick > p.txt; git add p.txt; git commit -qm picked; git checkout -q main; echo main > a.txt; git commit -qam ours
git merge side >/dev/null 2>&1; page; check "a merge that stopped" "$(screen)" "Merging"; check "lists the conflict" "$(screen)" "! a.txt"
n=$(screen | grep -n '! a.txt' | head -1 | cut -d: -f1); page; down $((n - 5)); key m; check "a conflict has a menu" "$(screen)" "Take Theirs"
key 'theirs' --enter; check "their side" "$(cat a.txt) $(git diff --name-only --diff-filter=U | wc -l)" "side 0"
page; n=$(screen | grep -n 'Continue' | head -1 | cut -d: -f1); down $((n - 5)); key --key enter; check "the merge goes on" "$(git log -1 --format=%p | wc -w) $(ls .git/MERGE_HEAD 2>&1)" "2 ls:"
git reset -q --hard HEAD~1; act 'commit history'; check "the history has every branch" "$(screen)" "picked"; check "drawn as lines" "$(screen)" "●─╯"
key a; check "or this one alone" "$(screen | grep -c '[●○].* picked')" 0; key a
key /; key 'pick'; sleep 1; check "a search finds the commit" "$(screen)" "picked"; check "and no other" "$(screen | grep -c ' second ')" 0
key --key C-u; key 'file:p.txt'; sleep 1; check "by a file" "$(screen)" "picked"; check "only that" "$(screen | grep -c ' second ')" 0
key --key C-u; key "$(git rev-parse --short main~1)"; sleep 1; check "by its SHA" "$(screen)" "second"; check "alone too" "$(screen | grep -c ' picked ')" 0
key --key C-u; key 'pick'; sleep 1; key --key enter; sleep 0.4; check "with its details" "$(screen)" "p.txt"; key --key Tab; key --key enter; sleep 0.5; check "whose files open" "$(screen)" "+ pick"; key --key escape; sleep 0.3; check "and lead back" "$(screen)" "All Branches"; key --key Left
key m; check "a commit has a menu" "$(screen)" "Cherry Pick"; key 'cherry' --enter; check "cherry-pick" "$(git log -1 --format=%s)" picked
key --key escape; key --key escape; act 'commit history'; key m; key 'revert' --enter; sleep 0.3; check "revert" "$(git log -1 --format=%s)" 'Revert "'
page; key --key escape; echo '{"scm_graph_expanded": true}' > "$dir/conf/config.json"; sleep 1.3; page; check "the page has a history too" "$(screen)" "▾ History"
n=$(screen | grep -n 'Revert "pick' | head -1 | cut -d: -f1); down $((n - 5)); key m; key 'hard' --enter; check "a hard reset asks" "$(screen)" "Later commits leave"; key --key escape
down 0; page; n=$(screen | grep -n '● .*picked' | head -1 | cut -d: -f1); down $((n - 5)); key m; key 'hard' --enter; key --key down; key --key enter; check "and moves the branch" "$(git log -1 --format=%s)" picked
down 0; page; n=$(screen | grep -n '[●○][ │]* picked' | head -1 | cut -d: -f1); down $((n - 5)); key --key enter; sleep 0.4; check "enter shows the files of a commit" "$(screen | grep -A1 '[●○][ │]* picked' | tail -1)" "p.txt"; check "and how much changed in them" "$(screen | grep 'p\.txt')" "+1 −0"
key --key down; key --key enter; sleep 0.5; s=$(screen); check "a file shows what the commit did to it" "$s" "p.txt · "; check "with its lines" "$(grep -c '+ *pick' <<<"$s")" 1; act 'close file'
down 0; page; n=$(screen | grep -n '[●○][ │]* picked' | head -1 | cut -d: -f1); down $((n - 5)); key --key enter; sleep 0.4; check "enter again puts them away" "$(screen | grep -c 'p\.txt')" 0
page; n=$(screen | grep -n 'first' | tail -1 | cut -d: -f1); down $((n - 5)); key m; key 'branch here' --enter; key 'old-one' --enter; check "a branch from a commit" "$(git branch --show-current) $(git log -1 --format=%s)" "old-one first"
git checkout -q main; git checkout -qb squashed; echo q1 > q.txt; git add q.txt; git commit -qm half-one; echo q2 >> q.txt; git commit -qam half-two; git checkout -q main; git merge -q --squash squashed >/dev/null; git commit -qm 'both halves'
act 'commit history'; sleep 1.5; check "a branch that was squashed in is folded" "$(screen | grep -c half-two)" 0; check "and counted" "$(screen)" "1 merged"; key b; check "until one asks for it" "$(screen)" "half-two"
git commit -q --allow-empty -m from-outside; sleep 4; check "the page sees what others do" "$(screen)" "from-outside"; key --key escape
git mv q.txt r.txt; git commit -qm moved; act 'go to file'; key 'r.txt'; key --key enter; act 'file history'; sleep 0.6; s=$(screen); check "a file has a history" "$s" "both halves"; check "also from before it was renamed" "$s" "moved"; check "and nothing else" "$(grep -c from-outside <<<"$s")" 0
key --key down; key --key enter; sleep 0.5; check "with what a commit did to it" "$(screen)" "+ q2"; key --key escape
check "nobody crashed" "$(screen)" "old-one"
exit $bad
