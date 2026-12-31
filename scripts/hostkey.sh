#!/usr/bin/env bash
# A machine that shows another key after its server was restarted: the box that says so, and replacing the known key.
# This needs a real ssh and an sshd, which runs as this user on a port of its own. Usage: scripts/hostkey.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); sshd=$(PATH=$PATH:/usr/sbin command -v sshd) && command -v ssh >/dev/null || { echo "skip: there is no sshd, so nothing was checked"; exit 0; }
dir=$(mktemp -d); chmod 700 "$dir"; mkdir -m 700 "$dir/far" "$dir/near" "$dir/there"
near() { SHELL=/bin/sh TTB_SOCKET="$dir/near/s.sock" timeout 20 "$t" "$@" 2>&1; }
far() { SHELL=/bin/sh TTB_CONFIG_DIR="$dir/there" TTB_SOCKET="$dir/far/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'near server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; for s in "$dir"/near/by-*; do ssh -S "$s" -O exit x 2>/dev/null; done; kill $(cat "$dir/sshd.pid") 2>/dev/null; sleep 0.3; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
lacks() { if [[ "$2" != *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: '$3' is in:"; echo "$2"; bad=1; fi; }
see() { for _ in $(seq 200); do out=$(near capture $p); [[ "$out" == *"$2"* ]] && break; sleep 0.1; done; check "$1" "$out" "$2"; }
keys() { local k; for k in "$@"; do near send $p --key "$k"; sleep 0.2; done; }
port=$((20000 + RANDOM % 20000)); for k in one two three key; do ssh-keygen -q -t ed25519 -N '' -f "$dir/$k"; done; cp "$dir/key.pub" "$dir/allowed"
# The key itself, and the beginning of its fingerprint.
key() { cut -d' ' -f2 "$dir/$1.pub"; }
print() { ssh-keygen -lf "$dir/$1.pub" | cut -d' ' -f2 | cut -c1-30; }
printf '#!/bin/sh\nexec "%s" "$@"\n' "$t" > "$dir/there/ttb"; chmod +x "$dir/there/ttb"
# Starts the sshd anew, with this key.
serve() {
  if [ -s "$dir/sshd.pid" ]; then kill "$(cat "$dir/sshd.pid")"; for _ in $(seq 50); do [ -e "$dir/sshd.pid" ] || break; sleep 0.1; done; fi
  cat > "$dir/sshd.conf" <<S
Port $port
ListenAddress 127.0.0.1
HostKey $dir/$1
PidFile $dir/sshd.pid
AuthorizedKeysFile $dir/allowed
StrictModes no
UsePAM no
SetEnv TTB_SOCKET=$dir/far/s.sock TTB_CONFIG_DIR=$dir/there PATH=$dir/there:/usr/bin:/bin
S
  "$sshd" -f "$dir/sshd.conf" -E "$dir/log"
}
# Restarting the server there is what ends the connection.
cut_off() { far server restart >/dev/null; }
serve one || { echo "skip: sshd doesn't start here, so nothing was checked"; exit 0; }
export HOME="$dir" TTB_CONFIG_DIR="$dir/conf"; unset TTB_PANE TTB_WS SSH_AUTH_SOCK
# A folder with a space, as people have them on Windows.
mkdir "$dir/my keys"; known="$dir/my keys/known"; at="[127.0.0.1]:$port"
echo "$at ssh-ed25519 $(key one)" > "$known"; echo "other ssh-ed25519 $(key key)" >> "$known"
near machine add box "$(id -un)@127.0.0.1:$port" -- -o IdentityFile="$dir/key" -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=\"$known\"" > /dev/null
far new "$dir" --name there >/dev/null; q=%$(far pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
near new "$dir" --name here >/dev/null; p=%$(near pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
far send $q 'echo far''away' --enter
near send $p "clear; env -u TTB_PANE -u TTB_WS $t -m box attach there" --enter; see "it goes there" faraway

cut_off; see "a restart of the server there mends itself" "Connected again"
serve two; cut_off; see "another key is the reason that is said" "has changed"
check "and what can be done" "$out" "Try Now"; check "with what was there still in sight" "$out" faraway
keys enter; see "both keys are shown" "New: ED25519"
check "the known one" "$out" "$(print one)"; check "and the new one" "$out" "$(print two)"
keys enter; see "Enter alone goes back" "Replace Key…"; check "and leaves the known one" "$(cat "$known")" "$(key one)"
keys enter; see "it asks again" "New: ED25519"
# In between comes yet another key, which nobody has seen.
serve three; keys right enter; sleep 4
lacks "a key that wasn't shown isn't taken" "$(cat "$known")" "$(key three)"
echo "$at ssh-ed25519 $(key one)" >> "$known"; serve two
see "the offer comes back" "Replace Key…"
keys enter; see "with the key it has now" "$(print two)"
keys right enter; for _ in $(seq 80); do out=$(near capture $p); [[ "$out" != *"Lost the connection"* && "$out" != *"Connecting to"* ]] && break; sleep 0.1; done
far send $q 'echo and''on' --enter; see "with the new key it goes on" andon
check "that is known now" "$(cat "$known")" "$(key two)"; lacks "in place of the old one" "$(cat "$known")" "$(key one)"
check "keys of others stay" "$(cat "$known")" "other "

kill "$(cat "$dir/sshd.pid")"; cut_off; see "a machine that is gone has the box too" "Back to This Computer"; lacks "without a word about keys" "$out" "Replace Key"
keys left enter; for _ in $(seq 50); do out=$(near capture $p); [[ "$out" != *"Lost the connection"* ]] && break; sleep 0.1; done
lacks "going back to this computer leaves it" "$out" "Lost the connection"; lacks "and what was there" "$out" andon

# The same on the way to a machine, before anything of it is shown.
# From a pane that isn't in the workspace it shows.
near new "$dir" --name home >/dev/null; near new "$dir" --name outer >/dev/null; p=%$(near pane ls --all --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
near send $p "env -u TTB_PANE -u TTB_WS $t attach home" --enter; see "a client here" " home "
serve three; near send $p --key C-b; near send $p ' '; sleep 0.4; near send $p 'New Workspace on box'; sleep 0.4; keys enter; see "a workspace there" "Name of the new workspace"
near send $p fresh --enter; see "the key is asked about on the way there" "$(print three)"
keys right enter; see "and then it goes on to it" "fresh · box"; check "with that key" "$(cat "$known")" "$(key three)"; lacks "alone" "$(cat "$known")" "$(key two)"
exit $bad
