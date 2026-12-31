#!/usr/bin/env bash
# Everything a change has to pass: type check, unit tests, build and the end-to-end scripts, which
# run side by side on their own sockets, as many as there are cores. Stops at the first stage that fails.
set -uo pipefail
cd "$(dirname "$0")/.."
blood check || exit 1
blood test sys vt server cli client gui phone || exit 1
rm -f bin/ttb
blood build --dev -o bin/ttb || exit 1
out=$(mktemp -d); trap 'rm -rf "$out"' EXIT
# No check asks GitHub for a new version.
export TTB_UPDATE_URL=file:///nowhere
bad=0; declare -A pids
# They mostly wait, so there can be more than cores. The longest ones start first.
most=$(($(nproc) * 3 / 2)); [ "$most" -lt 3 ] && most=3
for s in filetabs way waywin nvim nvimend nvimwin fields winfields prompt editor tongues servers versions long small rest names zoom handed places apart moved sessions reader phone message changes commits goalong diff git history seek menus panel tabs hub issues tailnet carry fonts emoji hosts shells strip launch pictures preview leftovers files groups headless use themes window drag dragged linger smoke attach restore agents verbs worktree reconnect crossing settings desktop viewer pointer sweep asking layout paths given pulling several writing renew inbox x11 ibus updates before takeover hostkey named picked logins colors thumbs comeback naming; do while [ "$(jobs -rp | wc -l)" -ge "$most" ]; do sleep 0.1; done; (TIMEFORMAT=%0R; time timeout 120 "scripts/$s.sh" bin/ttb >"$out/$s" 2>&1) 2>"$out/$s.took" & pids[$s]=$!; done
for s in "${!pids[@]}"; do
    if wait "${pids[$s]}"; then echo "$s ($(cat "$out/$s.took") s): $(grep -c '^ok' "$out/$s") ok"; grep '^skip' "$out/$s"; else echo "$s FAILED"; cat "$out/$s"; bad=1; fi
done
exit $bad
