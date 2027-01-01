#!/usr/bin/env bash
# The page about worktrees where git takes long, as on Windows, a slow disk or with very many of them: it says that it
# loads, and never shows a list that isn't whole. Usage: scripts/slowtrees.sh bin/ttb
set -uo pipefail
here=$(dirname "$(realpath "$0")"); . "$here/inside.sh"
root=$PWD; far=$dir/apart; . "$here/checkouts-scene.sh"
printf '#!/bin/sh\nsleep 2; exit 1\n' > "$dir/slow"; chmod +x "$dir/slow"; git config core.fsmonitor "$dir/slow"
# Waits up to so many seconds for something on the page; a list with only a part of them is never there meanwhile.
part=; until_() { for _ in $(seq $(($2 * 3))); do s=$(screen); [[ "$s" == *"In use"* && "$s" != *quiet* ]] && part=$s; [[ "$s" == *"$1"* ]] && break; sleep 0.3; done; }
echo '{"module_worktrees": true, "module_github": false}' > "$dir/conf/config.json"; sleep 2.4
pre ' '; key 'right panel: worktrees'; key --key enter; until_ quiet 30; check "the page lists them, later" "$s" quiet; check "all of them" "$s" squashed
git worktree add -q -b late "$far/late" main; key r; until_ late 50; check "a new one comes" "$s" late
check "and nothing was missing in between" "[$part]" "[]"
exit $bad
