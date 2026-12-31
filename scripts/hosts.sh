#!/usr/bin/env bash
# SSH machines in the window: adding, editing, defaults, port forwards, importing and saving the one
# a tab is on. A stand-in shows what ssh would be given. Usage: scripts/hosts.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); real=$(realpath "$1"); fake=$(mktemp -d); mkdir "$fake/bin"; own=$(command -v ssh)
printf '#!/bin/bash\nfor a; do [ "$a" = -G ] && exec %s "$@"; done\ncase "$*" in *"echo ttb-signed-in") case "$*" in *"@10.0.0.5 "*) sleep 0.3; echo ttb-signed-in;; *) echo "me@x: Permission denied (publickey,password)." >&2; exit 255;; esac; exit;; esac\n[ -t 0 ] || exit 1\nfor a; do case "$a" in -oControl*|"exec sh -c"*|-t) ;; *) echo "[$a]";; esac; done | tr "\\n" " " | fold -w 100; exec -a "ssh ${*: -1}" sleep 30\n' "$own" > "$fake/bin/ssh"
chmod +x "$fake/bin/ssh"; ln -s "$real" "$fake/bin/ttb"; export PATH="$fake/bin:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
act() { pre ' '; key "$1"; key --key enter; }
file() { tr -d ' \n' < "$dir/conf/servers.json"; }
tabs() { for _ in $(seq "$1"); do outer send $p --key tab; done; sleep 0.2; }
mkdir "$HOME/.ssh"; printf 'Host box\n  HostName 10.0.0.9\n  User me\n  Port 2200\n  LocalForward 3000 localhost:80\nHost *\n  Compression yes\n' > "$HOME/.ssh/config"
act 'ssh machines'; check "the page" "$(screen)" "Defaults for Every Machine"; key 'add a' --enter; check "a form" "$(screen)" "Jump Host"
key 'dev'; tabs 1; key '10.0.0.5'; tabs 1; key 'me'; tabs 1; key '22x' --enter; check "a wrong port is refused" "$(screen)" "22x is not a port"; check "and what was typed stays" "$(screen)" "10.0.0.5"
tabs 3; key --key backspace; key --key C-t; sleep 0.8; check "a machine can be tried" "$(screen | grep -c 'signed in, [3-9][0-9][0-9] ms')" 1
key '1'; check "a change takes the answer away" "$(screen | grep -c 'signed in')" 0; tabs 18; key 9; key --key C-t; sleep 0.6; check "or why it can't be used" "$(screen)" "It wants a password"; check "nothing is saved by that" "[$(cat "$dir/conf/servers.json" 2>&1 | grep -c 10.0.0)]" "[0]"; key --key escape
act 'ssh machines'; key 'add a' --enter; key 'dev'; tabs 1; key '10.0.0.5'; tabs 1; key 'me'; tabs 1; key '2222'; tabs 4; key 'jump' --enter; check "a machine is saved" "$(file)" '"host":"me@10.0.0.5:2222","options":["-o","ProxyJump=jump"]'
act 'ssh machines'; key 'add a' --enter; key 'kept'; s=$(screen); check "choices stand beside each other" "$s" "Default  yes  no"; check "with none left to go through" "$(grep -c '‹' <<< "$s")" 0
tabs 8; key ' '; check "those without room are in a list" "$(screen)" "keyboard-interactive"; key --key escape; check "escape goes back to the form" "$(screen)" "kept"; key ' '; key 'gssapi' --enter; s=$(screen); check "and so does picking one" "$s" "kept"; check "which is taken" "$s" "gssapi-with-mic"
on() { local l; l=$(screen | grep -n -m1 "$1"); local b=${l#*:}; b=${b%%"$1"*}; key $'\e[<0;'"$((${#b} + 2));${l%%:*}M"$'\e[<0;'"$((${#b} + 2));${l%%:*}m"; }
on 'More…'; check "a click on more opens the list" "$(screen)" "keyboard-interactive"; key 'password' --enter; on 'Anything'; key ' '; check "and one on a choice takes it" "$(screen | grep 'in use')" "Anything"; key --key escape; key --key escape
act 'ssh machines'; key 'defaults' --enter; tabs 7; key '30' --enter; check "defaults" "$(file)" '"defaults":["-o","ServerAliveInterval=30"]'; key --key escape
act 'ssh machines'; key 'dev' --enter; check "a machine has a menu" "$(screen)" "Ports…"; key 'port' --enter; key 'bring' --enter; key '3000'; tabs 1; key '80'; check "the form says what a port will do" "$(screen)" "localhost:3000 reaches localhost:80 on dev"; key --key enter; s=$(screen); check "a port" "$s" "80 → localhost:3000"; check "is on" "$(grep "80 → localhost:3000" <<< "$s")" "on"
key 'take' --enter; key '11434' --enter; check "one of this computer" "$(screen)" "11434 → dev:11434"; key 'take' --enter; key '11434' --enter; check "is there once" "$(screen)" "this port is there already"; key --key escape; check "escape goes back to the ports" "$(screen)" "Take a Port There"; key --key escape
act 'ssh machines'; key 'dev' --enter; key 'connect' --enter; sleep 0.8; s=$(screen); check "ssh gets all of it" "$s" "[ProxyJump=jump]"; check "with the defaults after" "$s" "ServerAliveInterval=30"; check "and the address" "$s" "[2222] [me@10.0.0."
act 'ssh machines'; key 'import' --enter; check "what ssh knows" "$(screen)" "All of them (1)"; key 'box' --enter; sleep 0.4; f=$(file); check "is brought in" "$f" '"host":"me@10.0.0.9:2200"'; check "with its options" "$f" 'Compression=yes'; check "and ports" "$f" '"ports":[{"way":"here","here":"3000","there":"localhost:80"}'
echo '{"verify_host_keys": false}' > "$dir/conf/config.json"; sleep 1.2; pre ' '; key 'you@other.example:2022' --enter; sleep 0.8; s=$(screen); check "an address as typed" "$s" "[2022] [you@other.example]"; check "without a look at the key" "$s" "StrictHostKeyChecking=no"
act 'ssh machines'; key 'dev' --enter; key 'delete' --enter; key --key down; key --key enter; sleep 0.4; check "deleting" "$(file | grep -c '"dev"')" 0; check "leaves the rest" "$(file)" '"box"'
exit $bad
