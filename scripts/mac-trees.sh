#!/usr/bin/env bash
# The page about worktrees in the window on macOS. Needs what mac.sh needs.
# Usage: scripts/mac-trees.sh bin/ttb [folder for pictures]
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); . "$here/mac-hands.sh"; [ -n "$pics" ] && pics=$(realpath "$pics")
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@localhost GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@localhost
mkdir -p "$dir/conf"; root=$dir/repo; far=$dir/apart; . "$here/checkouts-scene.sh"
soon() { for _ in $(seq 12); do s=$(reader); [[ "$s" == *"$2"* ]] && break; sleep 0.4; done; check "$1" "$s" "$2"; }
act() { events 'keystroke "p" using command down'; sleep 0.6; text "$1"; sleep 0.6; events 'key code 36'; sleep 1; }
click() { local at; at=($(spot "$1")); echo "$1 at ${at[*]}"; timeout 20 osascript -l JavaScript -e "ObjC.import('CoreGraphics'); ObjC.import('unistd'); for (const k of [5, 1, 2]) { \$.CGEventPost(0, \$.CGEventCreateMouseEvent(\$(), k, { x: ${at[0]:-0}, y: ${at[1]:-0} }, 0)); \$.usleep(120000) }" >/dev/null 2>&1; sleep 1; }
"$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 4; events 'set position of window "ttb" of process "ttb" to {0, 30}' >/dev/null; events 'set size of window "ttb" of process "ttb" to {1150, 700}' >/dev/null; reader >/dev/null
soon "so many worktrees are worth a word" "Turn On Worktrees"; shot trees-hint
echo '{"module_worktrees": true, "module_github": false}' > "$dir/conf/config.json"; sleep 2.5
"$t" tab new --cwd "$far/busy" >/dev/null; "$t" tab new --cwd "$far/busy" >/dev/null; sleep 2
act 'right panel: worktrees'; soon "the page has those that are done with" "Finished"; soon "and says how they ended" "merged as #211"; soon "with what isn't committed" "2 changed"; shot trees
text /; text bus; events 'key code 36'; sleep 0.6; events 'key code 49'; soon "a row opens in place" "b.txt, new.txt"; shot trees-open
events 'key code 36'; soon "Enter shows its history" "Not committed: b.txt, new.txt"; shot trees-history; check "without what only ttb needs" "$(reader | grep -c "loose /")" 0; events 'key code 125'; soon "and its commit" "busy one"; events 'key code 53'; sleep 0.5
act 'clean up worktrees'; soon "the box says what goes" "Remove 2"; shot trees-clean; events 'key code 36'
for _ in $(seq 30); do [ -d "$far/squashed" ] || [ -d "$far/merged" ] || break; sleep 0.3; done
check "both are gone" "$(ls "$far" | tr '\n' ' ')" "busy quiet secret "; soon "it can be undone" "Undo"; shot trees-undo; click Undo
for _ in $(seq 30); do [ -d "$far/squashed" ] && [ -d "$far/merged" ] && break; sleep 0.3; done; sleep 1; shot trees-back
check "and is" "$(ls "$far" | tr '\n' ' ')" "busy merged quiet secret squashed "; check "on their branches" "$(git -C "$far/squashed" branch --show-current)" squashed
"$t" tab select "$("$t" tab ls --json | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)" >/dev/null; sleep 1.5
act 'right panel: worktrees'; text d; soon "d shows all that one has" "busy: All Changes"; shot trees-diff; events 'key code 53'; sleep 0.5
act 'right panel: worktrees'; text m; sleep 0.6; text bring; sleep 0.4; shot trees-bring; events 'key code 36'; sleep 2; shot trees-brought
check "its changes can be brought here, all of them" "[$(git -C "$root" status --porcelain | tr '\n' ' ')]" "[ M b.txt ?? new.txt ]"
check "a shell keeps one" "$("$t" worktree rm busy --force 2>&1)" "2 panes are still in there"
check "unless it may be closed" "$("$t" worktree rm busy --force --close-panes 2>&1)" "removed $far/busy"; check "nothing stays behind" "$(ls "$far" | tr '\n' ' ')" "merged quiet secret squashed "
cat "$dir/win.log"; exit $bad
