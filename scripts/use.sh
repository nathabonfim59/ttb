#!/usr/bin/env bash
# What `ttb use` chose, for programs that run each command in a shell of its own. Usage: scripts/use.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir -p "$dir/conf" "$dir/far" "$dir/bin"
export t dir TTB_SOCKET="$dir/s.sock" SHELL="${WITH_SHELL:-/bin/bash}" TTB_CONFIG_DIR="$dir/conf"; unset TTB_PANE TTB_WS TTB_USED TTB_MACHINE
trap 'timeout 9 "$t" server stop >/dev/null 2>&1; TTB_SOCKET="$dir/far/s.sock" timeout 9 "$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
# An agent: every line it gets is run by a new shell.
cat > "$dir/agent" <<'A'
#!/usr/bin/env python3
import subprocess, sys
for line in sys.stdin: print(subprocess.run(['bash', '-c', line + '\ntrue'], capture_output=True, text=True, start_new_session=True, stdin=subprocess.DEVNULL, timeout=30, errors='replace').__getattribute__('stdout').strip(), flush=True)
A
agent() { sed 's/ttb /timeout 20 "$t" /g; s/$/ 2>\&1/' | timeout 60 python3 -I "$dir/agent"; }
check "nothing is chosen at first" "$(agent <<<'ttb use')" "nothing is chosen"
said=$(agent <<'L'
ttb new / --name one --use
ttb use --json
ttb exec -- 'echo from-$((40 + 2))'
ttb split --v --use
ttb use
ttb tab new --json
ttb ws tree
L
); check "a new workspace is chosen, and its pane" "$said" '"name":"one","pane":'
check "a line runs there without a name" "$said" from-42
# Also in the bash that macOS has, which is from 2007.
old=$(agent <<'L'
ttb new / --name old --use
ttb exec -- '(echo in-$((3 * 5)))'
ttb exec -- 'false'; echo "code $?"
ttb exec -- 'for i in 1 2; do echo n$i; done; echo "$_ $?"'
ttb send '' --enter; sleep 0.4; ttb exec -- 'echo after-$((2 + 1))'
ttb send 'sleep 2' --enter; sleep 0.7; ttb exec -- 'echo no'
ttb wait --until free --timeout 9; ttb exec -- 'echo again-$((4 + 4))'
ttb ws rm old
L
); check "a line in parentheses" "$old" in-15
check "its exit code" "$old" "code 1"
check "a loop" "$old" $'n1\nn2\nn2 0'
check "after an empty line" "$old" after-3
check "a pane with a command going is busy" "$old" "is busy"
check "and free after it" "$old" again-8
p=$(timeout 9 "$t" ls --json | python3 -Ic 'import json,sys; print(json.load(sys.stdin)["workspaces"][0]["tabs"][0]["active"])')
check "then the pane that was split off" "$said" "one %$p"
timeout 9 "$t" new / --name two >/dev/null
check "another agent has none of that" "$(agent <<<'ttb use')" "nothing is chosen"
a=$( (printf 'ttb use one\nsleep 0.6\nttb use\n' | agent | tail -1) & (printf 'sleep 0.2\nttb use two\nttb use\n' | agent | tail -1); wait); check "two at once each have their own" "$(sort <<<"$a" | tr '\n' ' ')" "one, no pane two, no pane"
check "a workspace alone chooses no pane" "$(printf 'ttb use two\nttb capture\n' | agent)" "a workspace is chosen, but no pane"
check "a pane brings its workspace" "$(printf "ttb use %%$p\nttb use --json\n" | agent | tail -1)" "\"name\":\"one\",\"pane\":$p,\"machine\":null"
check "a name still goes first" "$(printf 'ttb use two\nttb ws tree one\n' | agent)" "one ("
check "and so does --ws" "$(printf 'ttb use two\nttb group new g --ws one\nttb group ls one\n' | agent)" $'\tg\t'
check "none forgets it" "$(printf 'ttb use two\nttb use none\nttb use\n' | agent)" "nothing is chosen"
check "what isn't there can't be chosen" "$(printf 'ttb use three\nttb use %%99999\nttb use\n' | agent | tr '\n' ' ')" "no workspace three ttb: no pane %99999 ttb: nothing is chosen"
check "in a pane it goes before that one" "$(TTB_WS=1 TTB_PANE=$p agent <<<$'ttb use two\nttb use')" "two, no pane"
check "another number of the same process isn't it" "$(printf 'ttb use two\nperl -pi -e "s/began.:./$&9/" "$dir"/use-*; true\nttb use\n' | agent)" "nothing is chosen"
check "for one shell there are variables" "$(eval "$(timeout 9 "$t" use %"$p" --export)"; timeout 9 "$t" use --json)" "\"name\":\"one\",\"pane\":$p"
check "which go before what was chosen" "$(printf "ttb use two\neval \"\$(ttb use %%$p --export)\"; ttb use\n" | agent | tail -1)" "one %$p"
check "nobody to remember it for" "$(timeout 9 "$t" run -- sh -c "'$t' use one; true" 2>&1)" "nobody to remember it for"
check "and then nothing is made" "$(timeout 9 "$t" run -- sh -c "'$t' new / --name three --use; true" >/dev/null 2>&1; timeout 9 "$t" ls | grep -c three)" 0
cat > "$dir/bin/ssh" <<'S'
#!/bin/bash
while [[ $1 == -* ]]; do [[ "$1" =~ ^-[opJ]$ ]] && shift; shift; done
shift; export HOME="$dir/far" TTB_SOCKET="$dir/far/s.sock" PATH="$dir/far/.local/bin:$PATH"; unset TTB_WS TTB_PANE TTB_USED; exec sh -c "$*"
S
chmod +x "$dir/bin/ssh"; chmod 700 "$dir/far"; mkdir -p "$dir/far/.local/bin"; ln -s "$t" "$dir/far/.local/bin/ttb"; export PATH="$dir/bin:$PATH"
far=$(printf 'ttb -m box new --name away --use\nttb exec -- echo hello-there\nttb use\nttb ls\nttb -m other ls\nttb use none\nttb ls\n' | agent)
check "a machine is chosen along" "$far" "on box"
check "and runs the line" "$far" hello-there
check "and lists its own" "$(sed -n 3,6p <<<"$far")" away
check "none comes back here" "$(tail -2 <<<"$far")" $'two\t'
left=$(find "$dir" -maxdepth 1 -name 'use-*' | wc -l); check "those of ended programs are cleared away" "$([ "$left" -le 2 ] && echo few || echo "$left")" few
exit $bad
