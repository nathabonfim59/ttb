#!/usr/bin/env bash
# One workspace shown by two clients of different sizes: one of them has it, and only taking it over
# changes that. Usage: scripts/takeover.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
sized() { python3 -I - "$dir/out/s.sock" "${1#%}" "$2" "$3" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); s.settimeout(5)
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":%s,"cols":%s}}\n' % tuple(x.encode() for x in sys.argv[2:])); s.recv(4096)
P
}
size() { inner pane ls --json | grep -o '"rows":[0-9]*,"cols":[0-9]*' | head -1 | tr -dc '0-9,'; }
soon() { for _ in $(seq 30); do s=$(eval "$2"); [[ "$s" == *"$3"* ]] && break; sleep 0.2; done; check "$1" "$s" "$3"; }
other() { outer capture $q; }
wide=$(size); check "the first one has its size" "$(screen | grep -c 'Take Back')" 0
outer new "$dir/repo" --name second >/dev/null; q=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | cut -d: -f2 | sort -n | tail -1); sized $q 20 70
outer send $q "env -u TTB_PANE -u TTB_WS SHELL=/bin/bash TTB_SOCKET=$dir/in/s.sock $t attach w" --enter
soon "the first one lets go" screen "In use in another terminal"; check "and offers to take it back" "$(screen)" "Take Back"
small=$(size); check "the terminals have the size of the second" "$([ "$small" != "$wide" ] && echo other)" other
key 'echo lost''keys'; check "what is typed at the first goes nowhere" "$(shell | grep -c lostkeys)" 0; check "and it says so" "$(screen)" "Enter takes them back"
sized $p 34 130; sleep 0.6; sized $p 36 140; sleep 0.6; check "another size there changes nothing" "$(size)" "$small"
inner tab new --ws w --cwd "$dir" >/dev/null; sleep 0.8; inner tab close "$(inner tab ls --json | grep -o '"id":[0-9]*,' | tr -dc '0-9\n' | sort -n | tail -1)" >/dev/null; sleep 0.8
check "nor does a tab that comes and goes" "$(size)" "$small"; check "the first one still waits" "$(screen)" "Take Back"
key --key C-b; key c; sleep 0.5; check "it opens no tab" "$(inner tab ls --json | grep -o '"panes":' | wc -l)" 1
key --key enter; soon "enter takes it back" size "$wide"; soon "the second lets go" other "Take Back"
check "and nothing has to be pulled for that" "$(screen | grep -c 'Take Back')" 0
key 'clear; stty size' --enter; sleep 0.5; check "programs know the size" "$(shell)" "${wide/,/ }"
r=$(other | grep -n -m1 'Take Back' | cut -d: -f1); c=$(other | grep -m1 'Take Back' | sed 's/Take Back.*//' | wc -m)
outer send $q "$(printf '\e[<0;%d;%dM\e[<0;%d;%dm' "$c" "$r" "$c" "$r")"; soon "a click takes it too" size "$small"; soon "from the first" screen "Take Back"
outer send $q --key C-b; outer send $q d; soon "when the second is closed the first has it again" size "$wide"; check "without being asked" "$(screen | grep -c 'Take Back')" 0
# A client far away that lost its connection doesn't take it from whoever has it now.
mkdir "$dir/bin"; printf '#!/bin/bash\n[ -e "%s/down" ] && exit 255\necho $$ > "%s/ssh.pid"; TTB_SOCKET="%s/in/s.sock" exec "%s" server bridge\n' "$dir" "$dir" "$dir" "$t" > "$dir/bin/ssh"; chmod +x "$dir/bin/ssh"
outer send $q "clear; env -u TTB_PANE -u TTB_WS PATH=$dir/bin:\$PATH $t -m box attach w" --enter; soon "one from far away takes it" size "$small"; check "the first says where it is" "$(screen)" "In use on"
touch "$dir/down"; kill "$(cat "$dir/ssh.pid")"; soon "its connection ends" other "Lost the connection"; soon "nobody has it then" screen "Nobody has this workspace"; key --key enter; soon "the first takes it" size "$wide"
rm "$dir/down"; soon "the far one is there again" other "Take Back"; sleep 1; check "and takes nothing" "$(size)" "$wide"; check "the first one keeps it" "$(screen | grep -c 'Take Back')" 0
touch "$dir/down"; outer send $q --key enter; soon "it can take it" size "$small"; kill "$(cat "$dir/ssh.pid")"; sleep 0.5; rm "$dir/down"
for _ in $(seq 40); do other | grep -q 'Connected again' && break; sleep 0.2; done; check "the one that had it has it again" "$(other | grep -c 'Take Back')" 0; check "with its size" "$(size)" "$small"
exit $bad
