#!/usr/bin/env bash
# Everything a change has to pass: type check, unit tests, build and the end-to-end scripts, which
# run side by side on their own sockets, as many as there are cores. Stops at the first stage that fails.
# `scripts/check.sh e2e 2/4` runs only the second of four parts of the scripts, with a bin/ttb that is there already.
set -uo pipefail
cd "$(dirname "$0")/.."
part=1 parts=1
if [ "${1:-}" = e2e ]; then
    [[ "${2:-1/1}" =~ ^([1-9][0-9]*)/([1-9][0-9]*)$ ]] && part=${BASH_REMATCH[1]} parts=${BASH_REMATCH[2]} && [ "$part" -le "$parts" ] || { echo "which part? Like 2/4" >&2; exit 2; }
    [ -x bin/ttb ] || { echo "there is no bin/ttb" >&2; exit 2; }
else
    python3 -I scripts/phone-web.py --check || exit 1
    blood check || exit 1
    blood test sys vt server cli client gui phone || exit 1
    rm -f bin/ttb
    blood build --dev -o bin/ttb || exit 1
fi
out=$(mktemp -d); trap 'rm -rf "$out"' EXIT
# No check asks GitHub for a new version.
export TTB_UPDATE_URL=file:///nowhere
bad=0; declare -A pids
# They mostly wait, so there can be more than cores. The longest ones start first, and the parts take turns to pick
# one, so that all take about as long: a new script goes where its time belongs.
most=$(($(nproc) * 3 / 2)); [ "$most" -lt 3 ] && most=3
all=(seek x11 groups pulling prompt commits git writing carry panel tongues way fields several editor checkouts slowtrees hosts thumbs filetabs goalong rest tabs dragged picked servers shells files launch menus pictures history hub comeback diff naming fonts sweep issues long paths pointer strip emoji moved crossing window asking named inbox zoom drag leftovers linger message reader sessions themes winfields restore tailnet handed settings colors places renew waywin apart viewer agents given hostkey names preview small updates attach changes takeover desktop verbs versions layout ibus logins reconnect smoke use before phone phone-push headless nvim nvimend nvimwin worktree ports)
for i in "${!all[@]}"; do [ $((i % parts + 1)) = "$part" ] || continue; s=${all[$i]}; while [ "$(jobs -rp | wc -l)" -ge "$most" ]; do sleep 0.1; done; (TIMEFORMAT=%0R; time timeout 120 "scripts/$s.sh" bin/ttb >"$out/$s" 2>&1) 2>"$out/$s.took" & pids[$s]=$!; done
for s in "${!pids[@]}"; do
    if wait "${pids[$s]}"; then echo "$s ($(cat "$out/$s.took") s): $(grep -c '^ok' "$out/$s") ok"; grep '^skip' "$out/$s"; else echo "$s FAILED"; cat "$out/$s"; bad=1; fi
done
exit $bad
