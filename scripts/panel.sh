#!/usr/bin/env bash
# The side panel, git, the editor and history search, through the terminal client in a scratch
# repository. Usage: scripts/panel.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/home" "$dir/repo" "$dir/conf"
export HOME="$dir/home" TTB_CONFIG_DIR="$dir/conf" GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@localhost GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@localhost
outer() { SHELL=/bin/sh TTB_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
printf 'PS1="> "\n' > "$dir/home/.bashrc"; printf 'echo old-one\necho needle-two\n' > "$dir/home/.bash_history"
mkdir "$dir/bin"; export PATH="$dir/bin:$PATH"
cd "$dir/repo"; git init -q -b main .; printf 'one\ntwo\n' > a.txt; mkdir sub; echo deep-word > sub/b.txt; git add -A; git commit -qm first
echo three >> a.txt; echo new > c.txt
SHELL=/bin/bash inner new "$dir/repo" --name w >/dev/null
outer new "$dir/repo" >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
outer pane state $p >/dev/null
python3 - "$dir/out/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":30,"cols":130}}\n' % sys.argv[2].encode())
s.settimeout(5); s.recv(4096)
P
outer send $p "env -u TTB_PANE -u TTB_WS SHELL=/bin/bash TTB_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1.5
key() { outer send $p "$@"; sleep 0.45; }
pre() { outer send $p --key C-b; key "$1"; }
screen() { outer capture $p; }
pre g; check "changes are listed" "$(screen)" "? c.txt"
check "with their groups" "$(screen)" "New Files"
key --key down --key down --key down; key --key enter; check "a change opens as a diff" "$(screen)" "+ three"
key --key escape; pre g; key a; check "a stages everything" "$(git status --porcelain)" "A  c.txt"
key c; key 'second'; key --key C-s; sleep 0.4; check "c commits" "$(git log --format=%s | head -1)" second
pre e; pre e; pre e; key --key down --key enter; check "a file opens" "$(screen)" "1   one"
key 'zero'; key --key C-s; check "the editor saves" "$(head -1 a.txt)" zeroone
key --key C-z; check "ctrl-z takes it back" "$(screen)" "1   one"; key --key C-y
key --key escape; printf '# Head\n\n- item\n' > r.md; pre e; key r; key --key down --key down --key down --key enter; key --key C-o; check "markdown has a rendered view" "$(screen)" "• item"
key --key escape; printf 'a\000bc' > a.bin; pre e; key r; key --key up --key up --key up --key up --key up; key --key down; key --key enter; check "bytes are shown" "$(screen)" "61 00 62 63"
key --key right --key right; key 'ff'; key --key C-s; check "and changed in place" "$(od -An -tx1 a.bin)" "61 ff 62 63"
key --key escape; rm a.bin; pre f; key 'deep' --enter; check "finds in files" "$(screen)" "sub/b.txt"
key --key escape; key --key C-r; check "ctrl-r shows the history" "$(screen)" "needle-two"; key 'needle'; key --key enter; check "enter takes a command" "$(screen | grep -c '> echo needle-two')" 1; key --key C-c; key --key C-r
key 'ndl'; key $'\e\r'; check "and runs a command from it" "$(inner capture %$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2))" "needle-two"
key 'echo old'; check "the history finishes the line" "$(screen)" "echo old-one"
key --key right; key --enter; check "and right takes it" "$(screen)" "old-one"
key 'git sta'; key --key tab; check "tab offers what git knows" "$(screen)" "put changes aside"
key 'tus'; key --key enter; key --enter; check "and puts it in" "$(screen)" "On branch main"
key 'cat su'; key --key tab; key 'b'; key --key tab; check "one match goes in by itself" "$(screen)" "cat sub/b.txt"; key --key C-u
git branch topic-x; key 'git switch to'; key --key tab; check "a branch goes in by itself" "$(screen)" "git switch topic-x"; key --key C-u; git branch -qD topic-x
printf 'all: x\nx:\n\ttrue\nV := 1\n' > Makefile; key 'make '; key --key tab; check "targets of a makefile" "$(screen)" "target"; key --key escape; key --key C-u; rm Makefile
key 'git log --pretty='; key --key tab; key 'full'; check "values of a flag" "$(screen)" "fuller"; key --key down; key --key down; key --key enter; check "and one goes in" "$(screen)" "--pretty=fuller"; key --key C-u
pre s; key 'copy on'; key --key enter; check "a setting is a switch" "$(cat "$dir/conf/config.json")" '"copy_on_select": true'
check "and shows as on" "$(screen)" "on"
key --key escape; pre c; key 'cd sub' --enter; key 'sleep 30' --enter; pre x; check "closing asks when something runs" "$(screen)" "still running"
key --key down; key --key enter; sleep 0.3; check "and closes when told" "$(inner pane ls --json | grep -o '"pane":' | grep -c .)" 1
pre T; check "a closed tab comes back in its folder" "$(inner pane ls --json)" "$dir/repo/sub"
key --key escape; mkdir -p "$dir/home/.codex/sessions/2026/12/23"; printf '%s\n' '{"type":"session_meta","payload":{"id":"0199-abc","cwd":"'$dir'/repo"}}' '{"type":"event_msg","payload":{"type":"user_message","message":"mend the fence"}}' > "$dir/home/.codex/sessions/2026/12/23/rollout-1.jsonl"
printf '#!/bin/sh\necho "codex got: $*"; read -r _\n' > "$dir/bin/codex"; chmod +x "$dir/bin/codex"
outer send $p --key C-b; key ' '; key 'mend the'; key --key enter; sleep 0.6; check "a past codex session is resumed" "$(screen)" "codex got: resume 0199-abc"; key --enter; key 'exit' --enter
# How much of the machine the programs take; and what is found by a name in another language.
key --key escape; key --key escape; q=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); for _ in $(seq 20); do inner capture "$q" | grep -q "[$#>] *$" && break; sleep 0.2; done; sleep 0.3; inner send "$q" "clear; python3 -c 'import time; b = bytearray(60 << 20); time.sleep(30)'" --enter; sleep 0.8
pre i; for _ in $(seq 60); do s=$(screen); grep -q 'python3 \*.*[67][0-9.]* M' <<<"$s" && break; sleep 0.3; done; check "a process says how much memory it has" "$(grep -q 'python3 \*.*[67][0-9.]* M' <<<"$s" && echo yes || echo "$s")" yes; check "and all of them together" "$s" "Together"
key --key escape; key --key C-b; key ' '; key 'splitright'; check "an action is found by its id" "$(screen)" "Split Right"; key --key C-u; key '向右拆分'; s=$(screen); check "and by its name in another language" "$s" "Split Right"; key --key escape
exit $bad
