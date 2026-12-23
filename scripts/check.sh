#!/usr/bin/env bash
# Everything a change has to pass: type check, unit tests, build and the end-to-end scripts, which
# run side by side on their own sockets, as many as there are cores. Stops at the first stage that fails.
set -uo pipefail
cd "$(dirname "$0")/.."
blood check || exit 1
blood test sys vt server cli client gui || exit 1
rm -f bin/ttb59
blood build --dev -o bin/ttb59 || exit 1
out=$(mktemp -d); trap 'rm -rf "$out"' EXIT
# No check asks GitHub for a new version.
export TTB59_UPDATE_URL=file:///nowhere
bad=0; declare -A pids
most=$(nproc); [ "$most" -lt 3 ] && most=3
for s in smoke attach restore agents window verbs worktree panel files reconnect crossing groups settings desktop viewer drag pointer strip inbox themes shells pictures fonts x11 updates git seek tabs launch hosts hub; do while [ "$(jobs -rp | wc -l)" -ge "$most" ]; do sleep 0.1; done; timeout 50 "scripts/$s.sh" bin/ttb59 >"$out/$s" 2>&1 & pids[$s]=$!; done
for s in "${!pids[@]}"; do
    if wait "${pids[$s]}"; then echo "$s: $(grep -c '^ok' "$out/$s") ok"; else echo "$s FAILED"; cat "$out/$s"; bad=1; fi
done
exit $bad
