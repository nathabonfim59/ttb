#!/usr/bin/env bash
# The Files page of a pane that is in ssh, against the real sftp server.
# Usage: scripts/files.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/home" "$dir/repo" "$dir/conf"
export HOME="$dir/home" TTB_CONFIG_DIR="$dir/conf" GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@localhost GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@localhost
outer() { SHELL=/bin/sh TTB_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
printf 'PS1="> "\n' > "$dir/home/.bashrc"; printf 'echo old-one\necho needle-two\n' > "$dir/home/.bash_history"
mkdir "$dir/bin"; export PATH="$dir/bin:$PATH"
cd "$dir/repo"; git init -q -b main .; printf 'one\ntwo\n' > a.txt; mkdir sub; echo deep-word > sub/b.txt; git add -A; git commit -qm first
echo three >> a.txt; echo new > c.txt
SHELL=/bin/bash inner new "$dir/repo" --name w >/dev/null
outer new "$dir/repo" >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
outer pane state $p >/dev/null
python3 - "$dir/out/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":30,"cols":130}}\n' % sys.argv[2].encode())
s.settimeout(5); s.recv(4096)
P
outer send $p "env -u TTB_PANE -u TTB_WS SHELL=/bin/bash TTB_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1.5
key() { outer send $p "$@"; sleep 0.45; }
pre() { outer send $p --key C-b; key "$1"; }
screen() { outer capture $p; }
# Another machine: this one, through an ssh that starts the real sftp server or just waits.
cat > "$dir/bin/ssh" <<'S'
#!/bin/bash
case "$*" in *" sftp") cd "$HOME" && exec /usr/lib/openssh/sftp-server ;; esac
[ -f "$HOME/says" ] && cat "$HOME/says"
exec -a ssh python3 -c 'import time; time.sleep(60)' "${@: -1}"
S
chmod +x "$dir/bin/ssh"; far="$dir/home"; mkdir "$far/a dir"; echo far-text > "$far/notes.txt"; chmod 640 "$far/notes.txt"; echo up > "$dir/up.txt"
key 'ssh me@box.test' --enter; sleep 0.3; pre e
check "the files tab shows the far machine" "$(screen)" "me@box.test:$dir"; check "with sizes and permissions" "$(screen)" "640"
key --key down --key down --key down; key --key enter; check "a far file opens" "$(screen)" "far-text"
key 'new-'; key --key C-s; check "and saves back" "$(cat "$far/notes.txt") $(stat -c %a "$far/notes.txt")" "new-far-text 640"
key --key escape; pre e; key N; key 'made here' --enter; check "makes a folder" "$(ls "$far")" "made here"
key u; key "$dir/up.txt" --enter; sleep 0.6; check "uploads" "$(cat "$far/up.txt")" up; for _ in $(seq 15); do screen | grep -q "was uploaded" && break; sleep 0.2; done; check "and says when it is done" "$(screen)" "up.txt was uploaded"
key r; key --key down --key down --key down --key down; key d; sleep 0.6; check "downloads" "$(cat "$far/Downloads/notes.txt")" new-far-text
key t; sleep 1.4; check "transfers are listed" "$(screen)" "↑ up.txt"; check "with how they ended" "$(screen | grep notes.txt)" "done"; key --key escape;
key ,; check "a row has a menu" "$(screen)" "Copy as host:path"; key --key escape; rm -rf "$far/Downloads"; key r; key --key up --key up --key up --key up --key up; key --key down --key down --key down; key x; key --key right; key --key enter; check "deletes when told" "$(ls "$far" | grep -c 'made here')" 0
mkdir -p "$far/zz old/deep/er"; echo keep > "$dir/keep.txt"; ln -s "$dir" "$far/zz old/deep/out"; echo 1 > "$far/zz old/deep/er/a [1] file"; echo 2 > "$far/zz old/.hidden"
key --key escape; pre e; key r; for _ in $(seq 12); do screen | grep -q '▸ zz old' && break; sleep 0.2; done
n=$(screen | grep '▸ ' | grep -n 'zz old' | cut -d: -f1); key --key up --key up --key up --key up --key up --key up --key up --key up; for _ in $(seq "$n"); do key --key down; done; key x; check "asks before a folder goes" "$(screen)" "everything in it"
key --key right; key --key enter; sleep 0.6; check "deletes it with what is in it, and not where its links lead" "$(ls "$far"; cat "$dir/keep.txt")" keep; check "all of it" "$(ls -d "$far/zz old" 2>&1)" "No such file"
# Paths that a program there prints.
key --key escape; key --key C-c; sleep 0.4; mkdir -p "$far/proj/src"; seq 1 90 | sed 's/^/line-/' > "$far/proj/src/far one.txt";
printf '\033[2J\033[H  File "proj/src/far one.txt", line 47, in x\nnothing/like-it.txt\nin proj/src now\n' > "$far/says"
# Clicks the middle of a text with a button: 16 is the left one with Ctrl, 2 the right one.
hit() { local at; at=$(screen | grep -n -- "$2" | grep -v 'ssh me' | head -1); local text=${at#*:}; local before=${text%%"$2"*}; outer send $p "$(printf '\e[<%d;%d;%dM\e[<%d;%d;%dm' "$1" $((${#before} + 4)) "${at%%:*}" "$1" $((${#before} + 4)) "${at%%:*}")"; sleep 1.2; }
key 'ssh me@box.test' --enter; sleep 0.8; hit 16 "far one.txt"; check "a path printed there opens from there, at its line" "$(screen)" "line-47"; check "as a file of that machine" "$(screen)" "me@box.test:"; key --key escape
hit 16 "nothing/like"; check "or it says that there is none" "$(screen)" "can't find nothing/like-it.txt on me@box.test"
hit 2 "far one.txt"; s=$(screen); check "a right click on it offers it" "$s" "Copy Path"; check "though not to this machine's file manager" "$(grep -c 'File Manager' <<<"$s")" 0; key --key escape
hit 16 "proj/src "; check "a folder is shown in the files" "$(screen)" "▸ .."; check "with what is in it" "$(screen)" "far one.txt"
# From the Files page to the terminal beside it; the row is the last place that has the name.
at=$(screen | grep -n 'far one.txt' | tail -1); y=${at%%:*}; before=${at#*:}; before=${before%"far one.txt"*}; x=$((${#before} + 4))
for e in "0;$x;${y}M" "32;$((x - 9));${y}M" "32;45;20M"; do outer send $p $'\e[<'"$e"; sleep 0.2; done; outer send $p $'\e[<0;45;20m'; sleep 1
check "a file dragged to the terminal is typed as its path there" "$(screen | tr -d '\n')" "$far/proj/src/far one.txt'"
exit $bad
