#!/usr/bin/env bash
# A built ttb on Windows, run from Git's bash: the command line, the server and its shells.
# Usage: scripts/win.sh bin/ttb.exe [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); pics=${2:-}; dir=$(mktemp -d); wdir=$(cygpath -m "$dir")
[ -n "$pics" ] && mkdir -p "$pics"
# Arguments like /c or /tmp stay as they are.
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'
export TTB_CONFIG_DIR="$wdir/conf" TTB_SOCKET="$wdir/s.sock" TTB_UPDATE_URL=file:///nowhere
mkdir -p "$dir/conf" "$dir/work"
trap 'timeout 10 "$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2" | head -40; bad=1; fi; }
r() { timeout 20 "$t" "$@" 2>&1; }
# Waits until a pane shows something.
shows() { for _ in $(seq 40); do s=$(r capture "%$1"); [[ "$s" == *"$2"* ]] && break; sleep 0.25; done; echo "$s"; }
first() { r pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2; }
check "version" "$(r version)" "ttb "
r nonsense >/dev/null; check "usage errors exit 2" "$?" 2
check "nothing runs yet" "$(r server status)" "no server"
check "new workspace" "$(r new "$wdir/work" --name demo; r ls)" demo
[ $bad = 0 ] || { cat "$dir"/state/*.log; }
p=$(first)
check "a shell's prompt" "$(shows "$p" 'work>')" 'work>'
r send "%$p" 'echo "id=$env:TTB_PANE" ("a"*3 + "b")' --enter
check "typed lines run" "$(shows "$p" aaab)" "id=$p"
check "the prompt's folder" "$(r send "%$p" 'cd C:\Windows' --enter; sleep 2; r pane ls --json)" '"cwd":"C:/Windows"'
use=$(r procs "%$p" --json); mem=$(grep -o '"rss_kb":[0-9]*' <<<"$use" | head -1 | cut -d: -f2); ms=$(grep -o '"cpu_ms":[0-9]*' <<<"$use" | head -1 | cut -d: -f2)
# A PowerShell takes tens of megabytes and has worked a moment.
check "what its programs take" "$([ "${mem:-0}" -gt 10000 ] && [ "$mem" -lt 4000000 ] && [ "${ms:-0}" -gt 20 ] && [ "$ms" -lt 600000 ] && echo sane || echo "$use")" sane
q=$(r split "%$p" --h); check "split" "$q" %
check "split shows in the tree" "$(r ls --json)" '"Split"'
# A program that runs each command in a shell of its own, as an agent does.
cat > "$dir/agent.ps1" <<'A'
param($ttb, $bash)
foreach ($line in 'use demo', 'use --json', 'group new made --color blue', 'group ls') { & $bash -c "'$ttb' $line 2>&1; true" }
A
said=$(timeout 60 powershell -NoProfile -ExecutionPolicy Bypass -File "$wdir/agent.ps1" "$(cygpath -m "$t")" "$(cygpath -m "$(which bash)")" 2>&1)
check "what an agent chose holds for its next shell" "$said" '"name":"demo"'
check "and a group is made there" "$said" $'\tmade\tblue\t'
check "but not for others" "$(r use)" "nothing is chosen"
check "run streams output" "$(r run -- cmd /c 'echo hi& exit 7')" hi
r run -- cmd /c 'exit 7' >/dev/null; check "run passes the exit code" "$?" 7
check "é and 漢字 come through" "$(r run -- "$(cygpath -m "$(which bash)")" -c 'printf "é 漢字\n"')" "é 漢字"
r send "%$p" 'Start-Sleep 1; echo finished' --enter; sleep 0.4
r wait "%$p" --until free --timeout 10; check "wait for a command" "$(r capture "%$p" --tail 4)" finished
# An agent is a program of its own; what is built into the shell doesn't count as one.
r send "%$p" 'ping -n 30 127.0.0.1' --enter; sleep 1.5
printf '{"hook_event_name":"UserPromptSubmit","prompt":"count","session_id":"s1"}' | TTB_PANE=$p timeout 20 "$t" hook claude; check "an agent reports" "$(r agents --json)" '"status":"working"'; [[ "$(r agents --json)" == *working* ]] || { r pane ls --json; r procs --json; }
printf '{"hook_event_name":"SessionEnd"}' | TTB_PANE=$p timeout 20 "$t" hook claude; check "and leaves" "$(r agents --json)" '"agents":[]'
r send "%$p" --key C-c; r wait "%$p" --until free --timeout 5 >/dev/null
r send "%$p" 'Start-Sleep 30' --enter; sleep 0.6
r wait "%$p" --until free --timeout 1 >/dev/null; check "wait times out with 124" "$?" 124
r send "%$p" --key C-c; r wait "%$p" --until free --timeout 5; check "ctrl-c" "$?" 0
r pane close "$q"; sleep 0.8; check "closing a pane collapses the split" "$(r ls --json)" "\"root\":{\"Leaf\":{\"pane\":$p}}"
r send "%$p" exit --enter; sleep 1.5; check "a pane goes with its shell" "$(r pane ls)" ""
[ "$(first)" != "$p" ] || { echo "FAIL the pane is still there"; bad=1; }
# Other shells.
bash=$(cygpath -m "$(which bash)")
for shell in cmd powershell "$bash"; do
    printf '{"shell":{"program":"%s"}}' "$shell" > "$dir/conf/config.json"; sleep 2.5
    ws=x$RANDOM; r new "$wdir/work" --name $ws >/dev/null; sleep 3; p=$(first)
    r send "%$p" 'echo shell-$((1+1)) %OS%' --enter; sleep 1
    echo "== $shell"; r capture "%$p"
    r send "%$p" 'cd /' --enter; sleep 2; r pane ls --json | tr '{' '\n' | grep "\"pane\":$p," | grep -o '"cwd":"[^"]*"'
done
# The page for the phone.
"$t" phone --port 45959 < /dev/null > "$dir/said" 2>&1 & served=$!
for _ in $(seq 40); do grep -q '^Code' "$dir/said" && break; sleep 0.25; done
code=$(grep -oE '#[A-Z0-9]{8}' "$dir/said" | tr -d '#'); token=$(curl -s -m 9 -X POST "http://127.0.0.1:45959/pair?code=$code&name=test" | grep -oE '"token":"[^"]*' | cut -d'"' -f4)
check "a phone is paired" "${#token} $(r phone ls)" "43 test"; check "and sees the workspaces" "$(curl -s -m 9 -H "Authorization: Bearer $token" http://127.0.0.1:45959/api/all)" '"name":"demo"'
check "and a screen" "$(curl -s -m 9 -H "Authorization: Bearer $token" "http://127.0.0.1:45959/api/screens?panes=$p:0:")" "shell-"
check "a program runs for it" "$(curl -s -m 20 -H "Authorization: Bearer $token" -d '{"argv":["git","--version"],"cwd":"~"}' "http://127.0.0.1:45959/api/call?method=exec")" "git version"; check "the app is there" "$(curl -si -m 9 http://127.0.0.1:45959/app.webmanifest | tr -d '\0' | head -3)" "manifest+json"; kill $served 2>/dev/null
# What was open comes back.
check "restart" "$(r server restart; r ls)" "$ws"
echo "== log"; tail -5 "$dir"/state/server.log
check "nothing crashed" "$(cat "$dir"/state/crash*.log 2>/dev/null; echo none)" none
exit $bad
