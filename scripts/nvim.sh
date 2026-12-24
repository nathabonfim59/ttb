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
git init -q; printf 'first line\nsecond line\nthird 你好 é😀 line\n' > a.txt; printf 'other file\n' > b.txt; printf 'x\n' > "we ird|q%#.txt"
outer send $p --key C-b; key d; sleep 0.3; outer send $p "export PATH=$dir/bin:\$PATH; env -u TTB59_PANE -u TTB59_WS SHELL=/bin/bash TTB59_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1
conf ''; open a.txt; soon "without the setting our own editor opens it" "^F find"; check "and no Neovim runs" "$(count)" 0
conf ',"editor_neovim":true'; soon "with it Neovim does" ":q close"; soon "and shows the file" "third 你好 é😀 line"; check "one runs" "$(count)" 1; soon "its own status line is there" "a.txt"
key 'gz'; soon "the user's settings are read" "mapped by the user"; soon "and the change is seen here" "a.txt ●"
key 'jA typed'; soon "it has modes" "INSERT"; soon "what is typed goes in" "second line typed"; key --key escape; gone "escape leaves that mode" "INSERT"; check "and not the file" "$(top)" "a.txt"
key ':w' --enter; soon "a colon and w save" "written"; check "in the file" "$(cat a.txt)" "second line typed"; gone "the dot goes" "●"
key 'ddx'; soon "it is there again after a change" "●"; key --key C-s; soon "ctrl-s saves too" "saved"; check "what is there" "$(head -c 40 a.txt | tr '\n' '/')" 'mapped by the user/hird '
exit $bad
