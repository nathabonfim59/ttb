#!/usr/bin/env bash
# The editor's text in a size of its own: the keys, what is remembered, and that a press lands where
# the letters are. Needs sway and wtype. Usage: scripts/zoom.sh bin/ttb59 [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=; trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf" "$dir/demo"; printf 'output HEADLESS-1 resolution 1300x640\ndefault_border none\n' > "$dir/cfg"
set_to() { echo "{\"document_ratio\":0.7,\"editor_lsp\":false$1}" > "$dir/conf/config.json"; }; set_to ""
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
mouse() { { echo 'sleep 0.3'; printf '%s\n' "$@"; echo 'sleep 0.3'; } | timeout 20 python3 -I "$here/pointer.py" 1300 640; }
ctrl() { wtype -s 200 -M ctrl -s 50 -k "$1" -m ctrl; sleep 0.2; }
conf() { tr -d ' \n' < "$dir/conf/config.json"; }
cd "$dir/demo"; git init -q; for i in $(seq 60); do echo "value_$i = $i"; done > app.txt
"$t" window >"$dir/win.log" 2>&1 & win=$!; sleep 2; wtype -s 200 -k Return
wtype -s 200 -M ctrl -M shift -s 50 p -m shift -m ctrl; sleep 0.5; wtype -s 200 'go to file'; sleep 0.4; wtype -s 200 -k Return; sleep 0.5; wtype -s 200 'app.txt'; sleep 0.7; wtype -s 200 -k Return; sleep 1
size() { "$t" pane ls --json | grep -o '"rows":[0-9]*,"cols":[0-9]*'; }; was=$(size)
for _ in 1 2 3 4 5; do ctrl equal; done; sleep 0.6; check "ctrl and + make the editor's text larger" "$(conf)" '"editor_zoom":150'; check "and leave the terminal as it is" "$(size)" "$was"
grim "$pics/zoom-150.png"
mouse 'to 623 216' down up; wtype -s 200 'X'; sleep 0.2; ctrl s; sleep 0.6; check "a press lands on the letter it is on" "$(sed -n 6p app.txt)" "vaXlue_6"
mouse 'to 623 216' down 'to 652 249' up; wtype -s 200 'Y'; sleep 0.2; ctrl s; sleep 0.6; check "and one that is pulled takes what it went over" "$(sed -n 6p app.txt)" "vaYe_7 = 7"
for _ in $(seq 12); do ctrl minus; done; sleep 0.4; check "it gets no smaller than half" "$(conf)" '"editor_zoom":50'; grim "$pics/zoom-50.png"
ctrl 0; sleep 0.5; check "ctrl and 0 bring it back" "$(conf)" '"editor_zoom":100'
wtype -s 200 -k Escape; sleep 0.4; ctrl equal; sleep 0.8; check "in the terminal the same keys are the terminal's" "$([ "$(size)" != "$was" ] && echo other; conf)" other; check "and the editor keeps its size" "$(conf)" '"editor_zoom":100'
check "nothing went wrong" "$(cat "$dir/win.log"; echo fine)" "fine"
exit $bad
