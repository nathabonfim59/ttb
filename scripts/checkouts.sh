#!/usr/bin/env bash
# The module about worktrees: off it changes nothing, and on it has a page, a history for each, and removes and
# brings back what is done with. Then the same from the command line. Usage: scripts/checkouts.sh bin/ttb
set -uo pipefail
. "$(dirname "$(realpath "$0")")/inside.sh"
soon() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
away() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$2"* ]] || break; sleep 0.2; done; check "$1" "$(echo "$s" | grep -cF "$2")" 0; }
act() { pre ' '; key "$1"; key --key enter; }
export GIT_AUTHOR_DATE="2026-01-02T10:00:00Z" GIT_COMMITTER_DATE="2026-01-02T10:00:00Z"
root=$PWD; far=$dir/apart; mkdir -p "$far"
git init -q -b main .; printf '.env\nnode_modules\n' > .gitignore; seq 1 30 > a.txt; echo b > b.txt; git add -A; git commit -qm start
add() { git worktree add -q -b "$1" "$far/$1" main; }
add squashed; (cd "$far/squashed"; echo one >> a.txt; git commit -qam one; echo two >> a.txt; git commit -qam two)
git merge -q --squash squashed >/dev/null; git commit -qm "Squashed work (#211)"
add merged; (cd "$far/merged"; echo m > m.txt; git add .; git commit -qm "merged one"); git merge -q --no-ff -m "Merge pull request #198 from x/merged" merged
add secret; (cd "$far/secret"; echo n > n.txt; git add .; git commit -qm "secret one"; echo KEY=1 > .env); git merge -q --no-ff -m "Merge the secret one" secret
add busy; (cd "$far/busy"; echo x >> b.txt; echo n > new.txt; git add b.txt; git commit -qm "busy one"; echo y >> b.txt)
add quiet; (cd "$far/quiet"; echo q > q.txt; git add .; git commit -qm "quiet one")

# From the command line first; nobody has to turn anything on for that.
s=$(inner worktree ls); check "the list says what was merged" "$(echo "$s" | grep '/squashed$')" merged; check "and what goes on" "$(echo "$s" | grep '/busy$')" changed; check "and what is only there" "$(echo "$s" | grep '/quiet$')" ahead
check "in JSON too" "$(inner worktree ls --json)" '"state":"merged","merged":true,"commits":2'
s=$(inner worktree clean --dry-run); check "a dry run says which would go" "$s" "would remove $far/squashed: merged"; check "a file that is only there keeps one" "$s" "kept $far/secret: .env"
check "and removes nothing" "$(git worktree list | wc -l)" 6
s=$(inner worktree rm busy); check "one that ttb didn't make can go too, but not with changes" "$s" "uncommitted changes"
s=$(inner worktree rm "$far/busy" --force); check "unless one says so" "$s" "refs/ttb/trash/busy"; check "its branch stays" "$(git branch --list busy | wc -l)" 1
s=$(inner worktree restore busy); check "it comes back where it was" "$s" "restored $far/busy on busy"
check "with what wasn't committed" "$(git -C "$far/busy" status --porcelain | tr '\n' ' ')" " M b.txt ?? new.txt "; check "and nothing of it is left in the trash" "$(git for-each-ref refs/ttb | wc -l)" 0

# Off, there is one word about it and no more.
pre d; sleep 0.5; outer send $p "env -u TTB_PANE -u TTB_WS SHELL=/bin/bash TTB_UPDATE_URL=file:///nowhere TTB_SOCKET=$dir/in/s.sock $t attach w" --enter
soon "so many worktrees are worth a word" "Turn On Worktrees"; pre ' '; key 'clean up worktrees'; sleep 0.5; check "off, its actions aren't found" "$(screen | grep -c 'Clean Up Worktrees…')" 0; key --key escape
pre g; sleep 0.8; check "nor its page" "$(screen | head -2 | grep -c Worktrees)" 0; key --key escape
echo '{"module_worktrees": true, "module_github": false}' > "$dir/conf/config.json"; sleep 2.4
away "on, the question is gone" "Turn On Worktrees"
act 'right panel: worktrees'; soon "the page has those that are done with" "Finished"; soon "and says how they ended" "merged as #211"; check "and those in use" "$(screen)" "In use"; check "with what isn't committed" "$(screen)" "2 changed"
key /; key bus; key --key enter; soon "it can be filtered" "Only with bus"; key ' '; soon "a row opens in place" "New Tab Here"; check "with its files" "$(screen)" "b.txt, new.txt"
key --key enter; soon "Enter shows its history" "Not committed: b.txt, new.txt"; check "its commit" "$(screen)" "busy one"; check "and where it began" "$(screen)" "From main"
key a; soon "a leads to all branches" "This Branch"; soon "where a worktree has its name" "⌂ busy"; soon "and can be cleaned up where it was merged" "Clean Up"
key /; key quiet; soon "one can search there" "quiet one"; key --key escape; key --key escape; key q; act 'clean up worktrees'; soon "the box says what goes" "Remove 2"; check "and what would be lost" "$(screen)" "only there: .env"; key --key enter
soon "it is done and can be undone" "Undo"; check "both are gone" "$(git worktree list | grep -c 'squashed\|/merged')" 0; check "with their branches" "$(git branch --list squashed merged | wc -l)" 0; check "the others stay" "$(git worktree list | wc -l)" 4
act 'restore worktree'; soon "what was removed can be chosen" "removed now ago"; key squashed; key --key enter; for _ in $(seq 40); do [ -d "$far/squashed" ] && break; sleep 0.1; done; sleep 0.5
check "and is there again" "$(git -C "$far/squashed" log --format=%s -2 | tr '\n' ' ')" "two one"; check "on its branch" "$(git -C "$far/squashed" branch --show-current)" squashed
pre g; soon "the changes say that there are others" "Changes in 1 other worktree"
echo '{"module_github": false}' > "$dir/conf/config.json"; away "off again, that is gone" "other worktree"
exit $bad
