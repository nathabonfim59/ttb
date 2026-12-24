#!/usr/bin/env bash
# The agents' inbox and board, and status read from the screen of agents without hooks, through
# the terminal client. Usage: scripts/inbox.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf" "$dir/bin" "$dir/one" "$dir/two"; export SHELL=/bin/bash HOME="$dir" TTB59_CONFIG_DIR="$dir/conf"
outer() { TTB59_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB59_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
printf 'PS1="> "\n' > "$dir/.bashrc"; git init -q "$dir/one"; git init -q "$dir/two"
# An agent with no hooks: works for a moment, asks, and goes on after an answer.
cat > "$dir/bin/aider" <<A
#!$(command -v python3)
import sys, time
def show(*l): print("\033[2J\033[H" + "\n".join(l), flush=True)
print("\033]0;" + sys.argv[1] + "\007", end="")
while True:
    show("⠹ Thinking (esc to interrupt)"); time.sleep(1)
    show("Run " + sys.argv[1] + "?", "❯ 1. Yes", "  2. No"); got = input()
    show("⠹ Working (esc to interrupt)"); time.sleep(1)
    show("finished with " + got, "> "); input()
A
chmod +x "$dir/bin/aider"
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
python3 -I - "$dir/out/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); s.settimeout(5)
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":24,"cols":130}}\n' % sys.argv[2].encode()); s.recv(4096)
P
screen() { outer capture $p; }
key() { outer send $p "$@"; sleep 0.35; }
inner new "$dir/one" --name w >/dev/null; a=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
b=%$(inner tab new w --cwd "$dir/two" --json | grep -o '"pane":[0-9]*' | cut -d: -f2)
inner send "$a" "$dir/bin/aider alpha" --enter
check "an agent without hooks is seen working" "$(inner wait "$a" --until working --timeout 5 --json)" '"status":"working"'
check "and asking, with its question" "$(inner wait "$a" --until waiting --timeout 5 --json)" 'Run alpha?'
key "env -u TTB59_PANE -u TTB59_WS TTB59_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1.5
check "the status line says that one needs you" "$(screen | tail -1)" "1 agent needs you"
inner send "$b" "$dir/bin/aider beta" --enter; inner wait "$b" --until waiting --timeout 5 >/dev/null; sleep 0.8
key --key C-b; key A; sleep 0.6
check "the inbox lists them" "$(screen | grep -c 'aider.*Run ')" 2
check "the longest waiting on top" "$(screen | grep -m1 -A1 '●')" "alpha"
check "with the terminal of the one picked" "$(screen)" "❯ 1. Yes"
key --key down; sleep 0.4; check "another one's terminal" "$(screen | grep -c '│Run beta?')" 1
key --key enter; key 'sure' --enter; check "keys go to it after enter" "$(inner wait "$b" --until done --timeout 6 --json)" '"status":"done"'
sleep 0.6; check "and its answer shows" "$(screen)" "finished with sure"
key --key escape; key m; sleep 0.6; check "one dealt with is put away" "$(screen)" "Other agents (1)"
check "and only the other needs you" "$(screen | tail -1)" "1 agent needs you"
key /; key 'bet'; check "search finds it" "$(screen)" "beta"; key --key escape
key b; sleep 0.4; check "the board has a column for each status" "$(screen | sed -n 3p)" "Waiting 1"
check "with the finished one in its own" "$(screen | sed -n 3p)" "Done 1"
key l; key --key enter; sleep 0.4; check "enter on a card opens its terminal" "$(screen)" "finished with sure"
key --key escape; key q; sleep 0.4; check "q goes back to the tabs" "$(screen | grep -c 'Kanban')" 0
inner send "$b" --key C-c; sleep 1.5; key --key C-b; key B; sleep 0.8; check "one that ended is under exited" "$(screen | sed -n 3p)" "Exited 1"
# With hooks the question comes along, and a reminder after it doesn't take it away.
says() { TTB59_SOCKET="$dir/in/s.sock" TTB59_PANE=${c#%} "$t" hook claude <<<"$1"; }
c=%$(inner tab new w --cwd "$dir/one" --json | grep -o '"pane":[0-9]*' | cut -d: -f2); inner send "$c" "sleep 60" --enter; sleep 0.4
says '{"hook_event_name":"UserPromptSubmit","session_id":"q1"}'
says '{"hook_event_name":"PermissionRequest","session_id":"q1","tool_name":"Bash","tool_input":{"command":"make clean"}}'
says '{"hook_event_name":"Notification","session_id":"q1","message":"needs your permission"}'
check "what it asks is in the list of agents" "$(inner agents --json)" '"prompt":"Bash: make clean"'
says '{"hook_event_name":"PostToolUse","session_id":"q1"}'; check "until it is answered" "$(inner agents --json | grep -c 'make clean')" 0
# Nobody left to pick: the place for a terminal is empty, not full of dividers.
key --key escape; inner new "$dir/two" --name quiet >/dev/null; key --key C-b; key d; sleep 0.5; key "clear; env -u TTB59_PANE -u TTB59_WS TTB59_SOCKET=$dir/in/s.sock $t attach quiet" --enter; sleep 1.2; key --key C-b; key A; sleep 0.6
s=$(screen); check "without agents the inbox says so" "$s" "No agent is running"; check "and leaves the rest empty" "$(grep -c Kanban <<<"$s") $(grep -c '│││' <<<"$s")" "1 0"
exit $bad
