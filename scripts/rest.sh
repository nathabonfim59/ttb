#!/usr/bin/env bash
# Commands recalled by their beginning, closed tabs, tabs in their groups, and what an agent with hooks
# shows on its screen. Usage: scripts/rest.sh bin/ttb59
set -uo pipefail
mkdir -p "${TMPDIR:-/tmp}"
. "$(dirname "$(realpath "$0")")/inside.sh"
soon() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
line() { screen | cut -c26- | grep '> ' | tail -1; }
printf 'echo alpha-one\n#1700000000\necho beta\necho alpha-two\nls\n' > "$HOME/.bash_history"
pre c; sleep 1; key "echo alpha"; sleep 0.8; key $'\e[A'; soon "up takes the last one that begins like this" "> echo alpha-two"
key $'\e[A'; soon "up again goes further back" "> echo alpha-one"
key $'\e[B'; sleep 0.4; check "down comes back" "$(line)" "alpha-two"; key $'\e[B'; sleep 0.4; check "to what was typed" "$(line)" "echo alpha"; key $'\x10'; sleep 0.4; check "ctrl-p does the same" "$(line)" "alpha-two"
key --enter; sleep 0.8; check "and it runs" "$(screen | grep -c '│alpha-two')" 1; key $'\e[A'; sleep 0.4; check "with nothing typed the shell goes back" "$(line)" "> echo alpha-two"; key $'\e[A'; sleep 0.4; check "and further" "$(line)" "> ls"; key $'\x15'
key $'\x12'; soon "ages come from the shell's file" "echo beta"; check "with how long ago" "$(screen | grep 'echo beta')" " mo"; key $'\e'; sleep 0.5
inner tab new w --cwd /usr >/dev/null; inner tab new w --cwd /var >/dev/null; sleep 0.8; ids=($(inner tab ls w --json | grep -o '"id":[0-9]*,"name"' | grep -o '[0-9]*'))
inner tab rename "@${ids[-1]}" shut-me >/dev/null; inner tab close "@${ids[-1]}" >/dev/null; inner tab close "@${ids[-2]}" >/dev/null; sleep 0.8
pre ' '; key "recently closed"; key --enter; soon "closed tabs are listed" "shut-me"; key "shut"; key --enter; soon "and one comes back, not only the newest" "shut-me"
check "without the other" "$(inner tab ls w --json | grep -c '"label":"usr"')" 0
pre " "; key "new workspace"; key --enter; sleep 0.4; key --enter; sleep 1; check "a workspace gets a name" "$(inner ls)" "-"
check "scope" "$(inner scope "%$(inner pane ls w --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)")" "w @"
# Open files come back with their tab.
cd "$dir/repo"; seq 200 | sed 's/^/one /' > one.txt; printf 'two\n\tin\r\n' > two.txt; git init -q .; inner new "$dir/repo" --name files >/dev/null; sleep 0.5; pre w; key files; key --enter; sleep 1
act() { pre ' '; key "$1"; sleep 0.3; key --enter; sleep 0.5; }
act 'go to file'; key 'two.txt'; sleep 0.4; key --enter; soon "a file" "Tabs  utf-8"; act 'go to file'; key 'one.txt:120'; sleep 0.4; key --enter; soon "a file and its line" "one 120"; check "its place" "$(screen)" "120:1"; check "how it is written" "$(screen)" "Spaces: 4  utf-8  LF"
sleep 1.6; pre d; sleep 0.6; inner server stop >/dev/null; sleep 0.8; inner ls >/dev/null; outer send $p "env -u TTB59_PANE -u TTB59_WS SHELL=/bin/bash TTB59_SOCKET=$dir/in/s.sock $t attach files" --enter; sleep 2.5
soon "after a restart the file is open again" "one 120"; check "and the other one beside it" "$(screen)" "two.txt"; key 'echo still-the-shell'; key --enter; soon "the keys are the shell's" "still-the-shell"
# An agent that reports by itself, and whose screen knows more.
mkdir "$dir/bin"; cat > "$dir/bin/claude" <<PY
#!/usr/bin/env python3
import subprocess, json, time, sys
def hook(e, **k): subprocess.run(["$t", "hook", "claude"], input=json.dumps(dict(hook_event_name=e, session_id="s-1", **k)).encode())
hook("UserPromptSubmit"); print("thinking", flush=True); input()
print("\033[2J\033[HDo you want to proceed?\n❯ 1. Yes\n  2. No", flush=True); input()
print("\033[2J\033[H", end="", flush=True); time.sleep(0.2); print("gone", flush=True); input()
PY
chmod +x "$dir/bin/claude"; a=$(inner new "$dir" --name agent --json | grep -o '"pane":[0-9]*' | cut -d: -f2); sleep 1; inner send "%$a" "$dir/bin/claude" --enter; inner wait "%$a" --until working --timeout 6 >/dev/null
state() { inner agents --json | tr '{' '\n' | grep "\"pane\":$a," | grep -o '"status":"[a-z]*"'; }
until_state() { for _ in $(seq 40); do [[ $(state) == *$2* ]] && break; sleep 0.2; done; check "$1" "$(state)" "$2"; }
until_state "it works" working; inner send "%$a" --enter; until_state "a question on screen counts though no hook told" waiting; inner send "%$a" --enter; until_state "one that is gone doesn't" idle
exit $bad
