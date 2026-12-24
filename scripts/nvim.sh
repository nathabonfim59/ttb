#!/usr/bin/env bash
# Files edited by a real Neovim, in the terminal client. Usage: scripts/nvim.sh bin/ttb59
# Neovim is the `nvim` of $PATH, or the one $TTB59_TEST_NVIM names.
set -uo pipefail
here=$(realpath "$(dirname "$0")")
for n in "${TTB59_TEST_NVIM:-}" "$(command -v nvim)" "$HOME/nvim/nvim-linux-x86_64/bin/nvim"; do [ -n "$n" ] && [ -x "$n" ] && real=$(realpath "$n") && break; done
[ -n "${real:-}" ] || { echo "skip: Neovim isn't installed, so nothing was checked"; exit 0; }
. "$here/inside.sh"
echo "ok   with $("$real" --version | head -1)"
# What runs for these checks, by the folder of its settings.
ours() { for q in $(pgrep -x nvim); do q=/proc/$q; tr '\0' '\n' 2>/dev/null < "$q/environ" | grep -qx "HOME=$dir/home" && [ "$(readlink "$q/exe" 2>/dev/null)" = "$real" ] && echo "${q#/proc/}"; done; }
count() { ours | wc -l; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; kill $(ours) 2>/dev/null; rm -rf "$dir"' EXIT
soon() { for _ in $(seq 25); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.15; done; check "$1" "$s" "$2"; }
gone() { for _ in $(seq 25); do s=$(screen); [[ "$s" == *"$2"* ]] || break; sleep 0.15; done; if [[ "$s" == *"$2"* ]]; then echo "FAIL $1: still there"; echo "$s"; bad=1; else echo "ok   $1"; fi; }
act() { pre ' '; key "$1"; key --key enter; }
open() { act 'go to file'; key "$1"; sleep 0.4; key --key enter; }
conf() { echo "{\"editor_lsp\":false$1}" > "$dir/conf/config.json"; sleep 1.3; }
top() { screen | head -1; }
mkdir -p "$dir/home/.config/nvim" "$dir/bin"
printf 'vim.o.number = true\nvim.o.swapfile = true\nvim.keymap.set("n", "gz", "<Cmd>call setline(1, \\"mapped by the user\\")<CR>")\n' > "$dir/home/.config/nvim/init.lua"
# The client under test looks for `nvim` in the folders its shell had.
ln -s "$real" "$dir/bin/nvim"
# Another machine: this one, through an ssh that starts the real sftp server or just waits.
cat > "$dir/bin/ssh" <<'S'
#!/bin/bash
case "$*" in *" sftp") cd "$HOME/far" && exec /usr/lib/openssh/sftp-server ;; esac
exec -a ssh python3 -c 'import time; time.sleep(100)' "${@: -1}"
S
chmod +x "$dir/bin/ssh"; mkdir "$dir/home/far"; printf 'far text\nsecond\n' > "$dir/home/far/notes.txt"; chmod 640 "$dir/home/far/notes.txt"
inner server stop >/dev/null; sleep 0.5; SHELL=/bin/bash PATH="$dir/bin:$PATH" inner new "$dir/repo" --name w >/dev/null
git init -q; printf 'first line\nsecond line\nthird 你好 é😀 line\n' > a.txt; printf 'other file\n' > b.txt; printf 'x\n' > "we ird|q%#.txt"
outer send $p --key C-c; key --key C-c; outer send $p "export PATH=$dir/bin:\$PATH; env -u TTB59_PANE -u TTB59_WS SHELL=/bin/bash TTB59_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1
conf ''; open a.txt; soon "without the setting our own editor opens it" "^F find"; check "and no Neovim runs" "$(count)" 0
conf ',"editor_neovim":true'; soon "with it Neovim does" ":q close"; soon "and shows the file" "third 你好 é😀 line"; check "one runs" "$(count)" 1; soon "its own status line is there" "a.txt"
key 'gz'; soon "the user's settings are read" "mapped by the user"; soon "and the change is seen here" "a.txt ●"
key 'jA typed'; soon "it has modes" "INSERT"; soon "what is typed goes in" "second line typed"; key --key escape; gone "escape leaves that mode" "INSERT"; check "and not the file" "$(top)" "a.txt"
key ':w' --enter; soon "a colon and w save" "written"; check "in the file" "$(cat a.txt)" "second line typed"; gone "the dot goes" "●"
key 'dd0x'; soon "it is there again after a change" "●"; key --key C-s; soon "ctrl-s saves too" "saved"; check "what is there" "$(head -c 40 a.txt | tr '\n' '/')" 'mapped by the user/hird '
# Closing.
key 'x'; soon "a change again" "●"; key ':q' --enter; soon "colon q keeps unsaved text" "E37"; check "the file is still open" "$(top)" "a.txt ●"; key ':q!' --enter; gone "with ! it closes" "a.txt"; check "without a trace in the file" "$(tail -1 a.txt)" 'hird 你好 é😀 line'; check "and nvim is there for the next file" "$(count)" 1
open 'we ird'; soon "a name full of signs opens" "we ird|q%#.txt"; key 'A!'; key --key escape; key ':wq' --enter; gone "wq closes" "we ird"; check "and saves under that name" "$(cat 'we ird|q%#.txt'; ls | wc -l)" "x!
3"
# Several files.
open a.txt; soon "one file" "hird 你好"; key ':e b.txt' --enter; soon "e opens another beside it" "other file"; check "with a name of its own on top" "$(top)" "a.txt │ b.txt"
act 'previous open file'; soon "our names go from one to the other" "hird 你好"; key ':b b.txt' --enter; soon "b does too" "other file"; key 'gg'; key 'cwOTHER'; key --key escape; act 'previous open file'; soon "with unsaved text left there" "b.txt ●"; check "the front one has none" "$(top)" "a.txt │"
key ':qa' --enter; soon "qa says what isn't saved" "E37"; key ':wa' --enter; sleep 0.5; check "wa writes it" "$(cat b.txt)" "OTHER file"; act 'previous open file'; soon "back to the first" "hird 你好"
act 'go to line'; key '2' --enter; key 'x'; key --key C-s; sleep 0.4; check "our own way to a line goes there" "$(sed -n 2p a.txt)" 'ird 你好'
act 'duplicate lines'; soon "what our editor does to a text works" "●"; key 'u'; gone "and u undoes it" "●"
# From outside.
printf 'from outside\nsecond\n' > a.txt; soon "a change by another program shows" "from outside"
key 'x'; printf 'again from outside\n' > a.txt; soon "with changes on both sides Neovim asks" "W12"; key 'l'; soon "and does what is said" "again from outside"
# Paste and mouse.
key 'o'; key $'\e[200~:q!\nzz pasted\e[201~'; soon "what is pasted is text" "zz pasted"; key --key escape
row=$(screen | grep -n 'again from outside' | head -1 | cut -d: -f1); col=$(screen | sed -n "${row}p" | python3 -I -c 'import sys; print(sys.stdin.read().index("outside") + 1)')
key $'\e[<0;'"$col;$row"M$'\e[<0;'"$col;$row"m; key 'iHERE '; key --key escape; soon "a click puts the cursor there" "HERE outside"
key $'\e[<0;'"$col;$row"M$'\e[<32;'"$((col + 3));$row"M$'\e[<0;'"$((col + 3));$row"m; soon "pulling selects" "VISUAL"; key 'd'; soon "and that can be cut" "from  outside"
key ':w' --enter; sleep 0.4
# Another size.
python3 -I - "$dir/out/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":24,"cols":120}}\n' % sys.argv[2].encode())
s.settimeout(5); s.recv(4096)
P
sleep 1; check "it takes another size" "$(screen | sed -n 23p)$(screen | sed -n 22p)" "a.txt"; soon "with the text still there" "zz pasted"
# It ends by itself.
key 'ggOkept text'; sleep 0.3; kill -9 $(ours); soon "when it is killed that is said" "Neovim ended by itself"; soon "what was typed is there" "kept text"; check "in our own editor" "$(top)" "^S save"; key --key C-s; sleep 0.5; check "which saves it" "$(head -1 a.txt)" "kept text"
act 'start neovim again'; soon "it can be started again" ":q close"; check "one runs" "$(count)" 1
key 'x'; soon "unsaved text" "●"; pre x; soon "closing the tab asks first" "unsaved changes"; key --key escape; key 'u'
# What stays ours.
printf 'a\0b\1\2\377' > raw.bin; open raw.bin; soon "bytes are shown by us" "00000000"; key --key escape; key ':qa!' --enter; gone "qa! closes them all" "a.txt │"
# A file of another machine, that needs no Neovim there.
key 'ssh me@box.test' --enter; sleep 0.4; pre e; soon "the far folder" "notes.txt"; far="$dir/home/far/notes.txt"
key --key down --key down; key --key enter; soon "a far file opens in it" "far text"; key 'Aer'; key --key escape; soon "unsaved" "[+]"; key ':w' --enter; gone "saved" "[+]"; check "it is written there, as it was" "$(cat "$far") $(stat -c %a "$far")" "far texter
second 640"
key 'x'; key ':q' --enter; soon "q keeps unsaved text here too" "E37"; key ':e!' --enter; gone "e! reads it again" "[+]"; soon "the text of there" "far texter"; key ':wq' --enter; gone "wq closes it" "notes.txt │"
key --key escape; key --key C-c; sleep 0.3
# Nothing stays.
outer send $p --key C-b; key d; sleep 1; check "none stays when the client is left" "$(count)" 0
start() { outer send $p "env -u TTB59_PANE -u TTB59_WS SHELL=/bin/bash TTB59_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1.5; }
start; open b.txt; soon "again" "OTHER file"; check "there is one" "$(count)" 1; key 'ccfound again'; key --key escape; key 'ggzz'; sleep 4.5; kill -9 $(pgrep -f "^$t attach w"); sleep 1; check "nor when the client is killed" "$(count)" 0; outer send $p $'stty sane\n'; outer send $p reset --enter; sleep 1.5
start; open b.txt; soon "text that wasn't saved then is found" "Unsaved text of b.txt"; key 'r'; for _ in 1 2 3 4; do key --key enter; done; soon "and brought back" "found again"; soon "still not saved" "b.txt ●"; key ':w' --enter; sleep 0.4; check "until it is" "$(cat b.txt)" "found again"
# One that is too old, and one that doesn't start.
leave() { outer send $p --key C-b; key d; sleep 0.8; }
leave; rm "$dir/bin/nvim"; printf '#!/usr/bin/env python3\nimport os, time\nd = os.read(0, 4096)\nos.write(1, bytes([0x94, 1, d[2], 0xc0, 0x92, 1, 0x81, 0xa7]) + b"version" + bytes([0x83, 0xa5]) + b"major" + bytes([0, 0xa5]) + b"minor" + bytes([9, 0xa5]) + b"patch" + bytes([5]))\nos.read(0, 4096)\n' > "$dir/bin/nvim"; chmod +x "$dir/bin/nvim"
start; soon "one that is too old is named" "Neovim 0.9.5 is too old"; open a.txt; check "and our own editor opens it" "$(top)" "^F find"
leave; printf '#!/bin/sh\necho "no such library" >&2; exit 3\n' > "$dir/bin/nvim"
start; soon "one that doesn't start says why" "no such library"; open a.txt; check "and our own editor is there" "$(top)" "^F find"
# Without it.
leave; rm "$dir/bin/nvim"; mkdir "$dir/plain"; for x in /usr/bin/* /bin/*; do [ "${x##*/}" = nvim ] || ln -sf "$x" "$dir/plain/"; done
outer send $p "export PATH=$dir/plain" --enter; start; soon "without Neovim that is said" "Neovim isn't installed"; open a.txt; check "and our own editor opens it" "$(top)" "^F find"
exit $bad
