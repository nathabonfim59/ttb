#!/usr/bin/env bash
# Tabs with a worktree, tabs that sleep and stopped workspaces, with a stand-in agent.
# Usage: scripts/tabs.sh bin/ttb59
set -uo pipefail
here=$(realpath "$(dirname "$0")"); real=$(realpath "$1"); fake=$(mktemp -d); mkdir "$fake/bin"
printf '#!/bin/bash\necho "agent $*"; exec -a claude sleep 40\n' > "$fake/bin/claude"
# The first connection fails; the next is a shell.
printf '#!/bin/bash\nif [ -e "%s/up" ]; then echo connected; exec -a ssh sleep 40; fi\ntouch "%s/up"; echo no route; exit 255\n' "$fake" "$fake" > "$fake/bin/ssh"
chmod +x "$fake/bin/"*; ln -s "$real" "$fake/bin/ttb59"; export PATH="$fake/bin:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
act() { pre ' '; key "$1"; key --key enter; }
panes() { inner pane ls --json; }
git init -q -b main .; mkdir .ttb59; printf '#!/bin/sh\necho set-up-$TTB59_WORKTREE_NAME\n' > .ttb59/setup; chmod +x .ttb59/setup; touch uv.lock; git add -A; git commit -qm one
sleep 0.6
act 'new worktree tab'; check "the dialog suggests a base" "$(screen)" "Base Branch"; check "and offers agents" "$(screen)" "Shell"
key --key C-u; key 'one-tree'; key --key tab --key tab --key tab; key 'claude'; key --key tab; key 'fix it'; key --key enter
check "a script of the repository has to be agreed to" "$(screen)" "Run it, also next time"; key --key enter; sleep 2.5
check "the worktree is there" "$(git worktree list)" ".ttb59/worktrees/one-tree"; check "set up, with the agent at its task" "$(screen)" "agent fix it"; check "after the script" "$(screen)" "set-up-one-tree"
check "the tab that made it is gone" "$(inner tab ls w | wc -l)" 3
echo x > .ttb59/worktrees/one-tree/new.txt; act 'close tab'; check "a running agent isn't closed without asking" "$(screen)" 'Close anyway'; key --key down; key --key enter; check "closing the tab offers to remove it" "$(screen)" "Discard Changes & Remove"
key --key down; key --key enter; sleep 0.8; check "removed" "$(git worktree list | wc -l)" 1; check "with a copy kept" "$(git show refs/ttb59/trash/one-tree:new.txt 2>&1)" x
act 'new worktree tab'; key --key C-u; key 'two-tree'; key --key enter; sleep 2; check "the script is known now" "$(screen)" "set-up-two-tree"
sleep 0.5; act 'close tab'; key --key down; key --key enter; sleep 0.4; check "a clean one can go too" "$(screen)" "Remove Worktree"; key --key enter; check "keeping it" "$(git worktree list)" two-tree
# Sleeping.
sleep 0.4; key 'echo before-sleep' --enter; check "back in the first tab" "$(shell)" before-sleep; act 'new tab'; sleep 0.5; first=$(inner tab ls w | sed -n 2p | cut -f1); sp=%$(panes | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
pid=$(inner pane state $sp | grep -o '"pid":[0-9]*' | head -1 | cut -d: -f2)
inner send $sp 'sleep 30' --enter; sleep 0.4; check "what runs isn't ended without asking" "$(inner tab sleep $first)" "sleep is still running"
check "unless forced" "$(inner tab sleep $first --force; inner tab ls w | grep "$first")" "(asleep)"; sleep 0.8
check "its shell is gone" "$(ps -p "${pid:-1}" -o pid= | wc -l)" 0; check "the sidebar shows it" "$(screen | head -5)" " z "
check "it can't be read" "$(inner capture $sp)" "is asleep"; inner server stop >/dev/null; sleep 0.5
outer send $p --key C-c; outer send $p "clear; env -u TTB59_PANE -u TTB59_WS SHELL=/bin/bash TTB59_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1.8
check "it sleeps through a restart" "$(inner tab ls w | grep "$first")" "(asleep)"
inner send $sp 'echo awake-$((40+2))' --enter; sleep 1; check "typing into it wakes it" "$(inner capture $sp)" "awake-42"; check "with what it showed" "$(inner capture $sp --scrollback)" "before-sleep"
# Workspaces.
inner new "$dir/repo" --name other >/dev/null; pre ' '; key --key escape; act 'switch workspace'; check "the switcher" "$(screen)" "other"; key 'other'; key --key C-e; check "a row has a menu" "$(screen)" "Stop…"
key 'stop' --enter; key --key down; key --key enter; sleep 0.5; check "a stopped workspace sleeps" "$(inner tab ls other)" "(asleep)"
act 'switch workspace'; key 'other' --enter; sleep 0.8; check "going there wakes it" "$(inner tab ls other | grep -c asleep)" 0; act 'switch workspace'; key 'w' --enter; sleep 0.5
exit $bad
