#!/usr/bin/env bash
# Shell integration, and coming back after the daemon died. Usage: scripts/restore.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/home" "$dir/work"
export TTB59_SOCKET="$dir/s.sock" SHELL=/bin/bash HOME="$dir/home"
trap '"$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
r() { timeout 20 "$t" "$@" 2>&1; }
r new "$dir/home" --name kept >/dev/null
p=%$(r pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
r wait $p --until free --timeout 5; r send $p "cd $dir/work && echo before-the-crash" --enter; r wait $p --until free --timeout 5
check "bash reports its folder" "$(r pane ls)" "$dir/work"
r send $p 'sleep 0.6; (exit 3)' --enter; r wait $p --until free --timeout 5
check "a command sent and waited for has ended" "$(r pane state $p --json)" '"last_exit":3'
# A stand-in agent: the program a session id belongs to.
mkdir "$dir/bin"; printf '#!/bin/bash\necho "agent $*"; exec -a claude sleep 30\n' > "$dir/bin/claude"; chmod +x "$dir/bin/claude"
a=$(r split $p --h); r send $a "export PATH=$dir/bin:\$PATH; claude --model x" --enter; sleep 0.5
echo '{"hook_event_name":"UserPromptSubmit","session_id":"abc-9"}' | TTB59_PANE=${a#%} "$t" hook claude
export PATH="$dir/bin:$PATH"
q=$(r split $p --v); before=$(r ls --json)
sleep 6; own=$(r status --json | grep -o '"pid":[0-9]*' | cut -d: -f2); [ -n "$own" ] && kill -9 "$own"; sleep 0.5
after=$(r ls --json)
check "the layout comes back" "$after" "$before"
check "with what was on screen" "$(r capture $p)" before-the-crash
check "an agent goes on with its session" "$(r capture $a)" "claude --resume abc-9"
check "in the same folder" "$(r send $p 'echo now-in-$PWD' --enter; sleep 0.5; r capture $p)" "now-in-$dir/work"
check "files are private" "$(stat -c %a "$dir/state/layout.json" "$dir/state" | tr '\n' ' ')" "600 700"
# A program that freezes when its terminal goes away, as Muse does, doesn't stay behind; one that chose to goes on.
cat > "$dir/freezes" <<'P'
import os, signal, time
signal.signal(signal.SIGHUP, lambda *a: os.kill(os.getpid(), signal.SIGSTOP))
print("up", flush=True); time.sleep(60)
P
cat > "$dir/stays" <<'P'
import signal, time
signal.signal(signal.SIGHUP, signal.SIG_IGN)
print("up", flush=True); time.sleep(20)
P
new() { "$t" new "$dir" >/dev/null; q=%$("$t" pane ls --all --json | grep -o '"pane":[0-9]*' | cut -d: -f2 | sort -n | tail -1); "$t" wait $q --until free --timeout 5 >/dev/null; "$t" send $q "python3 -I $dir/$1" --enter; sleep 1; }
left() { ps axo stat=,args= | grep "$dir/$1" | grep -v grep; }
"$t" ls >/dev/null; new freezes; "$t" pane close $q >/dev/null; sleep 2.5; check "a program that freezes goes with its pane" "[$(left freezes)]" "[]"
new freezes; new stays; "$t" server stop; check "and with the server" "[$(left freezes)]" "[]"; check "one that ignores it stays" "$(left stays)" python3; pkill -f "$dir/stays"; pkill -9 -f "$dir/freezes"
# What was there stays readable: the new shell starts below all of it, also what is under the cursor.
"$t" ls >/dev/null; "$t" new "$dir/work" >/dev/null; q=%$("$t" pane ls --all --json | grep -o '"pane":[0-9]*' | cut -d: -f2 | sort -n | tail -1); "$t" wait $q --until free --timeout 5 >/dev/null
"$t" send $q 'clear; printf "row-%s\n" 1 2 3 4 5 6; printf "\033[4A"; sleep 60' --enter; sleep 1; "$t" server stop; sleep 0.5; "$t" ls >/dev/null; sleep 1.5; "$t" send $q 'echo new-$((40+2))' --enter; sleep 1
check "a new shell leaves the old screen whole" "$("$t" capture $q | grep -o 'row-.$\|new-42' | tr '\n' ' ')" "row-1 row-2 row-3 row-4 row-5 row-6 new-42"
exit $bad
