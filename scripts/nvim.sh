#!/usr/bin/env bash
# Files edited by a real Neovim, in the terminal client. Usage: scripts/nvim.sh bin/ttb
. "$(dirname "$0")/nvims.sh"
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
open a.txt; soon "one file" "hird 你好"; key ':e b.txt' --enter; soon "e opens another beside it" "other file"; check "with a name of its own on top" "$(top)" "a.txt × │ b.txt"
act 'previous open file'; soon "our names go from one to the other" "hird 你好"; key ':b b.txt' --enter; soon "b does too" "other file"; key 'gg'; key 'cwOTHER'; key --key escape; act 'previous open file'; soon "with unsaved text left there" "b.txt ●"; check "the front one has none" "$(top)" "a.txt × │"
key ':qa' --enter; soon "qa says what isn't saved" "E37"; key ':wa' --enter; sleep 0.5; check "wa writes it" "$(cat b.txt)" "OTHER file"; act 'previous open file'; soon "back to the first" "hird 你好"
key ':bd b.txt' --enter; gone "bd takes a name away" "b.txt │"; key ':sp' --enter; soon "it has halves of its own" "a.txt "; pre $'\x02'; key ':echo "at " . line("w0")' --enter; soon "ctrl-b twice is its own" "at 1"; key ':on' --enter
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
exit $bad
