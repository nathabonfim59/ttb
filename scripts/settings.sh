#!/usr/bin/env bash
# What `config.json` changes about new panes, agents and the mouse, through the terminal client.
# Usage: scripts/settings.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/home"; export SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" HOME="$dir/home"
outer() { TTB59_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB59_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; mkdir "$dir/conf" "$dir/start" "$dir/bin"
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
cat > "$dir/conf/config.json" <<J
{"shell": {"program": "bash", "args": ["--norc", "--noprofile"]}, "env": {"MINE": "from-config", "TTB59_X": "no"},
 "working_directory": {"strategy": "custom", "path": "$dir/start"}, "agent_commands": {"cc": "claude"},
 "agent_launch": {"codex": "cx --profile work"}, "sidebar_collapsed": true, "clipboard_trim_trailing_spaces": true}
J
screen() { outer capture $p; }
key() { outer send $p "$@"; sleep 0.3; }
key "cd /tmp; env -u TTB59_PANE -u TTB59_WS TTB59_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.3
key --key C-b; key c; sleep 0.8
key 'echo "[$BASH_VERSINFO] $0 $MINE ($TTB59_X) $PWD"' --enter; sleep 0.5
check "the shell and environment are the ones asked for" "$(screen)" "bash from-config ()"
check "a tab starts where the setting says" "$(screen)" "$dir/start"
key 'exec -a cc sleep 20' --enter; sleep 0.8
check "your own name for an agent is known" "$(inner agents)" claude
key --key C-b; key c; sleep 0.8; key 'exec -a cx sleep 20' --enter; sleep 0.8
check "and one from agent_launch" "$(inner agents)" codex
key --key C-b; key c; sleep 0.8
key "clear; echo 'go https://x.test/a?b=1&c=2, (one two)'" --enter; sleep 0.5
click() { key $'\e[<'"$1;$2"';1M'; key $'\e[<'"$1;$2"';1m'; }
key $'\e[<2;5;1M'; sleep 0.3
check "a right click opens the menu of the pane" "$(screen)" "Copy Working Directory"
key 'split right'; key --key enter; sleep 0.8
check "which works" "$(inner pane ls --json | grep -o '"cols":[0-9]*' | sort | uniq -c | sort -rn | head -5)" '"cols":40'
sed -i 's/"program": "bash", "args": \["--norc", "--noprofile"\]/"program": "no-such-shell"/' "$dir/conf/config.json"; key --key C-b; key c; sleep 1
key 'echo still-$((1+1))' --enter; sleep 0.5
check "a shell that isn't there doesn't lock you out" "$(screen)" still-2
key --key C-b; key s; key 'copy_on_sel'; key --key enter; check "a setting is found by its key, and marked when changed" "$(screen)" "on  ●"
key --key C-e; key --key down --key enter; check "and goes back" "$(grep -c copy_on_select "$dir/conf/config.json") $(screen)" "0 "
key 'only what'; key --key enter; check "only what was changed" "$(screen)" "Hide the sidebar"; check "without the rest" "[$(screen | grep -c 'Smooth\|Wrap long')]" "[0]"
key --key escape; mkdir -p "$dir/home/.claude"; echo "{}" > "$dir/home/.claude/settings.json"; key --key C-b; key s; key 'agent hooks' --enter; check "hooks are listed in the settings" "$(screen)" "not installed"; key 'claude' --enter; key --enter; sleep 0.6; check "and installed there" "$(cat "$dir/home/.claude/settings.json")" "ttb59 hook claude"
exit $bad
