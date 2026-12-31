#!/usr/bin/env bash
# Ports that belong to a saved machine: they open with every connection to it, both ways, say why when they can't, and
# come back with it. This needs a real ssh and an sshd, which runs as this user on a port of its own.
# Usage: scripts/ports.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); sshd=$(PATH=$PATH:/usr/sbin command -v sshd) && command -v ssh >/dev/null && { command -v ss || command -v lsof; } >/dev/null || { echo "skip: there is no sshd, so nothing was checked"; exit 0; }
# The usual folder of a Mac has a name too long for sockets.
dir=$(mktemp -d /tmp/ports.XXXXXX); chmod 700 "$dir"; mkdir -m 700 "$dir/far" "$dir/near" "$dir/bin" "$dir/there"; mkdir "$dir/conf"
near() { SHELL=/bin/sh TTB_SOCKET="$dir/near/s.sock" timeout 20 "$t" "$@" 2>&1; }
far() { SHELL=/bin/sh TTB_CONFIG_DIR="$dir/there" TTB_SOCKET="$dir/far/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'near server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; for s in "$dir"/near/by-* "$dir"/near/ssh-*; do ssh -S "$s" -O exit x 2>/dev/null; done; kill $(cat "$dir/sshd.pid") $web $blocker 2>/dev/null; sleep 0.3; rm -rf "$dir"' EXIT
bad=0 web= blocker=
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
see() { for _ in $(seq 100); do out=$(near capture $p); [[ "$out" == *"$2"* ]] && break; sleep 0.1; done; check "$1" "$out" "$2"; }
gone() { for _ in $(seq 100); do out=$(near capture $p); [[ "$out" != *"$2"* ]] && { echo "ok   $1"; return; }; sleep 0.1; done; echo "FAIL $1: '$2' is still in:"; echo "$out"; bad=1; }
key() { near send $p "$@"; sleep 0.4; }
screen() { near capture $p; }
pre() { near send $p --key C-b; key "$1"; }
# Whether something listens on a port, waiting for it to be so.
if command -v ss >/dev/null; then listens() { ss -Hltn "sport = :$1" | grep -q .; }; else listens() { lsof -nP -iTCP:"$1" -sTCP:LISTEN 2>/dev/null | grep -q .; }; fi
opens() { for _ in $(seq ${3:-80}); do listens $2 && { echo "ok   $1"; return; }; sleep 0.1; done; echo "FAIL $1: nothing listens on $2"; near capture $p; bad=1; }
closes() { for _ in $(seq 80); do listens $2 || { echo "ok   $1"; return; }; sleep 0.1; done; echo "FAIL $1: something still listens on $2"; near capture $p; bad=1; }
base=$((20000 + RANDOM % 20000)); port=$base there=$((base + 1)) here=$((base + 2)) mine=$((base + 3)) all=$((base + 4))
ssh-keygen -q -t ed25519 -N '' -f "$dir/host"; ssh-keygen -q -t ed25519 -N '' -f "$dir/key"; cp "$dir/key.pub" "$dir/allowed"
printf '#!/bin/sh\nexec "%s" "$@"\n' "$t" > "$dir/there/ttb"; chmod +x "$dir/there/ttb"
cat > "$dir/sshd.conf" <<S
Port $port
ListenAddress 127.0.0.1
HostKey $dir/host
PidFile $dir/sshd.pid
AuthorizedKeysFile $dir/allowed
StrictModes no
UsePAM no
SetEnv TTB_SOCKET=$dir/far/s.sock TTB_CONFIG_DIR=$dir/there PATH=$dir/there:/usr/bin:/bin
S
serve() { "$sshd" -f "$dir/sshd.conf" -E "$dir/log"; }
serve || { echo "skip: sshd doesn't start here, so nothing was checked"; exit 0; }
printf 'Host box two\n HostName 127.0.0.1\n Port %s\n IdentityFile %s\n IdentitiesOnly yes\n StrictHostKeyChecking no\n UserKnownHostsFile %s\n LogLevel ERROR\n' $port "$dir/key" "$dir/known" > "$dir/ssh.conf"
printf '#!/bin/sh\nexec %s -F "%s" "$@"\n' "$(command -v ssh)" "$dir/ssh.conf" > "$dir/bin/ssh"; chmod +x "$dir/bin/ssh"
# ttb as typed in a pane. The login shells of a Mac put the system's folders first again, and with them its own ssh.
printf '#!/bin/sh\nunset TTB_PANE TTB_WS\nPATH="%s:$PATH" exec "%s" "$@"\n' "$dir/bin" "$t" > "$dir/bin/go"; chmod +x "$dir/bin/go"
export HOME="$dir" TTB_CONFIG_DIR="$dir/conf" PATH="$dir/bin:$PATH"; unset TTB_PANE TTB_WS SSH_AUTH_SOCK
# One program of this computer that the other machine reaches.
echo mine > "$dir/mine.txt"; python3 -m http.server --bind 127.0.0.1 --directory "$dir" $mine >/dev/null 2>&1 & web=$!
far new "$dir" --name there >/dev/null
near new "$dir" --name here >/dev/null; p=%$(near pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
size() {
python3 -I - "$dir/near/s.sock" "$1" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":40,"cols":150}}\n' % sys.argv[2].encode())
s.settimeout(5); s.recv(4096)
P
}
size "${p#%}"
# As ttb kept them before they had a place of their own.
near machine add box box -- -R $there:localhost:$mine -L $here:localhost:$port >/dev/null
near ws new shown "$dir" >/dev/null; near send $p "clear; $dir/bin/go -m box attach there" --enter
opens "a port of this computer is there with the workspace" $there
check "and leads here" "$(curl -s -m 3 http://127.0.0.1:$there/mine.txt)" mine
opens "one of the machine is here" $here 30
cli() { near machine ports "$@"; }
for _ in $(seq 50); do out=$(cli box | grep ":$there"); [[ "$out" == *open* ]] && break; sleep 0.1; done; check "the command line knows that it is open" "$out" open

# What changes holds at once, on the connection that is there.
cli box add R $all:$mine --note Pages >/dev/null; opens "a port added on the command line opens at once" $all
cli box off $all >/dev/null; closes "switched off it closes" $all; cli box on $all >/dev/null; opens "and opens again" $all
cli box rm $all >/dev/null; closes "removed it closes" $all; check "and isn't kept" "$(grep -c Pages "$TTB_CONFIG_DIR/servers.json")" 0
cli --every add R $all:$mine >/dev/null; opens "one of every machine opens too" $all; check "and says whose it is" "$(cli box | grep ":$all")" "every machine"
cli box off $all >/dev/null; closes "this machine can have it off" $all; check "without taking it from the others" "$(cli --every | grep ":$all")" on; cli --every rm R $all:$mine >/dev/null

# The panel: what goes there and what comes from there.
pre i; see "the panel lists what goes there" "$mine → box:$there"; see "and what comes from there" "$port → localhost:$here"; check "as saved" "$(screen | grep "box:$there")" saved
hit() { local l; l=$(screen | grep -n -m1 "$2"); local b=${l#*:}; b=${b%%"$2"*}; key $'\e[<'"$1;$((${#b} + 2));${l%%:*}M"$'\e[<'"$1;$((${#b} + 2));${l%%:*}m"; }
hit 2 "$mine → box:$there"; see "a right click has a menu" "Stop Saving"; check "with the way to the settings" "$(screen)" "Show in Settings"; key 'stop' --enter; sleep 0.6
check "which stops keeping it" "$(grep -c "\"$there\"" "$TTB_CONFIG_DIR/servers.json")" 0; check "and leaves it open" "$(listens $there && echo open)" open
hit 2 "$mine → box:$there"; key 'save to' --enter; sleep 0.6; check "and saves it to the machine" "$(tr -d ' ' < "$TTB_CONFIG_DIR/servers.json")" "\"way\":\"there\",\"here\":\"localhost:$mine\",\"there\":\"$there\""

# A number that is taken stays what it is, and is tried again.
python3 -I -m http.server $all --bind 127.0.0.1 --directory "$dir" >/dev/null 2>&1 & taken=$!; sleep 0.4
cli box add $all:$port >/dev/null; see "a taken port says so" "port $all is taken on this computer"
kill $taken; wait $taken 2>/dev/null; opens "and opens once it is free" $all 80; gone "which takes the reason away" "is taken on"

# A second window has a connection of its own, and leaves them to the first until that ends.
near new "$dir" --name second >/dev/null; q=%$(near pane ls second --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
size "${q#%}"
near send $q "clear; $dir/bin/go -m box attach there" --enter; sleep 3
near send $q --key C-b; near send $q i; sleep 1.5; check "a second window says who has it" "$(near capture $q)" "open elsewhere"; check "and it is no fault" "$(near capture $q | grep -c 'taken')" 0
near send $p --key C-b; near send $p d; sleep 1; opens "it takes over when the first one leaves" $there 60; opens "in both directions" $here 60

# A connection that was lost comes back with them.
for c in $(pgrep -P "$(cat "$dir/sshd.pid")"); do kill $c 2>/dev/null; done; sleep 1
opens "a port is there again after the connection was lost" $there 100; check "and leads here" "$(curl -s -m 3 http://127.0.0.1:$there/mine.txt)" mine; opens "the other way too" $here 60
near send $q --key C-b; near send $q d; closes "they end with the connection" $there 40; closes "in both directions" $here 40

# A tab with ssh has them as well.
near send $p "clear; $dir/bin/go attach second" --enter; sleep 1.5; pre ' '; key 'connect'; sleep 0.3; key --key escape; pre ' '; key 'ssh machines' --enter; key 'box' --enter; key 'connect' --enter
opens "an ssh tab opens them" $there 80; opens "and the other way" $here 60

# A machine that isn't saved: a port of it can be, together with the machine.
cli box rm $all:$port >/dev/null; pre ' '; key "$(id -un)@two" --enter; sleep 2.5; pre i; key + ; see "a port for a machine that isn't saved" "New Port for two"; check "can't be kept yet" "$(screen | grep -c 'Save to the Machine')" 0
key "$all"; key --key tab; key "$mine" --enter; opens "it opens" $all
hit 2 "localhost:$all"; key 'save machine' --enter; see "saving it asks for the machine first" "Add a Machine"; key --key C-u; key 'second' --enter; sleep 1
check "both are kept" "$(tr -d ' \n' < "$TTB_CONFIG_DIR/servers.json")" "\"here\":\"$all\""; check "under its name" "$(cli second)" "$mine → localhost:$all"
exit $bad
