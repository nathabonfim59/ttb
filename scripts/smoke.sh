#!/usr/bin/env bash
# End-to-end check of a built ttb59 with its own socket. Usage: scripts/smoke.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"
export TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh
trap '"$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in '$2'"; bad=1; fi; }
r() { timeout 20 "$t" "$@" 2>&1; }
ws=$(r new /tmp --name demo); check "new workspace" "$(r ls)" demo
p=$(r pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
check "starts in the folder" "$(r send %$p 'pwd' --enter; sleep 0.4; r capture %$p)" /tmp
check "environment" "$(r send %$p 'echo id=$TTB59_PANE' --enter; sleep 0.4; r capture %$p)" "id=$p"
q=$(r split %$p --h); check "split" "$q" %
check "split shows in the tree" "$(r ls --json)" '"Split"'
check "run streams output" "$(r run -- sh -c 'echo hi; exit 7')" hi
r run -- sh -c 'exit 7' >/dev/null; check "run passes the exit code" "$?" 7
r send %$p 'sleep 1; echo finished' --enter; sleep 0.2
r wait %$p --until free --timeout 10; check "wait for a command" "$(r capture %$p --tail 3)" finished
r wait %$p --until free --timeout 1 >/dev/null; check "wait on a free pane" "$?" 0
r send %$p 'sleep 30' --enter; sleep 0.3
r wait %$p --until free --timeout 1 >/dev/null; check "wait times out with 124" "$?" 124
r send %$p --key C-c; r wait %$p --until free --timeout 5; check "ctrl-c" "$?" 0
r pane close "$q"; sleep 0.8; check "closing a pane collapses the split" "$(r ls --json)" "\"root\":{\"Leaf\":{\"pane\":$p}}"
r nonsense >/dev/null; check "usage errors exit 2" "$?" 2
exit $bad
