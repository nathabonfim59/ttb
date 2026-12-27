#!/usr/bin/env bash
# Files of this computer pasted to a program on another machine, links marked under a resting
# pointer, and `ttb` by its name in a pane. Needs sway, wtype, wl-clipboard and grim.
# Usage: scripts/handed.sh bin/ttb [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}; cp "$t" "$dir/another-name"; t=$dir/another-name
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=; trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf" "$dir/bin" "$dir/home" "$dir/w"; export HOME="$dir/home" PATH="$dir/bin:$PATH"; echo '{"ui_style": "cells", "theme_preset": "nord"}' > "$dir/conf/config.json"
# Another machine: this one, through an ssh that starts the real sftp server, or keeps what is typed.
cat > "$dir/bin/ssh" <<'S'
#!/bin/bash
case "$*" in *" sftp") cd "$HOME" && exec /usr/lib/openssh/sftp-server ;; esac
exec -a ssh python3 -c 'import sys; open("over", "w").write(sys.stdin.readline())' "${@: -1}"
S
chmod +x "$dir/bin/ssh"; printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
paste() { wtype -s 200 -M ctrl -M shift -s 50 v -m shift -m ctrl; }
cd "$dir/w"; mkdir -p 'my things/in' src; echo deep > 'my things/in/x'; head -c 30000000 /dev/zero > big.bin; echo one > src/real.txt
"$t" window >"$dir/win.log" 2>&1 & win=$!; sleep 1.8; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
"$t" send $p 'command -v ttb; ttb version' --enter; sleep 0.6; s=$("$t" capture $p); check "ttb is there by its name in a pane" "$s" "/bin/ttb"; check "and runs" "$s" "ttb 0."
old=$HOME/.cache/ttb/pasted; mkdir -p "$old/1000-5/deep" "$old/mine"; echo x > "$old/1000-5/deep/y"
printf '%s\n%s\n' "$dir/w/my things" "$dir/w/big.bin" | wl-copy; "$t" send $p 'clear; ssh me@box.test' --enter; sleep 0.8; paste
for _ in $(seq 40); do s=$("$t" capture $p); [[ "$s" == *big.bin* ]] && break; sleep 0.2; done
"$t" send $p '' --enter; sleep 0.4; f=$(cat over); check "a folder and a large file get there" "$f" ".cache/ttb/pasted/"; eval "set -- $f"
check "the folder whole" "$(cat "$1/in/x" 2>&1)" deep; check "the file whole" "$(stat -c %s "$2" 2>&1)" 30000000; check "for this user alone" "$(stat -c %a "$(dirname "$2")" 2>&1)" 700
sleep 1; check "what is older than a week goes" "$(ls "$old")" mine; check "and nothing else" "$(ls "$old" | grep -c 1000-5; ls "$old" | wc -l)" "0
2"
printf 'just words' | wl-copy; "$t" send $p 'clear; ssh me@box.test' --enter; sleep 0.8; paste; sleep 0.6; "$t" send $p '' --enter; sleep 0.4; check "other text is only pasted" "$(cat over)" "just words"
# Without Ctrl a link is marked with dots once it is known to lead somewhere.
"$t" send $p "clear; printf 'src/real.txt src/gone.txt\\n'" --enter; sleep 0.6
row=$("$t" capture $p | grep -n '^src/real' | head -1 | cut -d: -f1); y=$((row * 18 + 4)); marks() { grim -g "$1,$((y - 14)) 100x26" -t ppm - | md5sum; }
rest() { { echo 'sleep 0.3'; echo "to $1 $2"; echo 'sleep 0.6'; } | timeout 20 python3 -I "$here/pointer.py" 1100 600; }
rest 700 500; a=$(marks 250); b=$(marks 370); rest 290 "$y"; grim "$pics/rest.png"; check "a link that leads somewhere is marked" "$([ "$(marks 250)" != "$a" ] && echo marked)" marked
rest 420 "$y"; check "one that doesn't isn't" "$([ "$(marks 370)" = "$b" ] && echo same)" same
# A row of the sidebar that had no room for its name says it in full under a resting pointer.
tab=$("$t" tab ls --json | grep -o '"id":[0-9]*' | tail -1 | cut -d: -f2); card() { grim -g "240,20 300x60" -t ppm - | md5sum; }
rest 700 500; a=$(card); rest 80 15; check "a short name needs no card" "$([ "$(card)" = "$a" ] && echo same)" same
"$t" tab rename "$tab" "the one with a very long name indeed" >/dev/null; rest 700 500; a=$(card)
# It goes when the pointer leaves the window, so it is looked at while that is there.
{ echo 'sleep 0.3'; echo "to 80 15"; echo 'sleep 1.6'; } | timeout 20 python3 -I "$here/pointer.py" 1100 600 & sleep 1.4; b=$(card); grim "$pics/card.png"; wait $!
check "a long one has one" "$([ "$b" != "$a" ] && echo card)" card; sleep 0.4; check "until the pointer leaves the window" "$([ "$(card)" = "$a" ] && echo gone)" gone
rest 700 500; check "that goes with the pointer" "$([ "$(card)" = "$a" ] && echo gone)" gone
check "nothing went wrong" "$(cat "$dir/win.log"; echo fine)" fine
exit $bad
