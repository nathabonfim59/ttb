#!/usr/bin/env bash
# Losing another machine and finding it again, through a stand-in ssh that can be switched off.
# Usage: scripts/reconnect.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir -m 700 "$dir/far" "$dir/near" "$dir/bin"
near() { SHELL=/bin/sh TTB59_SOCKET="$dir/near/s.sock" timeout 20 "$t" "$@" 2>&1; }
far() { SHELL=/bin/sh TTB59_SOCKET="$dir/far/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'near server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; sleep 0.3; far server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
export HOME="$dir" TTB59_CONFIG_DIR="$dir/conf" PATH="$dir/bin:$PATH"
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
cat > "$dir/bin/ssh" <<S
#!/bin/bash
[ -e "$dir/down" ] && { echo "ssh: no route to box" >&2; exit 255; }
echo \$\$ > "$dir/ssh.pid"; TTB59_SOCKET="$dir/far/s.sock" exec "$t" server bridge
S
chmod +x "$dir/bin/ssh"
far new "$dir" --name there >/dev/null; q=%$(far pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
near new "$dir" >/dev/null; p=%$(near pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
near send $p "env -u TTB59_PANE -u TTB59_WS $t -m box attach there" --enter; sleep 1
near send $p 'echo be''fore' --enter; sleep 0.5; check "keys reach the far shell" "$(far capture $q)" before
touch "$dir/down"; kill "$(cat "$dir/ssh.pid")"; sleep 1
check "a lost connection says so" "$(near capture $p)" "Lost the connection"
check "and the screen stays" "$(near capture $p)" before
far send $q 'echo mean''while' --enter; rm "$dir/down"
for _ in $(seq 40); do sleep 0.2; near capture $p | grep -q 'Connected again' && break; done
check "it connects by itself" "$(near capture $p)" "Connected again"
check "and shows what happened meanwhile" "$(near capture $p)" meanwhile
near send $p 'echo after''wards' --enter; sleep 0.5; check "keys reach it again" "$(far capture $q)" afterwards
touch "$dir/down"; kill "$(cat "$dir/ssh.pid")"; sleep 1; near send $p --key C-c; sleep 0.5; near send $p 'echo ba''ck' --enter; sleep 0.4
check "ctrl-c leaves" "$(near capture $p)" back
exit $bad
