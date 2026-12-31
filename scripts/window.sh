#!/usr/bin/env bash
# The window under a headless sway: it opens, takes keys and shows them. Needs sway, grim, wtype
# and wl-clipboard.
# Usage: scripts/window.sh bin/ttb [picture.png]
set -uo pipefail
t=$(realpath "$1"); pic=${2:-/dev/null}; dir=$(mktemp -d); chmod 700 "$dir"
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
# The cells are counted here; scripts/x11.sh has the painted interface.
mkdir -p "$dir/conf"; echo '{"ui_style": "cells"}' > "$dir/conf/config.json"
far() { TTB_SOCKET="$dir/far/s.sock" "$t" "$@"; }
trap '"$t" server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; kill $win $stay $sway 2>/dev/null; wait 2>/dev/null; sleep 0.3; far server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
win= sway= stay=
echo 'output HEADLESS-1 resolution 1000x640' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s
bad=0
# One keyboard stays plugged in, as on a desk: a busy window gets nothing from one that comes and goes.
wtype -s 300000 -k Shift_L & stay=$!
keys() { wtype -s 150 "$@"; }
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
"$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5
check "the window stays open" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
keys 'printf "\033[1;32mgreen\033[0m \033[44m blue \033[0m Tilde~ 漢 é\n"'; keys -k Return; sleep 0.5
check "typed keys reach the shell" "$("$t" capture $p)" "Tilde~ 漢 é"
keys -M ctrl -M shift d -m shift -m ctrl; for _ in $(seq 40); do "$t" ls --json | grep -q '"Split"' && break; sleep 0.1; done; sleep 0.4
check "ctrl-shift-d splits" "$("$t" ls --json)" '"Split"'
keys 'ls --color /'; keys -k Return; sleep 0.5
printf 'echo pasted-%s' "$(printf 'x\nid')" | wl-copy; sleep 0.3
keys -M ctrl -M shift v -m shift -m ctrl; sleep 0.6
check "ctrl-shift-v pastes" "$(for q in $("$t" pane ls --json | grep -o '"pane":[0-9]*' | cut -d: -f2); do "$t" capture %$q; done)" pasted-x
q=$("$t" pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); keys -k Return; TTB_PANE=$q "$t" hook claude <<<'{"hook_event_name":"UserPromptSubmit","session_id":"m1"}'
printf 'P6 2 1 255\n\377\0\0\0\0\377' | convert ppm:- "$dir/two.png"; wl-copy -t image/png < "$dir/two.png"; keys "cat > $dir/said"; keys -k Return; sleep 0.3; keys -M ctrl -M shift v -m shift -m ctrl; sleep 0.6; keys -k Return; keys -M ctrl d -m ctrl; sleep 0.3
f=$(tr -d ' \n' < "$dir/said"); check "a picture is pasted to an agent as a file" "$(cmp "$f" "$dir/two.png" 2>&1 && echo same)" same; [ -n "$f" ] && rm -rf "$(dirname "$f")"; TTB_PANE=$q "$t" hook claude <<<'{"hook_event_name":"SessionEnd","session_id":"m1"}'
printf 'top\n\033_Ga=T,f=24,s=1,v=1,c=10,r=3;/wCA\033\\\n\n\n\n\033P0;1q#1;2;0;100;0#1!60~-!60~-!60~\033\\end\n' > "$dir/pic"
keys "clear; cat $dir/pic"; keys -k Return; sleep 0.6; grim -t ppm "$dir/pic.ppm"; cp "$dir/pic.ppm" /tmp/pic.ppm 2>/dev/null
count() { python3 -I -c 'import sys; d=open(sys.argv[1],"rb").read(); h=len(d)%3; print(sum(1 for i in range(h,len(d),3) if d[i:i+3]==bytes.fromhex(sys.argv[2])))' "$dir/pic.ppm" "$1"; }
check "a kitty picture is drawn" "$(count ff0080 | awk '$1>2000{print "many"}')" many
check "and a sixel one" "$(count 00ff00 | awk '$1>500{print "many"}')" many
keys "stty raw -echo; printf '\\033[>1u'; head -c 7 | od -An -c > $dir/keys; stty sane; printf '\\033[<u'"; keys -k Return; sleep 0.4; keys -M ctrl a -m ctrl; sleep 0.4
check "kitty's keyboard protocol" "$(tr -d ' \n' < "$dir/keys")" '033[97;5u'
keys -M ctrl -M shift p -m shift -m ctrl; keys 'theme'; keys -k Return; sleep 0.3; keys 'nord'; sleep 0.3; keys -k Return; for _ in $(seq 40); do grep -q nord "$dir/conf/config.json" && break; sleep 0.1; done; sleep 0.4
check "search everywhere changes the theme" "$(cat "$dir/conf/config.json")" '"theme_preset": "nord"'
rows() { "$t" pane ls --json | grep -o '"rows":[0-9]*' | head -1 | cut -d: -f2; }
grim -t ppm "$dir/pic.ppm"; solid=$(count 2e3440); r1=$(rows); sed -i '1s/{/{"window_opacity": 0.5, "line_height": 2.4, /' "$dir/conf/config.json"; sleep 1.8; grim -t ppm "$dir/pic.ppm"
check "the background lets through what is behind it" "$([ "$solid" -gt 50000 ] && [ "$(count 2e3440)" -lt 500 ] && echo "yes $solid $(count 2e3440)" || echo "$solid $(count 2e3440)")" yes
check "lines stand further apart" "$([ "$(rows)" -lt $((r1 * 3 / 4)) ] && echo yes || echo "$r1 $(rows)")" yes
sed -i 's/"window_opacity": 0.5, "line_height": 2.4, //' "$dir/conf/config.json"; sleep 1
cd "$dir" && git init -q -b main shown && printf 'fn main() {\n    let x = "text" // note\n}\n' > shown/main.rs && "$t" new "$dir/shown" --name shown >/dev/null
keys -M ctrl -M shift p -m shift -m ctrl; keys 'switch workspace'; keys -k Return; keys 'shown'; keys -k Return; sleep 0.4; keys -M ctrl -M shift e -m shift -m ctrl; sleep 0.3; keys -k Return; sleep 0.4
keys -M ctrl -M shift e -m shift -m ctrl; sleep 0.3; keys -M ctrl c -m ctrl; sleep 0.3; check "ctrl-c in the tree of files copies the path" "$(timeout 2 wl-paste -n)" "$dir/shown/main.rs"
keys -M ctrl v -m ctrl; sleep 0.8; check "and ctrl-v makes a copy of the file" "$(ls "$dir/shown")" "main copy.rs"; rm -f "$dir/shown/main copy.rs"
grim "$dir/shot.png" && [ "$pic" != /dev/null ] && cp "$dir/shot.png" "$pic"
check "it draws something" "$(stat -c %s "$dir/shot.png" 2>/dev/null | awk '$1>6000{print "big"}')" big
kill $win; mkdir -m 700 "$dir/far" "$dir/bin"; far new "$dir" --name there >/dev/null
cat > "$dir/bin/ssh" <<S
#!/bin/bash
[ -e "$dir/down" ] && { echo "ssh: no route to box" >&2; exit 255; }
echo \$\$ > "$dir/ssh.pid"; TTB_SOCKET="$dir/far/s.sock" exec "$t" server bridge
S
chmod +x "$dir/bin/ssh"; PATH="$dir/bin:$PATH" "$t" -m box window there >"$dir/win.log" 2>&1 & win=$!
sleep 1.2; touch "$dir/down"; kill "$(cat "$dir/ssh.pid")"; sleep 0.8
check "the window outlives a lost connection" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
rm "$dir/down"; sleep 2.5; keys 'echo found-again'; keys -k Return; sleep 0.4
check "and connects again" "$(far capture %$(far pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2))" found-again
exit $bad
