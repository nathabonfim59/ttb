# For the checks of the terminal client: one ttb inside another, in $dir/repo. `key` types into the
# inner one and `screen` is what it shows. Sourced with the program as the first argument.
t=$(realpath "$1"); dir=$(cd "$(mktemp -d)" && pwd -P); chmod 700 "$dir"; mkdir "$dir/home" "$dir/repo" "$dir/conf"
export HOME="$dir/home" TTB_CONFIG_DIR="$dir/conf" GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@localhost GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@localhost
outer() { SHELL=/bin/sh TTB_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
printf 'PS1="> "\n' > "$dir/home/.bashrc"; cd "$dir/repo"
SHELL=/bin/bash inner new "$dir/repo" --name w >/dev/null; outer new "$dir/repo" >/dev/null
# A pane doesn't pass on where updates come from, and no check may ask GitHub.
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
python3 -I - "$dir/out/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":36,"cols":140}}\n' % sys.argv[2].encode())
s.settimeout(5); s.recv(4096)
P
outer send $p "env -u TTB_PANE -u TTB_WS SHELL=/bin/bash TTB_UPDATE_URL=${TTB_UPDATE_URL:-file:///nowhere} TTB_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1.5
key() { outer send $p "$@"; sleep 0.4; }
pre() { outer send $p --key C-b; key "$1"; }
screen() { outer capture $p; }
# What the shell of the inner one shows.
shell() { inner capture %$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); }
