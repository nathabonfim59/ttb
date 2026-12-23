#!/usr/bin/env bash
# Past sessions of each agent, from files as they keep them, in the search and resumed from there.
# Usage: scripts/sessions.sh bin/ttb59
set -uo pipefail
here=$(realpath "$(dirname "$0")"); real=$(realpath "$1"); fake=$(mktemp -d); mkdir "$fake/bin"
for a in claude codex qwen qodercli codebuddy droid pi omp copilot gemini cursor-agent kimi; do printf '#!/bin/sh\necho "[%s $*]"; exec sleep 30\n' $a > "$fake/bin/$a"; done
printf '#!/bin/sh\n[ "$1 $2" = "session list" ] && { sleep 1; cat "$HOME/opencode.json"; exit; }\necho "[opencode $*]"; exec sleep 30\n' > "$fake/bin/opencode"; chmod +x "$fake/bin/"*; ln -s "$real" "$fake/bin/ttb59"; export PATH="$fake/bin:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
unset CLAUDE_CONFIG_DIR CODEX_HOME QODER_CONFIG_DIR PI_CODING_AGENT_DIR KIMI_CODE_HOME COPILOT_HOME
h=$HOME; r=$dir/repo; put() { mkdir -p "$(dirname "$h/$1")"; cat > "$h/$1"; }
echo '{"type":"user","cwd":"'$r'","gitBranch":"dev","message":{"content":"sheds by claude"}}' | put .claude/projects/x/c-1.jsonl
printf '%s\n' '{"type":"session_meta","payload":{"id":"x-1","cwd":"'$r'"}}' '{"type":"event_msg","payload":{"type":"user_message","message":"sheds by codex"}}' | put .codex/sessions/2026/12/23/r.jsonl
echo '{"sessionId":"w-1","type":"user","cwd":"'$r'","message":{"role":"user","parts":[{"text":"sheds by qwen"}]}}' | put .qwen/projects/x/chats/w-1.jsonl
echo '{"type":"user","sessionId":"q-1","cwd":"'$r'","message":{"role":"user","content":[{"type":"text","text":"sheds by qoder"}]}}' | put .qoder/projects/x/q-1.jsonl
echo '{"id":"m","type":"message","role":"user","sessionId":"b-1","cwd":"'$r'","content":[{"type":"input_text","text":"sheds by buddy"}]}' | put .codebuddy/projects/x/b-1.jsonl
printf '%s\n' '{"type":"session_start","id":"d-1","title":"sheds by droid","cwd":"'$r'"}' | put .factory/sessions/x/d-1.jsonl
printf '%s\n' '{"type":"session","version":3,"id":"p-1","cwd":"'$r'"}' '{"type":"message","message":{"role":"user","content":"sheds by pi"}}' | tee >(sed 's/p-1/o-1/; s/by pi/by omp/' | put .omp/agent/sessions/x/o.jsonl) | put .pi/agent/sessions/x/p.jsonl
printf 'cwd: %s\nbranch: main\nname: sheds by copilot\n' "$r" | put .copilot/session-state/l-1/workspace.yaml
echo "$r" | put .gemini/tmp/repo/.project_root; echo '{"sessionId":"g-1","messages":[{"type":"user","content":[{"text":"sheds by gemini"}]}]}' | put .gemini/tmp/repo/chats/session-1.json
echo '{"sessionId":"k-1","sessionDir":"'$h'/.kimi-code/sessions/w/k-1","workDir":"'$r'"}' | put .kimi-code/session_index.jsonl; echo '{"title":"sheds by kimi"}' | put .kimi-code/sessions/w/k-1/state.json
python3 -I - "$h/.cursor/chats" "$r" <<'P'
import hashlib, json, os, sqlite3, sys
d = os.path.join(sys.argv[1], hashlib.md5(sys.argv[2].encode()).hexdigest(), "u-1"); os.makedirs(d)
c = sqlite3.connect(os.path.join(d, "store.db")); c.execute("create table meta (key text primary key, value text)")
c.execute("insert into meta values ('0', ?)", (json.dumps({"agentId": "u-1", "name": "sheds by cursor"}, separators=(",", ":")).encode().hex(),)); c.commit()
P
echo '[{"id":"ses_1","title":"sheds by opencode","updated":1700000000000,"directory":"'$r'"}]' | put opencode.json
all=$(inner past "$r"); for a in claude codex qwen qoder buddy droid pi omp copilot gemini kimi cursor opencode; do check "a session of $a" "$all" "\"label\":\"sheds by $a\""; done
go() { pre ' '; sleep 0.6; key "$1"; sleep "${3:-0.3}"; key --key enter; sleep 1; s=$(inner capture %$(inner pane ls --all --json | grep -o '"pane":[0-9]*' | cut -d: -f2 | sort -n | tail -1)); check "$1 goes on" "$s" "$2"; }
go "sheds by pi" "[pi --session p-1]"; go "sheds by gemini" "[gemini --resume g-1]"; go "sheds by cursor" "[cursor-agent --resume u-1]"; go "sheds by opencode" "[opencode --session ses_1]" 1.6
echo '{"agent_launch":{"droid":"droid --fast"}}' > "$dir/conf/config.json"; sleep 2; go "sheds by droid" "[droid --fast --resume d-1]"
exit $bad
