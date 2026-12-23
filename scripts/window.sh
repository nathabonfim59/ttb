#!/usr/bin/env bash
# The window under a headless sway: it opens, takes keys and shows them. Needs sway, grim, wtype
# and wl-clipboard.
# Usage: scripts/window.sh bin/ttb59 [picture.png]
set -uo pipefail
t=$(realpath "$1"); pic=${2:-/dev/null}; dir=$(mktemp -d); chmod 700 "$dir"
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
win= sway=
echo 'output HEADLESS-1 resolution 1000x640' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s
bad=0
# Each call plugs a keyboard in; the pause lets the window bind it before the first key.
keys() { wtype -s 150 "$@"; }
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
"$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5
check "the window stays open" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
keys 'printf "\033[1;32mgreen\033[0m \033[44m blue \033[0m Tilde~ 漢 é\n"'; keys -k Return; sleep 0.5
check "typed keys reach the shell" "$("$t" capture $p)" "Tilde~ 漢 é"
keys -M ctrl -M shift d -m shift -m ctrl; sleep 0.8
check "ctrl-shift-d splits" "$("$t" ls --json)" '"Split"'
keys 'ls --color /'; keys -k Return; sleep 0.5
printf 'echo pasted-%s' "$(printf 'x\nid')" | wl-copy; sleep 0.3
keys -M ctrl -M shift v -m shift -m ctrl; sleep 0.6
check "ctrl-shift-v pastes" "$(for q in $("$t" pane ls --json | grep -o '"pane":[0-9]*' | cut -d: -f2); do "$t" capture %$q; done)" pasted-x
keys -M ctrl -M shift p -m shift -m ctrl; keys 'theme'; keys -k Return; keys 'nord'; keys -k Return; sleep 0.4
check "search everywhere changes the theme" "$(cat "$dir/conf/config.json")" '"theme_preset": "nord"'
cd "$dir" && git init -q -b main shown && printf 'fn main() {\n    let x = "text" // note\n}\n' > shown/main.rs && "$t" new "$dir/shown" --name shown >/dev/null
keys -M ctrl -M shift p -m shift -m ctrl; keys 'switch workspace'; keys -k Return; keys 'shown'; keys -k Return; sleep 0.4; keys -M ctrl -M shift e -m shift -m ctrl; sleep 0.3; keys -k Return; sleep 0.4
grim "$dir/shot.png" && [ "$pic" != /dev/null ] && cp "$dir/shot.png" "$pic"
check "it draws something" "$(stat -c %s "$dir/shot.png" 2>/dev/null | awk '$1>6000{print "big"}')" big
exit $bad
