#!/usr/bin/env bash
# Language servers in the editor, with a stand-in for one. Usage: scripts/tongues.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); fake=$(mktemp -d); cp "$here/speaker.py" "$fake/pyright-langserver"; chmod +x "$fake/pyright-langserver"; export PATH="$fake:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
soon() { for _ in $(seq 20); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.15; done; check "$1" "$s" "$2"; }
gone() { for _ in $(seq 20); do s=$(screen); [[ "$s" == *"$2"* ]] || break; sleep 0.15; done; if [[ "$s" == *"$2"* ]]; then echo "FAIL $1: still there"; echo "$s"; bad=1; else echo "ok   $1"; fi; }
act() { pre ' '; key "$1"; key --key enter; }
echo '{"module_lsp": true}' > "$dir/conf/config.json"; sleep 2.6
git init -q; printf 'def greet(who):\n    return who\n\nx = "é😀" + wrong\ny = greet(x)   \n' > app.py; printf 'from app import greet\nz = greet(1)\n' > lib.py; printf 'plain\n' > notes.rs
pre e; key --key enter; soon "a file opens" "def greet"; soon "what is wrong is counted" "✗ 1"
key --key down --key down --key down; soon "and said on its line" "this is wrong"
act 'problems'; soon "problems are listed" "app.py:4"; key --key enter; soon "enter goes there" "4:12"
act 'what can be done'; soon "it offers a remedy" "Make it right"; key --key enter; soon "which is made" '+ right'; gone "nothing is wrong then" "✗ 1"
key --key down --key home; key $'\e[C\e[C\e[C\e[C\e[C'; key $'\e[24~'; soon "f12 goes to the definition" "1:5"
key $'\e[1;3D'; soon "alt-left goes back" "5:6"; key $'\eOP'; soon "f1 says what it is" "Says what it is."; key --key escape; gone "escape puts that away" "Says what it is."
check "and leaves the file open" "$(screen)" "def greet"
key --key end --key enter; key 'al'; soon "names are offered while typing" "alpha_two"; key --key down; key --key tab; soon "tab takes one" "alpha_two"; gone "the list is gone" "alpha_one"
key '(1,'; soon "the call is explained" "‹second›"; key ')'
key $'\eF'; sleep 0.5; key --key C-s; sleep 0.4; check "laying out takes the spaces" "$(sed -n 5p app.py)" 'y = greet(x)'; check "all of them" "[$(grep -c ' $' app.py)]" "[0]"
pre e; key --key down; key --key enter; soon "a second file" "from app import"; key --key down --key home; key $'\e[C\e[C\e[C\e[C'; key $'\e[24;2~'; soon "uses in both files" "Used in 4 places"; check "with their lines" "$(screen)" "app.py:5"; key --key escape
key $'\e[12~'; soon "a new name is asked for" "New name for greet"; for _ in 1 2 3 4 5; do outer send $p --key backspace; done; key 'hello' --enter; soon "it is there in this file" "z = hello(1)"; soon "and how many" "changed 2 files"
key --key C-s; act 'next open file'; soon "and in the other" "def hello"; key --key C-s; sleep 0.3; check "saved in both" "$(grep -c hello app.py lib.py | tr '\n' ' ')" "app.py:2 lib.py:2"
act 'name in the project'; key 'hel' --enter; soon "names of the project" "app.py:1"; key --key escape
check "one server for all" "$(pgrep -fc "$fake/pyright-langserver")" 1
pkill -f "$fake/pyright-langserver"; sleep 1.5; check "one that ends is started again" "$(pgrep -fc "$fake/pyright-langserver")" 1
# Two halves of the editor, with app.py in front and lib.py open too.
twice() { screen | grep -c "$1.*$1"; }
key $'\x1c'; sleep 0.3; check "ctrl-backslash shows the file twice" "$(twice 'def hello')" 1
key $'\x07'; key '1' --enter; key 'QQ'; sleep 0.3; check "what is typed shows in both halves" "$(twice 'QQdef')" 1; key --key C-z; sleep 0.3; check "so does undoing it" "$(twice 'QQdef')" 0
act 'next open file'; soon "one half gets another file" "from app import"; check "the other keeps its own" "$(screen)" "def hello"
key $'\e[17;2~'; key $'\x07'; key '1' --enter; key 'ZZ'; sleep 0.3; check "shift-f6 takes the keys to the other half" "$(screen)" "ZZdef hello"; key --key C-z
key --key escape; gone "escape closes that half" "def hello"; check "the other stays" "$(screen)" "from app import"; check "and its file is open still" "$(screen | head -1)" "app.py"
printf '\xc4\xe3\xba\xc3\xa3\xac\xca\xc0\xbd\xe7\n' > zh.txt; act 'go to file'; key 'zh.txt'; sleep 0.5; key --key enter; soon "a file in gb18030 is read" "你好，世界"; check "and named so" "$(screen | tail -1)" "gb18030"
key --key end; key '好'; key --key C-s; sleep 0.4; check "and written the same way" "$(od -An -tx1 zh.txt | tr -d ' \n')" "c4e3bac3a3accac0bde7bac30a"
echo '{"module_lsp": false, "editor_lsp": true}' > "$dir/conf/config.json"; sleep 2.6; check "the module turned off ends them" "$(pgrep -fc "$fake/pyright-langserver")" 0
echo '{"editor_lsp": true}' > "$dir/conf/config.json"; sleep 3.5; check "its old name in the settings still turns it on" "$(pgrep -fc "$fake/pyright-langserver")" 1; outer send $p --key C-b; key d; sleep 0.8; check "none stays when the window goes" "$(pgrep -fc "$fake/pyright-langserver")" 0
exit $bad
