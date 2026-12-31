#!/usr/bin/env bash
# The module about worktrees: off it changes nothing, and on it has a page, a history for each, and removes and
# brings back what is done with. Then the same from the command line. Usage: scripts/checkouts.sh bin/ttb
set -uo pipefail
here=$(dirname "$(realpath "$0")"); . "$here/inside.sh"
soon() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
away() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$2"* ]] || break; sleep 0.2; done; check "$1" "$(echo "$s" | grep -cF "$2")" 0; }
act() { pre ' '; key "$1"; key --key enter; }
root=$PWD; far=$dir/apart; . "$here/checkouts-scene.sh"

# From the command line first; nobody has to turn anything on for that.
s=$(inner worktree ls); check "the list says what was merged" "$(echo "$s" | grep '/squashed$')" merged; check "and what goes on" "$(echo "$s" | grep '/busy$')" changed; check "and what is only there" "$(echo "$s" | grep '/quiet$')" ahead
check "in JSON too" "$(inner worktree ls --json)" '"state":"merged","merged":true,"commits":2'
s=$(inner worktree clean --dry-run); check "a dry run says which would go" "$s" "would remove $far/squashed: merged"; check "a file that is only there keeps one" "$s" "kept $far/secret: .env"
check "and removes nothing" "$(git worktree list | wc -l)" 6
s=$(inner worktree rm busy); check "one that ttb didn't make can go too, but not with changes" "$s" "uncommitted changes"
s=$(inner worktree rm "$far/busy" --force); check "unless one says so" "$s" "refs/ttb/trash/busy"; check "its branch stays" "$(git branch --list busy | wc -l)" 1
s=$(inner worktree restore busy); check "it comes back where it was" "$s" "restored $far/busy on busy"
check "with what wasn't committed" "$(git -C "$far/busy" status --porcelain | tr '\n' ' ')" " M b.txt ?? new.txt "; check "and nothing of it is left in the trash" "$(git for-each-ref refs/ttb | wc -l)" 0
ln -s "$far" "$dir/link"; s=$(inner worktree rm "$dir/link/quiet/"); check "a folder can be given through a link" "$s" "removed $far/quiet"; inner worktree restore quiet >/dev/null
s=$(cd "$far/quiet" && inner worktree rm ../quiet/); check "and from where one is" "$s" "removed $far/quiet"; inner worktree restore quiet >/dev/null

# Off, there is one word about it and no more.
pre d; sleep 0.5; outer send $p "env -u TTB_PANE -u TTB_WS SHELL=/bin/bash TTB_UPDATE_URL=file:///nowhere TTB_SOCKET=$dir/in/s.sock $t attach w" --enter
soon "so many worktrees are worth a word" "Turn On Worktrees"; pre ' '; key 'clean up worktrees'; sleep 0.5; check "off, its actions aren't found" "$(screen | grep -c 'Clean Up Worktrees…')" 0; key --key escape
pre g; sleep 0.8; check "nor its page" "$(screen | head -2 | grep -c Worktrees)" 0; key --key escape
echo '{"module_worktrees": true, "module_github": false}' > "$dir/conf/config.json"; sleep 2.4
away "on, the question is gone" "Turn On Worktrees"
act 'right panel: worktrees'; soon "the page has those that are done with" "Finished"; soon "and says how they ended" "merged as #211"; check "and those in use" "$(screen)" "In use"; check "with what isn't committed" "$(screen)" "2 changed"
key /; key bus; key --key enter; soon "it can be filtered" "Only with bus"; key ' '; soon "a row opens in place" "New Tab Here"; check "with its files" "$(screen)" "b.txt, new.txt"
key --key enter; soon "Enter shows its history" "Not committed: b.txt, new.txt"; check "its commit" "$(screen)" "busy one"; check "and where it began" "$(screen)" "From main"
soon "with its files and no others" "2 files"
key a; soon "a leads to all branches" "This Branch"; soon "where a worktree has its name" "⌂ busy"; soon "and can be cleaned up where it was merged" "Clean Up"
key /; key quiet; soon "one can search there" "quiet one"; key --key escape; key --key escape; key q
act 'right panel: worktrees'; key d; soon "d shows all that one has" "b.txt  +2"; check "new files too" "$(screen)" "new.txt"; check "and nothing is taken away" "$(screen | grep -c a.txt)" 0; key --key escape
act 'right panel: worktrees'; key m; key bring; key --key enter; soon "its changes can be brought here" "are here, not committed"; check "all of them, and the rest stays" "$(git status --porcelain | tr '\n' ' ')" " M b.txt ?? new.txt "; check "with nothing left behind" "$(find "$root/.git" -name 'ttb-*' | wc -l)" 0; git checkout -q .; rm new.txt
act 'clean up worktrees'; soon "the box says what goes" "Remove 2"; check "and what would be lost" "$(screen)" "only there: .env"; key --key enter
soon "it is done and can be undone" "Undo"; check "both are gone" "$(git worktree list | grep -c 'squashed\|/merged')" 0; check "with their branches" "$(git branch --list squashed merged | wc -l)" 0; check "the others stay" "$(git worktree list | wc -l)" 4
act 'restore worktree'; soon "what was removed can be chosen" "removed now ago"; key squashed; key --key enter; for _ in $(seq 40); do [ -d "$far/squashed" ] && break; sleep 0.1; done; sleep 0.5
check "and is there again" "$(git -C "$far/squashed" log --format=%s -2 | tr '\n' ' ')" "two one"; check "on its branch" "$(git -C "$far/squashed" branch --show-current)" squashed
pre g; soon "the changes say that there are others" "Changes in 1 other worktree"
echo '{"module_github": false}' > "$dir/conf/config.json"; away "off again, that is gone" "other worktree"
exit $bad
