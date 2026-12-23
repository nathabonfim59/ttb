#!/usr/bin/env bash
# Agent detection, status and hooks, with a stand-in agent. Usage: scripts/agents.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/home" "$dir/bin"
export TTB59_SOCKET="$dir/s.sock" SHELL=/bin/bash HOME="$dir/home" CLAUDE_CONFIG_DIR="$dir/claude"
trap '"$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
ln -s "$t" "$dir/bin/ttb59"
cat > "$dir/bin/claude" <<A
#!$(command -v python3)
import subprocess, time
def say(e, **k):
    import json
    subprocess.run(["$t", "hook", "claude"], input=json.dumps(dict(hook_event_name=e, session_id="s-1", **k)).encode())
say("UserPromptSubmit"); time.sleep(1.5); say("Notification", message="may I"); time.sleep(1.5); say("Stop"); time.sleep(20)
A
chmod +x "$dir/bin/claude"
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
r() { timeout 20 "$t" "$@" 2>&1; }
r new "$dir/home" >/dev/null
p=%$(r pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
r wait $p --until free --timeout 5
check "no agent in a plain shell" "$(r agents --json)" '"agents":[]'
r send $p "$dir/bin/claude" --enter
check "working" "$(r wait $p --until working --timeout 5 --json)" '"status":"working"'
check "processes" "$(r procs $p)" "* "
check "waiting, with its question" "$(r wait $p --until waiting,done --timeout 5 --json)" 'may I'
check "done" "$(r wait $p --until done --timeout 5 --json)" '"session_id":"s-1"'
r send $p --key C-c; r wait $p --until free --timeout 5
check "gone once it exits" "$(r agents --json)" '"agents":[]'
# Stopped in the middle it tells nobody; and one that only clears its line with Escape goes on.
cat > "$dir/bin/stuck" <<A
#!$(command -v python3)
import json, os, subprocess, sys, termios, tty
subprocess.run(["$t", "hook", "claude"], input=json.dumps(dict(hook_event_name="UserPromptSubmit", session_id="s-2")).encode())
old = termios.tcgetattr(0); tty.setraw(0)
print("\r\n* Thinking (esc to interrupt)", end="", flush=True)
while (c := os.read(0, 9)) != b"q":
    if c == b"\x1b" and sys.argv[1] == "stops": print("\r\x1b[KInterrupted\r\n> ", end="", flush=True)
termios.tcsetattr(0, termios.TCSADRAIN, old)
A
chmod +x "$dir/bin/stuck"; for k in stops goes; do
  r send $p "clear; (exec -a claude $(command -v python3) $dir/bin/stuck $k)" --enter; r wait $p --until working --timeout 5 >/dev/null; sleep 0.5; r send $p --key escape; sleep 3
  if [ $k = stops ]; then check "an interrupted turn is over" "$(r agents --json)" '"status":"idle"'; else check "one that goes on isn't" "$(r agents --json)" '"status":"working"'; fi
  r send $p q; r wait $p --until free --timeout 5 >/dev/null
done
mkdir -p "$dir/claude"; echo '{"model":"m"}' > "$dir/claude/settings.json"
r hooks install >/dev/null; check "hooks install keeps settings" "$(tr -d ' \n' < "$dir/claude/settings.json")" '{"model":"m","hooks":{"SessionStart"'
r hooks remove >/dev/null; check "hooks come out again" "$(tr -d ' \n' < "$dir/claude/settings.json")" '{"model":"m"}'
r hooks install >/dev/null; check "hooks ls" "$(r hooks ls --json)" '"agent":"claude","state":"installed"'
sed -i 's/"UserPromptSubmit"/"SomethingOld"/' "$dir/claude/settings.json"; check "hooks of an older version" "$(r hooks ls)" "outdated"; check "and doctor says so" "$(r doctor --json)" '"outdated":["claude"]'
r send $p "$dir/bin/claude" --enter; r wait $p --until working --timeout 5 >/dev/null; check "agents names hooks that are off" "$(r agents --json)" '"diagnostics":[{"agent":"claude","hooks":"outdated"}]'; r send $p --key C-c; r wait $p --until free --timeout 5
check "hooks install answers in JSON" "$(r hooks install claude --json)" '{"installed":["claude"]}'; check "and brings them up to date" "$(r hooks ls)" $'claude\tinstalled'; r hooks remove >/dev/null
printf '#!/bin/bash\nprintf "\\033]9;4;3;0\\007busy\\n"; read -r; printf "\\033]9;4;0;0\\007over\\n"; exec -a goose sleep 20\n' > "$dir/bin/goose"; chmod +x "$dir/bin/goose"
r send $p "bash -c 'exec -a goose bash $dir/bin/goose'" --enter; check "a progress bar means work" "$(r wait $p --until working --timeout 5 --json || { r capture $p | tail -6; r procs $p; r pane ls --json; })" '"matched":true'; sleep 0.6; r send $p --enter; check "and its end that it is done" "$(r wait $p --until done --timeout 6 --json)" '"matched":true'; r send $p --key C-c; r wait $p --until free --timeout 5
mkdir -p "$dir/h1" "$dir/h2/.codex" "$dir/h2/.gemini" "$dir/h2/.copilot" "$dir/h2/.kimi-code"; echo "model = 1" > "$dir/h2/.kimi-code/config.toml"; hooks() { env -u CLAUDE_CONFIG_DIR -u CODEX_HOME HOME="$1" "$t" hooks install all 2>&1; echo "code $?"; }
check "hooks for all says when there are no agents" "$(hooks "$dir/h1")" "found none"
check "and works when there are" "$(hooks "$dir/h2"; ls "$dir/h2/.codex" "$dir/h2/.gemini")" "code 0"
check "for each of them" "$(cat "$dir/h2/.codex/hooks.json" "$dir/h2/.gemini/settings.json")" BeforeAgent
python3 -I - "$dir/h2" > "$dir/parsed" 2>&1 <<'P'
import json, sys, tomllib
d = sys.argv[1]
t = tomllib.load(open(d + "/.kimi-code/config.toml", "rb")); c = json.load(open(d + "/.copilot/hooks/ttb59.json"))
print(t["model"], len(t["hooks"]), t["hooks"][0]["command"], c["version"], c["hooks"]["Stop"][0]["bash"])
P
check "and what copilot and kimi read is valid" "$(cat "$dir/parsed")" "1 9 ttb59 hook kimi 1 ttb59 hook copilot"
exit $bad
