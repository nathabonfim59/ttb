#!/usr/bin/env bash
# Starting agents, forking them beside a pane, ssh connected again, other shells and other settings.
# Stand-ins take the place of agents and ssh.
# Usage: scripts/launch.sh bin/ttb59
set -uo pipefail
here=$(realpath "$(dirname "$0")"); real=$(realpath "$1"); fake=$(mktemp -d); mkdir "$fake/bin"
printf '#!/bin/bash\necho "agent $*"; exec -a claude sleep 40\n' > "$fake/bin/claude"
# The first connection fails; the next is a shell.
printf '#!/bin/bash\n[ -t 0 ] || exit 1\nif [ -e "%s/up" ]; then echo connected; exec -a ssh sleep 40; fi\ntouch "%s/up"; echo no route; exit 255\n' "$fake" "$fake" > "$fake/bin/ssh"
chmod +x "$fake/bin/"*; ln -s "$real" "$fake/bin/ttb59"; export PATH="$fake/bin:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
act() { pre ' '; key "$1"; key --key enter; }
panes() { inner pane ls --json; }
sleep 0.6
# Agents.
key x; key --key C-u
act 'new agent tab'; sleep 0.6; check "the last agent starts" "$(screen)" "agent"
a=$(panes | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); echo '{"hook_event_name":"UserPromptSubmit","session_id":"abc-9"}' | TTB59_SOCKET="$dir/in/s.sock" TTB59_PANE=$a "$t" hook claude; sleep 0.8
echo '{"hook_event_name":"BeforeAgent","session_id":"gem-1","prompt":"paint it blue"}' | TTB59_SOCKET="$dir/in/s.sock" TTB59_PANE=$(panes | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2) "$t" hook gemini; pre ' '; key 'paint it'; check "a session of any agent with hooks is found" "$(screen)" "gemini"; key --key escape
act 'fork agent session to the left'; sleep 0.8; check "a fork beside it" "$(screen)" "--resume abc-9 --fork-session"; check "is a pane of the same tab" "$(inner tab ls w | tail -1 | grep -o '%' | wc -l)" 2
pre c; key "bash -c 'exec -a claude bash -c \"sleep 40; :\" --model opus --resume old'" --enter; sleep 0.4; act 'launch args'; check "the flags of a running agent are kept" "$(tr -d ' \n' < "$dir/conf/config.json")" '"agent_launch":{"claude":"claude--modelopus"}'
# ssh.
pre ' '; key 'me@far.example' --enter; sleep 0.8; check "a connection that failed says so" "$(screen)" "Enter connects again"; key --key enter; sleep 0.8; check "and is made again" "$(screen)" "connected"
was=$(pgrep -f "^ssh 40" | head -1); act 'connect this ssh'; sleep 0.8; now=$(pgrep -f "^ssh 40" | head -1); check "also while it is there" "$([ -n "$now" ] && [ "$was" != "$now" ] && echo anew)" anew
# What is used comes first.
pre ' '; check "often used actions come first" "$(screen)" "Connect This SSH"; key --key escape
echo '{"custom_shells": [{"name": "Echo", "command": "/bin/bash -c '"'echo custom-\$((6*7)); sleep 9'"'"}]}' > "$dir/conf/config.json"; sleep 2.2; act 'shell: echo'; sleep 0.5; check "a shell of the settings" "$(screen)" "custom-42"
# Repositories.
key --key C-c; git init -q -b main "$dir/repo"; mkdir "$dir/other"; git init -q -b main "$dir/other"; echo x > "$dir/other/elsewhere.txt"; pre g; check "one repository needs no switch" "$(screen | grep -c 'Switch Repository')" 0
key --key escape; inner tab new w --cwd "$dir/other" >/dev/null; sleep 0.4; pre g; sleep 0.3; check "the panes are in two" "$(screen)" "Switch Repository"; key --enter; key '/repo' --enter; sleep 0.4; check "the page goes to the other" "$(screen | grep -c elsewhere.txt)" 0
key --key up --key up --key up; key --enter; key '/other' --enter; sleep 0.4; check "and back" "$(screen)" "elsewhere.txt"; key --key escape; pre x
mkdir "$dir/conf2"; echo '{"restore_session": false}' > "$dir/conf2/config.json"; inner server stop >/dev/null; sleep 0.4
check "settings in another folder, and no old tabs" "$(inner --config-dir "$dir/conf2" ls --json)" '"workspaces":[]'
echo '{"theme_preset": "x"' > "$dir/conf/config.json"; outer send $p --key C-c; outer send $p "clear; env -u TTB59_PANE -u TTB59_WS SHELL=/bin/bash TTB59_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.5
check "settings that can't be read are kept" "$(cat "$dir/conf/config.json.corrupt" 2>&1)" theme_preset; check "and it starts without them" "$(screen)" "Terminal  Agents"
check "and says so" "$(screen)" "isn't valid JSON"; echo '{"theme_preset": "light"}' > "$dir/conf/config.json"; sleep 2.2; check "until the file is in order" "$(screen | grep -c "valid JSON")" 0
echo '{"theme_preset": ' > "$dir/conf/config.json"; sleep 2.2; check "a mistake made later is told too" "$(screen)" "isn't valid JSON"
exit $bad
