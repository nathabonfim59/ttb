#!/usr/bin/env bash
# Files edited by a real Neovim, in the window on an X server. Needs Xvfb, openbox, xdotool, xclip and
# imagemagick. Usage: scripts/nvimwin.sh bin/ttb [folder for pictures]
set -uo pipefail
for n in "${TTB_TEST_NVIM:-}" "$(command -v nvim)" "$HOME/nvim/nvim-linux-x86_64/bin/nvim"; do [ -n "$n" ] && [ -x "$n" ] && real=$(realpath "$n") && break; done
[ -n "${real:-}" ] || { echo "skip: Neovim isn't installed, so nothing was checked"; exit 0; }
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}; mkdir -p "$dir/conf" "$dir/bin" "$dir/home/.config/nvim" "$dir/repo" "$pics"
unset WAYLAND_DISPLAY TTB_PANE TTB_WS
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" HOME="$dir/home" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none" PATH="$dir/bin:$PATH"
ln -s "$real" "$dir/bin/nvim"; echo '{"editor_neovim":true,"module_lsp":false}' > "$dir/conf/config.json"
printf 'vim.o.number = true\nvim.keymap.set("n", "<C-S-x>", "<Cmd>call setline(1, \\"both keys\\")<CR>")\nvim.keymap.set("n", "<C-i>", "<Cmd>call setline(1, \\"not a tab\\")<CR>")\n' > "$dir/home/.config/nvim/init.lua"
x= wm= win=
ours() { for q in $(pgrep -x nvim); do q=/proc/$q; tr '\0' '\n' 2>/dev/null < "$q/environ" | grep -qx "HOME=$dir/home" && [ "$(readlink "$q/exe" 2>/dev/null)" = "$real" ] && echo "${q#/proc/}"; done; }
count() { ours | wc -l; }
trap '"$t" server stop >/dev/null 2>&1; kill $win $wm $x $(ours) 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; import -window root "$pics/nvimwin-failed.png"; fi; }
key=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')
export XAUTHORITY="$dir/auth"; touch "$XAUTHORITY"; xauth -q add :99 . "$key" 2>/dev/null
Xvfb -displayfd 3 -screen 0 1100x700x24 -auth "$XAUTHORITY" 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; [ -s "$dir/number" ] || { echo "FAIL no X server: $(cat "$dir/x.log" 2>/dev/null)"; exit 1; }
n=$(cat "$dir/number"); export DISPLAY=:$n; xauth -q add ":$n" . "$key"
openbox >"$dir/wm.log" 2>&1 & wm=$!; sleep 0.5
cd "$dir/repo"; git init -q; printf 'one two\nthree\n' > a.txt; printf 'aaa\nbbb\nccc\n' > b.txt
up() { "$t" window >"$dir/win.log" 2>&1 & win=$!; id=; for _ in $(seq 50); do id=$(xdotool search --class ttb 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done; [ -n "$id" ] || { echo "FAIL no window: $(cat "$dir/win.log")"; exit 1; }; for _ in $(seq 30); do [ "$(xdotool getwindowfocus 2>/dev/null)" = "$id" ] && break; sleep 0.1; done; sleep 0.8; }
type() { xdotool type --delay 25 "$1"; sleep 0.3; }
press() { xdotool key --delay 40 "$@"; sleep 0.3; }
# What a file has, once it is as wanted.
file() { for _ in $(seq 20); do [[ "$(cat "$2")" == *"$3"* ]] && break; sleep 0.15; done; check "$1" "$(cat "$2")" "$3"; }
shot() { import -window "$id" "$pics/nvimwin-$1.png"; }
open() { press ctrl+shift+p; type "go to file"; press Return; type "$1"; sleep 0.4; press Return; sleep 1; }
# xdotool changes the layout for a letter that isn't on it, and back: that needs time.
up; open a.txt; check "Neovim runs for a file" "$(count)" 1; shot open
# The cursor is a block, and a bar while typing. The colored pixels in the columns it is in say which.
shape() { import -window "$id" "$dir/c.png"; convert "$dir/c.png" -fuzz 2% -fill white -opaque "#7fb4ca" -format '%c' histogram:info:- | awk -F: '/#FFFFFF/{print $1 + 0}'; }
sed -i 's/^{/{"cursor_blink":false,/' "$dir/conf/config.json"; sleep 2.4; a=$(shape); type i; b=$(shape); press Escape; c=$(shape)
check "the cursor is a block, and a bar while typing" "$([ $((a - b)) -gt 40 ] && [ $((c - b)) -gt 40 ] && echo yes || echo "$a $b $c")" yes
type 'iAb '; xdotool type --delay 250 'é'; sleep 0.3; type '{ '; press Escape; type ':w'; press Return; file "typed text is saved" a.txt "Ab é{ one two"
type '0cwQuick'; xdotool key --delay 0 Escape j; sleep 0.3; type 'x:w'; press Return; file "a key right after escape is one of its own" a.txt "Quick é{ one two
thre"
type 'ggdGiline 1'; press Return; type 'line 2'; press Escape ctrl+s; file "ctrl-s saves" a.txt "line 1
line 2"
press ctrl+shift+x ctrl+s; file "keys no terminal has reach it" a.txt "both keys"; press ctrl+i ctrl+s; file "and control i isn't a tab" a.txt "not a tab"
# The clipboard is the one of all programs.
printf 'pasted\n:q!\n' | xclip -selection clipboard; press g g; type '"+P'; press ctrl+s; file "what others copied is put" a.txt "pasted
:q!
not a tab"
type 'G"+yy'; sleep 0.5; check "what is copied here others get" "$(timeout 3 xclip -selection clipboard -o)" "line 2"
printf 'second\n:w' | xclip -selection clipboard; type 'Go'; press ctrl+shift+v; press Escape ctrl+s; file "pasting while typing" a.txt "line 2
second
:w"
type ':nnoremap <F6> Gof6 came<Esc>'; press Return; press F6; press ctrl+s; file "f6 is for Neovim" a.txt "f6 came"
# A block, with a key that pastes elsewhere.
type ':e b.txt'; press Return; press g g 0 ctrl+v j j; shot block; type 'Ix'; press Escape ctrl+s; file "a block takes text on every line" b.txt "xaaa
xbbb
xccc"
xdotool windowsize "$id" 800 500; sleep 1; type 'Gosmaller'; press Escape ctrl+s; file "it goes on after another size" b.txt smaller; shot small; xdotool windowsize "$id" 1000 640; sleep 0.8
# The other mode, colors, and a wide sign.
printf '# A title\n\nSome *text* 你好 and `code`.\n' > c.md; type ':e c.md'; press Return; type ':set termguicolors spell'; press Return; type 'jjA wrongg'; sleep 0.5; shot typing; press Escape ctrl+s
# It ends by itself.
type 'ggOkept'; sleep 0.4; kill -9 $(ours); sleep 1; shot ended; check "none runs after it was killed" "$(count)" 0; press ctrl+s; file "what was typed was kept, and our editor saves it" c.md "kept
# A title"
press ctrl+shift+p; type "start neovim again"; press Return; sleep 1.2; check "it can be started again" "$(count)" 1
# Closing with unsaved text, and being killed.
type 'ggOlost?'; press Escape; sleep 1; shot unsaved; xdotool key alt+F4; for _ in $(seq 20); do [ "$(count)" = 0 ] && break; sleep 0.15; done; check "none stays when the window is closed" "$(count)" 0; wait $win 2>/dev/null
check "the file is as it was" "$(head -1 c.md)" kept; up; shot found0; open c.md; shot found; check "one runs again" "$(count)" 1; type r; press Return Return Return Return; press ctrl+s; file "unsaved text is found again" c.md 'lost?'
kill -9 $win; for _ in $(seq 20); do [ "$(count)" = 0 ] && break; sleep 0.15; done; check "nor when the window is killed" "$(count)" 0
exit $bad
