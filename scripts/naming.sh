#!/usr/bin/env bash
# The name that programs are told when they ask the terminal for it, by which some decide whether to show pictures:
# here, behind an ssh, and in a workspace of another machine. The other machine is a stand-in ssh.
# Usage: scripts/naming.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir -m 700 "$dir/far" "$dir/near" "$dir/bin" "$dir/run" "$dir/conf" "$dir/there"
unset TTB_PANE TTB_WS; export SHELL=/bin/sh HOME="$dir" XDG_RUNTIME_DIR="$dir/run" TTB_CONFIG_DIR="$dir/conf" PATH="$dir/bin:$PATH"
near() { TTB_SOCKET="$dir/near/s.sock" timeout 20 "$t" "$@" 2>&1; }
far() { HOME="$dir/far" TTB_CONFIG_DIR="$dir/there" TTB_SOCKET="$dir/far/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'near server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; sleep 0.3; rm -rf "$dir"' EXIT
bad=0; mkdir "$dir/far/bin"; ln -s "$t" "$dir/bin/ttb"; echo '{}' > "$dir/conf/config.json"; echo '{}' > "$dir/there/config.json"
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
# What ssh does with its last word, over there.
cat > "$dir/bin/ssh" <<Q
#!/bin/sh
for x; do last=\$x; done
case "\$*" in *"-O "*|*"-G "*|*-V*) exit 1;; esac
export HOME="$dir/far" TTB_CONFIG_DIR="$dir/there" TTB_SOCKET="$dir/far/s.sock"
unset TTB_MACHINE TTB_PANE TTB_WS TTB59_PANE TTB59_WS TTB59_SOCKET
exec sh -c "\$last"
Q
chmod +x "$dir/bin/ssh"
# Asks for the name in one write, with a question after it whose answer has to stay as it is.
cat > "$dir/ask.py" <<'P'
import os, select, sys, termios, tty
old = termios.tcgetattr(0); tty.setraw(0); os.write(1, b"\033[>0q\033[5n"); got = b""
while select.select([0], [], [], 2)[0] and not got.endswith(b"\033[0n"): got += os.read(0, 200)
termios.tcsetattr(0, termios.TCSANOW, old)
print("\r\n%s hears %r" % (sys.argv[1], got.decode()))
P
heard() { for _ in $(seq 60); do out=$("$1" capture $3 | tr -d '\n'); [[ "$out" == *"$2 hears"*"0n'"* ]] && break; sleep 0.1; done; echo "$out" | grep -o "$2 hears.*" | tail -1; }
v=$("$t" version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
known="P>|ghostty (ttb $v)\\x1b\\\\\\x1b[0n"; plain="P>|ttb $v\\x1b\\\\\\x1b[0n"
near new --name here >/dev/null; p=%$(near pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
near send $p "python3 $dir/ask.py one" --enter; check "a program here hears a name that others know" "$(heard near one $p)" "$known"
near send $p "bash -c 'exec -a ssh python3 $dir/ask.py two'" --enter; check "one behind an ssh doesn't" "$(heard near two $p)" "$plain"
echo '{"remote_images": true}' > "$dir/conf/config.json"
near send $p "bash -c 'exec -a ssh python3 $dir/ask.py three'" --enter; check "unless the setting says so" "$(heard near three $p)" "$known"
echo '{}' > "$dir/conf/config.json"
# A workspace over there, shown in a pane here.
far new --name there >/dev/null; q=%$(far pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
far send $q "python3 $dir/ask.py four" --enter; check "over there it is the same while nobody looks from here" "$(heard far four $q)" "$known"
near send $p "clear; $t -m box attach there" --enter
for _ in $(seq 80); do [[ "$(far ws ls --json)" == *" on "* ]] && break; sleep 0.1; done; check "it shows here" "$(far ws ls --json)" " on "
sleep 0.5; far send $q "clear; python3 $dir/ask.py five" --enter; check "then programs there hear only ours" "$(heard far five $q)" "$plain"
# The client reads its settings every two seconds.
echo '{"remote_images": true}' > "$dir/conf/config.json"; sleep 3
far send $q "clear; python3 $dir/ask.py six" --enter; check "turning the setting on here counts at once" "$(heard far six $q)" "$known"
echo '{}' > "$dir/conf/config.json"; sleep 3
far send $q "clear; python3 $dir/ask.py seven" --enter; check "and off" "$(heard far seven $q)" "$plain"
# Agents go on by themselves after a restart, before anybody looks.
near server stop >/dev/null; sleep 6; far server stop >/dev/null; sleep 0.5; far ls >/dev/null; far server start >/dev/null; sleep 1
q=%$(far pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
far send $q "clear; python3 $dir/ask.py eight" --enter; check "it is remembered over a restart" "$(heard far eight $q)" "$plain"
exit $bad
