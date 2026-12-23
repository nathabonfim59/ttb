#!/usr/bin/env bash
# The heads of the sidebar, the numbers of the switcher, and a shell that never says when it waits.
# Usage: scripts/small.sh bin/ttb59
set -uo pipefail
. "$(dirname "$(realpath "$0")")/inside.sh"
soon() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
git init -q -b trunk .; git commit -q --allow-empty -m one; inner tab new --cwd "$PWD" >/dev/null 2>&1
soon "two tabs on one branch say it in the head" "repo trunk"; sleep 0.6; check "and only there" "$(screen | cut -c1-24 | grep -c trunk)" 1
git worktree add -q -b other ../two; inner tab new --cwd "$dir/two" >/dev/null 2>&1; soon "different branches are said by each" "other"; sleep 0.6; check "both of them" "$(screen | cut -c1-24 | grep -c 'trunk\|other')" 3
inner new "$dir" --name second >/dev/null; inner new "$dir" --name third >/dev/null; sleep 0.6
pre w; soon "the switcher has numbers" "1 second"; key $'\e2'; soon "alt and a number goes there" "third ["
printf 'exec /bin/sh\n' > "$HOME/.bashrc"; pre c; sleep 0.3
echo '{"shell": {"program": "/bin/bash"}}' > "$dir/conf/config.json"; sleep 2.4; pre c; sleep 5; pre i; soon "a shell without its integration is told about" "integration didn't start"
exit $bad
