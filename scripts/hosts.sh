#!/usr/bin/env bash
# SSH machines in the window: adding, editing, defaults, port forwards, importing and saving the one
# a tab is on. A stand-in shows what ssh would be given. Usage: scripts/hosts.sh bin/ttb59
set -uo pipefail
here=$(realpath "$(dirname "$0")"); real=$(realpath "$1"); fake=$(mktemp -d); mkdir "$fake/bin"; own=$(command -v ssh)
printf '#!/bin/bash\nfor a; do [ "$a" = -G ] && exec %s "$@"; done\n[ -t 0 ] || exit 1\nfor a; do case "$a" in -oControl*|"exec sh -c"*|-t) ;; *) echo "[$a]";; esac; done | tr "\\n" " " | fold -w 100; exec -a "ssh ${*: -1}" sleep 30\n' "$own" > "$fake/bin/ssh"
chmod +x "$fake/bin/ssh"; ln -s "$real" "$fake/bin/ttb59"; export PATH="$fake/bin:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
act() { pre ' '; key "$1"; key --key enter; }
file() { tr -d ' \n' < "$dir/conf/servers.json"; }
tabs() { for _ in $(seq "$1"); do outer send $p --key tab; done; sleep 0.2; }
mkdir "$HOME/.ssh"; printf 'Host box\n  HostName 10.0.0.9\n  User me\n  Port 2200\n  LocalForward 3000 localhost:80\nHost *\n  Compression yes\n' > "$HOME/.ssh/config"
act 'ssh machines'; check "the page" "$(screen)" "Defaults for Every Machine"; key 'add a' --enter; check "a form" "$(screen)" "Jump Host"
key 'dev'; tabs 1; key '10.0.0.5'; tabs 1; key 'me'; tabs 1; key '22x' --enter; check "a wrong port is refused" "$(screen)" "22x is not a port"
act 'ssh machines'; key 'add a' --enter; key 'dev'; tabs 1; key '10.0.0.5'; tabs 1; key 'me'; tabs 1; key '2222'; tabs 2; key 'jump' --enter; check "a machine is saved" "$(file)" '"host":"me@10.0.0.5:2222","options":["-o","ProxyJump=jump"]'
act 'ssh machines'; key 'defaults' --enter; tabs 7; key '30' --enter; check "defaults" "$(file)" '"defaults":["-o","ServerAliveInterval=30"]'; key --key escape
act 'ssh machines'; key 'dev' --enter; check "a machine has a menu" "$(screen)" "Port Forwards"; key 'port' --enter; key 'add' --enter; tabs 1; key '3000'; tabs 1; key '80' --enter; check "a forward" "$(screen)" "Port 3000 here reaches localhost:80 there"; key --key escape
act 'ssh machines'; key 'dev' --enter; key 'connect' --enter; sleep 0.8; s=$(screen); check "ssh gets all of it" "$s" "[ProxyJump=jump] [-L] [3000:localhost:80]"; check "with the defaults after" "$s" "ServerAliveInterval=30"; check "and the address" "$s" "[2222] [me@10.0.0."
act 'ssh machines'; key 'import' --enter; check "what ssh knows" "$(screen)" "All of them (1)"; key 'box' --enter; sleep 0.4; f=$(file); check "is brought in" "$f" '"host":"me@10.0.0.9:2200"'; check "with its options" "$f" 'Compression=yes'; check "and forwards" "$f" '"-L","3000:'
echo '{"verify_host_keys": false}' > "$dir/conf/config.json"; sleep 1.2; pre ' '; key 'you@other.example:2022' --enter; sleep 0.8; s=$(screen); check "an address as typed" "$s" "[2022] [you@other.example]"; check "without a look at the key" "$s" "StrictHostKeyChecking=no"
act 'ssh machines'; key 'dev' --enter; key 'delete' --enter; key --key down; key --key enter; sleep 0.4; check "deleting" "$(file | grep -c '"dev"')" 0; check "leaves the rest" "$(file)" '"box"'
exit $bad
