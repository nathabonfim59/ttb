#!/usr/bin/env bash
# Files of other machines in a real Neovim, and how it ends. Usage: scripts/nvimend.sh bin/ttb59
. "$(dirname "$0")/nvims.sh"
conf ',"editor_neovim":true'; open a.txt; soon "a file opens in it" ":q close"
# It ends by itself.
key 'ggdGiagain'; key --key escape; key ':w' --enter; key 'ggOkept text'; sleep 0.3; kill -9 $(ours); soon "when it is killed that is said" "Neovim ended by itself"; soon "what was typed is there" "kept text"; check "in our own editor" "$(top)" "^S save"; key --key C-s; sleep 0.5; check "which saves it" "$(head -1 a.txt)" "kept text"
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
leave() { outer send $p --key C-b; key d; sleep 0.8; }
start() { outer send $p "env -u TTB59_PANE -u TTB59_WS SHELL=/bin/bash TTB59_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1.5; }
start; open b.txt; soon "again" "other file"; check "there is one" "$(count)" 1; key 'ccfound again'; key --key escape; key 'ggzz'; sleep 1; for q in $(pgrep -f "^$t attach w"); do grep -qz "^TTB59_SOCKET=$dir/in/" /proc/$q/environ && kill -9 $q; done; sleep 1; check "nor when the client is killed" "$(count)" 0; outer send $p $'stty sane\n'; outer send $p reset --enter; sleep 1.5
start; open b.txt; soon "text that wasn't saved then is found" "Unsaved text of b.txt"; key 'r'; for _ in 1 2 3 4; do key --key enter; done; soon "and brought back" "found again"; soon "still not saved" "b.txt ●"; key ':w' --enter; sleep 0.4; check "until it is" "$(cat b.txt)" "found again"; leave; for _ in $(seq 30); do [ "$(count)" = 0 ] && break; sleep 0.1; done; check "and then it isn't found once more" "$(ls "$dir/home/.local/state/nvim/swap" | grep -c b.txt)" 0; start
# A workspace of another machine.
leave; mkdir -m 700 "$dir/there" "$dir/far"; printf 'over there\n' > "$dir/there/t.txt"
far() { SHELL=/bin/bash TTB59_SOCKET="$dir/far/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; kill $(ours) 2>/dev/null; rm -rf "$dir"' EXIT
far new "$dir/there" --name there >/dev/null
outer send $p "env -u TTB59_PANE -u TTB59_WS BRIDGE=$dir/far/s.sock PROGRAM=$t TTB59_SOCKET=$dir/in/s.sock $t -m box attach there" --enter; sleep 2.5
open t.txt; soon "a file of another workspace opens in it" "over there"; soon "in the Neovim of here" ":q close"; key 'Aand back'; key --key escape; key ':w' --enter; gone "it saves" "●"; check "there" "$(cat "$dir/there/t.txt")" "over thereand back"
sleep 1; printf 'changed there\n' > "$dir/there/t.txt"; soon "a change made there shows" "changed there"; key 'x'; soon "a change of ours" "●"; key ':q' --enter; soon "isn't lost by q" "E37"; key ':q!' --enter
# A mistake in the user's settings.
leave; cp "$dir/home/.config/nvim/init.lua" "$dir/init.old"; echo 'error("my mistake")' >> "$dir/home/.config/nvim/init.lua"
start; soon "a mistake in the settings is shown by Neovim" "E5113"; for _ in 1 2 3; do key --key enter; done; key ':echo "goes " . "on"' --enter; soon "and it goes on after that" "goes on"; cp "$dir/init.old" "$dir/home/.config/nvim/init.lua"
# One that is too old, and one that doesn't start.
leave; rm "$dir/bin/nvim"; printf '#!/usr/bin/env python3\nimport os, time\nd = os.read(0, 4096)\nos.write(1, bytes([0x94, 1, d[2], 0xc0, 0x92, 1, 0x81, 0xa7]) + b"version" + bytes([0x83, 0xa5]) + b"major" + bytes([0, 0xa5]) + b"minor" + bytes([9, 0xa5]) + b"patch" + bytes([5]))\nos.read(0, 4096)\n' > "$dir/bin/nvim"; chmod +x "$dir/bin/nvim"
start; soon "one that is too old is named" "Neovim 0.9 is too old"; open a.txt; check "and our own editor opens it" "$(top)" "^F find"
leave; printf '#!/bin/sh\necho "no such library" >&2; exit 3\n' > "$dir/bin/nvim"
start; soon "one that doesn't start says why" "no such library"; open a.txt; check "and our own editor is there" "$(top)" "^F find"
# Without it.
leave; rm "$dir/bin/nvim"; mkdir "$dir/plain"; for x in /usr/bin/* /bin/*; do [ "${x##*/}" = nvim ] || ln -sf "$x" "$dir/plain/"; done
outer send $p "export PATH=$dir/plain" --enter; start; soon "without Neovim that is said" "Neovim isn't installed"; open a.txt; check "and our own editor opens it" "$(top)" "^F find"
exit $bad
