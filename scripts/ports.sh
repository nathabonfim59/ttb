#!/usr/bin/env bash
# Ports that belong to a saved machine: they open with every connection to it, both ways, say why when they can't, and
# come back with it. This needs a real ssh and an sshd, which runs as this user on a port of its own.
# Usage: scripts/ports.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); sshd=$(PATH=$PATH:/usr/sbin command -v sshd) && command -v ssh >/dev/null && command -v ss >/dev/null || { echo "skip: there is no sshd, so nothing was checked"; exit 0; }
dir=$(mktemp -d); chmod 700 "$dir"; mkdir -m 700 "$dir/far" "$dir/near" "$dir/bin" "$dir/there"; mkdir "$dir/conf"
near() { SHELL=/bin/sh TTB_SOCKET="$dir/near/s.sock" timeout 20 "$t" "$@" 2>&1; }
far() { SHELL=/bin/sh TTB_CONFIG_DIR="$dir/there" TTB_SOCKET="$dir/far/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'near server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; for s in "$dir"/near/by-* "$dir"/near/ssh-*; do ssh -S "$s" -O exit x 2>/dev/null; done; kill $(cat "$dir/sshd.pid") $web $blocker 2>/dev/null; sleep 0.3; rm -rf "$dir"' EXIT
bad=0 web= blocker=
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
see() { for _ in $(seq 100); do out=$(near capture $p); [[ "$out" == *"$2"* ]] && break; sleep 0.1; done; check "$1" "$out" "$2"; }
gone() { for _ in $(seq 100); do out=$(near capture $p); [[ "$out" != *"$2"* ]] && { echo "ok   $1"; return; }; sleep 0.1; done; echo "FAIL $1: '$2' is still in:"; echo "$out"; bad=1; }
key() { near send $p "$@"; sleep 0.4; }
pre() { near send $p --key C-b; key "$1"; }
# Whether something listens on a port, waiting for it to be so.
listens() { ss -Hltn "sport = :$1" | grep -q .; }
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
export HOME="$dir" TTB_CONFIG_DIR="$dir/conf" PATH="$dir/bin:$PATH"; unset TTB_PANE TTB_WS SSH_AUTH_SOCK
# One program of this computer that the other machine reaches.
echo mine > "$dir/mine.txt"; python3 -m http.server --bind 127.0.0.1 --directory "$dir" $mine >/dev/null 2>&1 & web=$!
far new "$dir" --name there >/dev/null
near new "$dir" --name here >/dev/null; p=%$(near pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
python3 -I - "$dir/near/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":40,"cols":150}}\n' % sys.argv[2].encode())
s.settimeout(5); s.recv(4096)
P
# As ttb kept them before they had a place of their own.
near machine add box box -- -R $there:localhost:$mine -L $here:localhost:$port >/dev/null
near ws new shown "$dir" >/dev/null; near send $p "clear; env -u TTB_PANE -u TTB_WS $t -m box attach there" --enter
opens "a port of this computer is there with the workspace" $there
check "and leads here" "$(curl -s -m 3 http://127.0.0.1:$there/mine.txt)" mine
opens "one of the machine is here" $here 30
exit $bad
