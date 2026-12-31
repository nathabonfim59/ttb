#!/usr/bin/env bash
# Worktrees from the command line on Windows, run from Git's bash. Usage: scripts/win-trees.sh bin/ttb.exe
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); t=$(realpath "$1"); dir=$HOME/trees-$$; wdir=$(cygpath -m "$dir"); mkdir -p "$dir/conf"
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' TTB_CONFIG_DIR="$wdir/conf" TTB_SOCKET="$wdir/s.sock" TTB_UPDATE_URL=file:///nowhere
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@localhost GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@localhost
trap 'timeout 10 "$t" server stop >/dev/null 2>&1; cd /; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2" | head -40; bad=1; fi; }
r() { timeout 60 "$t" "$@" 2>&1; }
root=$wdir/repo; far=$wdir/apart; . "$here/checkouts-scene.sh"
time s=$(r worktree ls); echo "$s"
check "the list says what was merged" "$(grep '/squashed' <<<"$s")" merged; check "and what goes on" "$(grep '/busy' <<<"$s")" changed; check "and what is only there" "$(grep '/quiet' <<<"$s")" ahead
check "in JSON too" "$(r worktree ls --json)" '"state":"merged","merged":true,"commits":2'
s=$(r worktree clean --dry-run); check "a dry run says which would go" "$s" "would remove $far/squashed: merged"; check "a file that is only there keeps one" "$s" "kept $far/secret: .env"
check "not with changes" "$(r worktree rm busy)" "uncommitted changes"
check "unless one says so" "$(r worktree rm "$far/busy" --force)" "refs/ttb/trash/busy"; check "its folder goes" "$(ls "$far" | tr '\n' ' ')" "merged quiet secret squashed "
check "it comes back" "$(r worktree restore busy)" "restored $far/busy on busy"; check "with what wasn't committed" "$(git -C "$far/busy" status --porcelain | tr '\n' ' ')" " M b.txt ?? new.txt "
check "Windows' own way to write the folder" "$(r worktree rm "$(cygpath -w "$far/quiet")")" "removed $far/quiet"; r worktree restore quiet
# A shell has the folder open, and Windows doesn't let go of that.
r new "$root" --name demo >/dev/null; r tab new --cwd "$far/busy" >/dev/null; r tab new --cwd "$far/busy" >/dev/null; sleep 5; r pane ls --json | grep -o '"cwd":"[^"]*"'
check "a shell is counted" "$(r worktree ls | grep '/busy')" $'\t2\tchanged'
check "and keeps it" "$(r worktree rm busy --force)" "2 panes are still in there"
check "unless it may be closed" "$(r worktree rm busy --force --close-panes)" "removed $far/busy"; check "nothing stays behind" "$(ls "$far" | tr '\n' ' ')" "merged quiet secret squashed "
# A program that ttb knows nothing of is in there.
(cd "$far/squashed" && exec ping -n 60 127.0.0.1 >/dev/null) & held=$!; sleep 1
check "what another program has open is said" "$(r worktree rm squashed)" "another program still has squashed open"
check "and it stays whole" "$(git -C "$far/squashed" status --porcelain 2>&1)$(git -C "$far/squashed" log --format=%s -1) $(ls "$far/squashed" | tr '\n' ' ') $(git for-each-ref refs/ttb/trash/squashed) $(ls "$far" | grep -c removal)" "two a.txt b.txt   0"
(cd "$far/merged" && exec bash -c 'exec 3<m.txt; exec sleep 60') & open=$!; sleep 1; r worktree rm merged >/dev/null; check "so does one with a file that is open" "$(ls "$far/merged" | tr '\n' ' ')" "a.txt b.txt m.txt"
kill $held $open; sleep 1
s=$(r worktree clean); echo "$s"; check "clean takes the merged ones" "$(ls "$far" | tr '\n' ' ')" "quiet secret "
exit $bad
