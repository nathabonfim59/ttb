# What nvim.sh and nvimend.sh share. Sourced with the program as the first argument.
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
printf 'vim.o.number = true\nvim.o.swapfile = true\nvim.o.updatetime = 300\nvim.keymap.set("n", "gz", "<Cmd>call setline(1, \\"mapped by the user\\")<CR>")\n' > "$dir/home/.config/nvim/init.lua"
# The client under test looks for `nvim` in the folders its shell had.
ln -s "$real" "$dir/bin/nvim"
# Another machine: this one, through an ssh that starts the real sftp server or just waits.
cat > "$dir/bin/ssh" <<'S'
#!/bin/bash
[ -n "${BRIDGE:-}" ] && TTB59_SOCKET="$BRIDGE" exec "$PROGRAM" server bridge
case "$*" in *" sftp") cd "$HOME/far" && exec /usr/lib/openssh/sftp-server ;; esac
exec -a ssh python3 -c 'import time; time.sleep(100)' "${@: -1}"
S
chmod +x "$dir/bin/ssh"; mkdir "$dir/home/far"; printf 'far text\nsecond\n' > "$dir/home/far/notes.txt"; chmod 640 "$dir/home/far/notes.txt"
inner server stop >/dev/null; sleep 0.5; SHELL=/bin/bash PATH="$dir/bin:$PATH" inner new "$dir/repo" --name w >/dev/null
git init -q; printf 'first line\nsecond line\nthird 你好 é😀 line\n' > a.txt; printf 'other file\n' > b.txt; printf 'x\n' > "we ird|q%#.txt"
outer send $p --key C-c; key --key C-c; outer send $p "export PATH=$dir/bin:\$PATH; env -u TTB59_PANE -u TTB59_WS SHELL=/bin/bash TTB59_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1
