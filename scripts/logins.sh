#!/usr/bin/env bash
# One login to another machine is enough to look at what is there and to go there a moment later. This needs a real
# ssh and an sshd, which runs as this user on a port of its own. Usage: scripts/logins.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); sshd=$(PATH=$PATH:/usr/sbin command -v sshd) && command -v ssh >/dev/null || { echo "skip: there is no sshd, so nothing was checked"; exit 0; }
dir=$(mktemp -d); chmod 700 "$dir"; mkdir -m 700 "$dir/far" "$dir/near" "$dir/bin" "$dir/there"
near() { SHELL=/bin/sh TTB_SOCKET="$dir/near/s.sock" timeout 20 "$t" "$@" 2>&1; }
far() { SHELL=/bin/sh TTB_CONFIG_DIR="$dir/there" TTB_SOCKET="$dir/far/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'near server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; for s in "$dir"/near/by-*; do ssh -S "$s" -O exit x 2>/dev/null; done; kill $(cat "$dir/sshd.pid") 2>/dev/null; sleep 0.3; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
see() { for _ in $(seq 60); do out=$(near capture $p); [[ "$out" == *"$2"* ]] && break; sleep 0.1; done; check "$1" "$out" "$2"; }
logins() { grep -c '^Accepted' "$dir/log"; }
port=$((20000 + RANDOM % 20000)); ssh-keygen -q -t ed25519 -N '' -f "$dir/host"; ssh-keygen -q -t ed25519 -N '' -f "$dir/key"; cp "$dir/key.pub" "$dir/allowed"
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
"$sshd" -f "$dir/sshd.conf" -E "$dir/log" || { echo "skip: sshd doesn't start here, so nothing was checked"; exit 0; }
printf 'Host box\n HostName 127.0.0.1\n Port %s\n IdentityFile %s\n IdentitiesOnly yes\n StrictHostKeyChecking no\n UserKnownHostsFile %s\n LogLevel ERROR\n' $port "$dir/key" "$dir/known" > "$dir/ssh.conf"
# Whoever shares connections already goes on doing it that way.
printf 'Host two\n ControlMaster auto\n ControlPath %s/own\n ControlPersist 5\n HostName 127.0.0.1\n Port %s\n IdentityFile %s\n IdentitiesOnly yes\n StrictHostKeyChecking no\n UserKnownHostsFile %s\n LogLevel ERROR\n' "$dir" $port "$dir/key" "$dir/known" >> "$dir/ssh.conf"
printf '#!/bin/sh\nexec %s -F "%s" "$@"\n' "$(command -v ssh)" "$dir/ssh.conf" > "$dir/bin/ssh"; chmod +x "$dir/bin/ssh"
export HOME="$dir" TTB_CONFIG_DIR="$dir/conf" PATH="$dir/bin:$PATH"; unset TTB_PANE TTB_WS SSH_AUTH_SOCK
far new "$dir" --name there >/dev/null; q=%$(far pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); far send $q 'echo far''away' --enter
near new "$dir" --name here >/dev/null; p=%$(near pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
near machine add box box >/dev/null; near machine add two two >/dev/null
# It is asked what it has once somebody opened a workspace there.
f=$(grep -rl '"box"' "$dir/conf" "$dir"/.[a-z]* 2>/dev/null | grep json | head -1); python3 - "$f" <<'S'
import json, sys
v = json.load(open(sys.argv[1]))
def walk(x):
    if isinstance(x, dict):
        if x.get('name') in ('box', 'two'): x['workspaces'] = True
        for y in x.values(): walk(y)
    if isinstance(x, list): [walk(y) for y in x]
walk(v); json.dump(v, open(sys.argv[1], 'w'))
S
near ws new shown "$dir" >/dev/null; near send $p "clear; env -u TTB_PANE -u TTB_WS $t attach shown" --enter; sleep 1.5
near send $p --key C-b; near send $p ' '
see "the switcher shows what the other machine has" "· box"
see "and one that shares connections in its own way" "· two"
check "that took one login each" "$(logins)" 2
check "one stays for a moment" "$(ls "$dir/near" | grep -c by-)" 1
check "the other where the configuration says" "$(ls "$dir")" own
near send $p 'there box'; sleep 0.5; near send $p --key enter
see "going there shows it" faraway
check "without another login" "$(logins)" 2
check "the way is as private as the rest" "$(stat -c %a "$dir"/near/by-*)" 600
far send $q "python3 -m http.server --bind 127.0.0.1 $((port + 1)) >/dev/null 2>&1 &" --enter
see "a port there comes out here" "is at http://localhost:"
# Only ours: another script beside this one may have ports open too. Each ssh here names a file of this folder.
held() { local n=0 i; for i in $(ss -ltnp 2>/dev/null | grep -oP '"ssh",pid=\K[0-9]+' | sort -u); do tr '\0' ' ' 2>/dev/null < "/proc/$i/cmdline" | grep -qF "$dir/" && n=$((n + 1)); done; echo $n; }
if command -v ss >/dev/null; then
  check "over that login" "$([ "$(held)" -gt 0 ] && echo yes)" yes
  near send $p --key C-b; near send $p d; for _ in $(seq 30); do [ "$(held)" = 0 ] && break; sleep 0.1; done
  check "and is closed with what showed it, though the login stays" "$(held) $(ls "$dir/near")" "0 "
  check "it does stay" "$(ls "$dir/near")" by-
fi
exit $bad
