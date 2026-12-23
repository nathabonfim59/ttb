#!/usr/bin/env bash
# Worktrees in a scratch repository. Usage: scripts/worktree.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/home" "$dir/repo"
export TTB59_SOCKET="$dir/s.sock" SHELL=/bin/bash HOME="$dir/home" GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@localhost GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@localhost
trap '"$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
r() { timeout 20 "$t" "$@" 2>&1; }
cd "$dir/repo"; git init -q -b main .; mkdir .ttb59
printf '.env\nskip.me\n' > .gitignore; echo .env > .worktreeinclude; echo SECRET=1 > .env; echo no > skip.me
printf '#!/bin/sh\necho "$TTB59_WORKTREE_NAME $TTB59_PORT" > ready\n' > .ttb59/setup; chmod +x .ttb59/setup
git add -A; git commit -qm first
out=$(r worktree new task --json); w="$dir/repo/.ttb59/worktrees/task"
check "made on its own branch" "$(git -C "$w" branch --show-current)" task
check "included file copied" "$out$(cat "$w/.env")" 'SECRET=1'
check "other ignored files stay" "$(ls "$w/skip.me" 2>&1)" "No such file"
for _ in $(seq 40); do [ -s "$w/ready" ] && break; sleep 0.1; done
check "setup ran" "$(sed -E "s/ [2-5][0-9]{3}0$/ PORT/" "$w/ready")" "task PORT"
check "git status stays clean" "x$(git status --porcelain)x" xx
check "listed with its pane" "$(r worktree ls --json)" '"managed":true,"panes":['
check "refuses while a pane is inside" "$(r worktree rm task)" "--close-panes"
echo change > "$w/note"
check "refuses to drop changes" "$(r worktree rm task --close-panes)" "--force"
check "removes" "$(r worktree rm task --close-panes --force)" "refs/ttb59/trash/task"
check "the change can come back" "$(git show refs/ttb59/trash/task:note)" change
check "gone, merged branch too" "$(ls "$w" 2>&1; git branch --list task | wc -l)" "No such file"
check "a name of its own" "$(r worktree new | head -1)" "/.ttb59/worktrees/"
exit $bad
