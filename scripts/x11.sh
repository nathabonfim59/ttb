#!/usr/bin/env bash
# The window on an X server: keys, clipboard, pointer, size and closing. Needs Xvfb, openbox, xdotool,
# xclip, x11-utils and imagemagick. Usage: scripts/x11.sh bin/ttb [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}; mkdir -p "$dir/conf" "$pics"
unset WAYLAND_DISPLAY TTB_PANE TTB_WS
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" HOME="$dir" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
x= wm= win= own=
# Another machine: this one, through an ssh that starts the real sftp server, or reads one line.
mkdir "$dir/bin"; export PATH="$dir/bin:$PATH"; cat > "$dir/bin/ssh" <<'S'
#!/bin/bash
case "$*" in *" sftp") cd "$HOME" && exec /usr/lib/openssh/sftp-server ;; esac
exec -a ssh python3 -c 'import sys; open("over", "w").write(sys.stdin.readline())' "${@: -1}"
S
chmod +x "$dir/bin/ssh"
trap '"$t" server stop >/dev/null 2>&1; kill $win $own $wm $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
key=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')
# The server picks a free number and says which; it lets in only who has the key.
export XAUTHORITY="$dir/auth"; touch "$XAUTHORITY"; xauth -q add :99 . "$key" 2>/dev/null
Xvfb -displayfd 3 -screen 0 1100x700x24 -auth "$XAUTHORITY" 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; [ -s "$dir/number" ] || { echo "FAIL no X server: $(cat "$dir/x.log" 2>/dev/null)"; exit 1; }
n=$(cat "$dir/number"); export DISPLAY=:$n
xauth -q add ":$n" . "$key"
openbox >"$dir/wm.log" 2>&1 & wm=$!; sleep 0.5
cd "$dir"; "$t" window >"$dir/win.log" 2>&1 & win=$!
id=; for _ in $(seq 50); do id=$(xdotool search --class ttb 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done
[ -n "$id" ] || { echo "FAIL no window: $(cat "$dir/win.log")"; exit 1; }; echo "ok   a window opens"
sleep 0.8; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
screen() { "$t" capture $p; }
for _ in $(seq 150); do [[ "$(screen)" == *'$'* && "$(xdotool getwindowfocus 2>/dev/null)" == "$id" ]] && break; sleep 0.1; done
check "it is named" "$(xprop -id "$id" _NET_WM_NAME WM_CLASS)" '"ttb"'
xdotool type --delay 12 'echo "Shift: AbC ~ {} $((40+2))"'; xdotool key Return; sleep 0.4
check "and has an icon" "$(xprop -id "$id" -notype 32c _NET_WM_ICON | head -c 60)" "64, 64"
check "typed keys arrive" "$(screen)" 'Shift: AbC ~ {} 42'
xdotool type --delay 30 'echo caf'; xdotool type --delay 60 'é ñ'; xdotool key Return; sleep 0.4; check "also those of another layout" "$(screen)" 'café ñ'
xdotool key --delay 20 a b c BackSpace BackSpace BackSpace; xdotool type 'echo held'; xdotool keydown x; sleep 0.8; xdotool keyup x; xdotool key Return; sleep 0.3; check "a held key repeats" "$(screen)" heldxxx
# What the server shows as the pointer: a beam over text, a hand over a tab, arrows over the edge of the sidebar.
shape() { xdotool mousemove --window "$id" "$1" "$2"; sleep 0.25; python3 -I - <<'P'
import ctypes as c
class Image(c.Structure): _fields_ = [("x", c.c_short), ("y", c.c_short), ("w", c.c_ushort), ("h", c.c_ushort), ("hx", c.c_ushort), ("hy", c.c_ushort), ("serial", c.c_ulong), ("px", c.POINTER(c.c_ulong))]
x, f = c.CDLL("libX11.so.6"), c.CDLL("libXfixes.so.3"); x.XOpenDisplay.restype = c.c_void_p; f.XFixesGetCursorImage.restype = c.POINTER(Image); f.XFixesGetCursorImage.argtypes = [c.c_void_p]
i = f.XFixesGetCursorImage(x.XOpenDisplay(None)).contents; print(i.w, i.h, i.hx, i.hy, hash(tuple(i.px[k] & 0xffffffff for k in range(i.w * i.h))))
P
}
beam=$(shape 600 300); hand=$(shape 60 17); edge=$(shape 208 300); none=$(shape 60 300)
check "the pointer is another one over a tab" "$([ -n "$hand" ] && [ "$beam" != "$hand" ] && echo so)" so; check "over the edge of the sidebar" "$([ "$edge" != "$hand" ] && [ "$edge" != "$beam" ] && [ "$edge" != "$none" ] && echo so)" so
check "and below the tabs" "$([ "$none" != "$hand" ] && [ "$none" != "$beam" ] && echo so)" so; check "a beam again over text" "$(shape 600 300)" "$beam"
# Rows are 32 high, from 6; a menu begins below the row clicked, and the next one has its title above its rows: a right click on the tab, a row of its menu, one of the next and a name.
tap() { xdotool mousemove --window "$id" "$1" "$2"; sleep 0.15; xdotool click "$3"; sleep 0.5; }
tap 60 17 3; import -window "$id" "$pics/menu.png"; tap 120 94 1; import -window "$id" "$pics/next.png"; tap 120 94 1; xdotool type --delay 20 Pointed; xdotool key Return; sleep 0.6
check "a group is made with the pointer alone" "$("$t" tab ls --json)" '"name":"Pointed"'
tap 60 400 3; import -window "$id" "$pics/below.png"; tap 120 334 1; xdotool type --delay 20 Second; xdotool key Return; sleep 0.6; import -window "$id" "$pics/groups.png"
check "and one from below the tabs" "$("$t" ls --json)" '"name":"Second"'
# A row gets a tint under the pointer and loses it again, the heading of a group too; the one picked has its own.
spots() { xdotool mousemove --window "$id" "$1" "$2"; sleep 0.3; import -window "$id" "$dir/h.png"; for y in 17 52 125; do convert "$dir/h.png" -crop "1x1+9+$y" -depth 8 txt:- | grep -oE '#[0-9A-F]{6}' | head -1; done; }
away=$(spots 600 300); tinted=; for y in 17 52 125; do [ "$(spots 60 $y)" = "$away" ] || tinted="$tinted$y "; done
check "rows and headings show that the pointer is over them, but not the one picked" "$(wc -w <<<"$tinted") $tinted" "2 17 "; check "and nothing stays of it" "$(spots 600 300)" "$away"
# The half of the switch under the sidebar that is in use: at rest, under the pointer, pressed, and pressed with the pointer gone.
eval "$(xdotool getwindowgeometry --shell "$id" | grep HEIGHT)"
half() { sleep 0.3; import -window "$id" "$dir/h.png"; convert "$dir/h.png" -crop "4x4+16+$((HEIGHT - 59))" -depth 8 txt:- | md5sum | cut -c1-8; }
xdotool mousemove --window "$id" 600 300; rest=$(half); xdotool mousemove --window "$id" 40 $((HEIGHT - 57)); over=$(half); xdotool mousedown 1; down=$(half)
xdotool mousemove --window "$id" 600 300; slid=$(half); xdotool mouseup 1; after=$(half)
check "a control shows the pointer on it and being pressed" "$(printf '%s\n' "$rest" "$over" "$down" | sort -u | wc -l)" 3
check "and lets go when the pointer leaves" "$slid $after" "$rest $rest"
# Below the plus of a group: nothing, after half a second its name, and nothing again after a key.
under() { import -window "$id" "$dir/h.png"; convert "$dir/h.png" -crop "60x12+170+42" -depth 8 txt:- | md5sum | cut -c1-8; }
xdotool mousemove --window "$id" 600 300; sleep 0.3; none=$(under); xdotool mousemove --window "$id" 197 17; sleep 0.15; soon=$(under); sleep 0.8; tip=$(under); xdotool key shift; xdotool key Escape; sleep 0.3
check "a sign says its name when the pointer rests on it" "$([ "$soon" = "$none" ] && [ "$tip" != "$none" ] && echo so)" so; check "until a key" "$(under)" "$none"
# The signs down the right edge: another view, away with the one that is lit, and back from the status bar.
WIDE=$(xdotool getwindowgeometry --shell "$id" | sed -n 's/^WIDTH=//p'); press() { xdotool mousemove --window "$id" "$1" "$2"; sleep 0.15; xdotool click 1; sleep 0.7; }
kept() { grep -o "\"right_panel_$1\": *[^,}]*" "$TTB_CONFIG_DIR/config.json" | sed 's/.*: *//' | tr -d '"\n '; }
xdotool key ctrl+shift+e; sleep 0.7; check "a key opens the panel" "$(kept visible) $(kept tab)" "true files"
press $((WIDE - 21)) 134; check "a sign at the edge shows its view" "$(kept visible) $(kept tab)" "true changes"
press $((WIDE - 21)) 134; check "the one that is lit hides the panel" "$(kept visible)" false
press $((WIDE - 21)) $((HEIGHT - 14)); check "the sign in the status bar brings it back" "$(kept visible) $(kept tab)" "true changes"
press $((WIDE - 21)) $((HEIGHT - 14)); check "and hides it" "$(kept visible)" false; xdotool mousemove --window "$id" 600 300
# The rows of the tree are lower than those of the window: the last one that fits is the one that is pressed there. A name is typed in it.
mkdir "$dir/low"; for i in $(seq 100 180); do echo "$i" > "$dir/low/f$i"; done; "$t" send $p --key C-u; "$t" send $p "cd $dir/low" --enter; sleep 0.8; xdotool key ctrl+shift+e; sleep 0.8
xdotool mousemove --window "$id" $((WIDE - 200)) $((HEIGHT - 71)); sleep 0.2; xdotool click 3; sleep 0.5; xdotool type rename; sleep 0.4; xdotool key Return; sleep 0.5; xdotool key ctrl+a; xdotool type f100; sleep 0.3; xdotool key Return; sleep 0.4
check "a name that is taken isn't given" "$(ls "$dir/low" | wc -l) $(cat "$dir/low/f100")" "81 100"; xdotool key ctrl+a; xdotool type 'named here'; xdotool key Return; sleep 0.6
low=$(cat "$dir/low/named here" 2>&1); check "the lowest row of the tree is the one that is pressed" "$([ "$low" -gt 115 ] && [ "$low" -lt 130 ] && [ ! -e "$dir/low/f$low" ] && echo so || echo "$low")" so
xdotool key ctrl+shift+e; sleep 0.5; [ "$(kept visible)" = false ] || press $((WIDE - 21)) $((HEIGHT - 14)); xdotool mousemove --window "$id" 600 300; xdotool click 1; "$t" send $p "cd $dir; clear" --enter; sleep 0.5
# The boxes of the changed files, and the message above them: a double click takes a word, Ctrl-Enter commits.
mkdir "$dir/box"; git init -q -b main "$dir/box"; for i in 1 2 3; do echo $i > "$dir/box/f$i"; done; in_box() { git -C "$dir/box" -c user.name=S -c user.email=s@x "$@"; }; in_box config user.name S; in_box config user.email s@x
"$t" send $p "cd $dir/box; clear" --enter; sleep 0.8; xdotool key ctrl+shift+g; sleep 0.9; xdotool mousemove --window "$id" $((WIDE - 200)) 155; sleep 0.3; import -window "$id" "$pics/boxes.png"
press $((WIDE - 334)) 257; check "a press on a box stages that file" "$(in_box diff --cached --name-only)" f2; press $((WIDE - 334)) 257; check "and unstages it" "[$(in_box diff --cached --name-only)]" "[]"
press $((WIDE - 334)) 203; check "that of a heading takes all" "$(in_box diff --cached --name-only | tr '\n' ' ')" "f1 f2 f3 "; press $((WIDE - 334)) 231
press $((WIDE - 200)) 90; xdotool type 'two wrong'; sleep 0.2; xdotool mousemove --window "$id" $((WIDE - 276)) 73; sleep 0.1; xdotool click --repeat 2 --delay 60 1; sleep 0.3; xdotool type files; sleep 0.2; xdotool key ctrl+Return; sleep 1
check "ctrl-enter commits what is written and ticked" "$(in_box log -1 --format=%s) $(in_box show --format= --name-only HEAD | tr '\n' ' ')" "two files f2 f3 "; import -window "$id" "$pics/boxed.png"
xdotool key ctrl+shift+g; sleep 0.4; [ "$(kept visible)" = false ] || press $((WIDE - 21)) $((HEIGHT - 14)); xdotool mousemove --window "$id" 600 300; xdotool click 1; "$t" send $p "cd $dir; clear" --enter; sleep 0.5
printf 'echo from-out''side é' | xclip -selection clipboard; sleep 0.2; xdotool key ctrl+shift+v; sleep 0.4; xdotool key Return; sleep 0.3
check "pasting" "$(screen)" 'from-outside é'
xdotool type 'clear; cat > got'; xdotool key Return; sleep 0.2
# In lines, since a terminal takes only so much of one.
awk 'BEGIN { for (i = 0; i < 15000; i++) print "0123456789012345678901234567890123456789" }' | xclip -selection clipboard; xdotool key ctrl+shift+v; sleep 2.5; xdotool key ctrl+d; sleep 0.5
check "a paste in many pieces" "$(wc -c < "$dir/got")" 615000
xdotool key ctrl+shift+p; sleep 0.3; xdotool type 'theme'; xdotool key Return; sleep 0.2; xdotool type 'nord'; xdotool key Return; sleep 0.4; import -window "$id" "$dir/a.png"
color() { convert "$dir/a.png" -crop "1x1+$1+$2" -depth 8 txt:- | grep -oE '#[0-9A-F]{6}' | head -1; }
check "it draws the theme" "$(color 500 400)" '#2E3440'
"$t" send $p 'clear; echo pick-this-word' --enter; sleep 0.4
row() { xdotool mousemove --window "$id" "$1" "$2"; }
# The second row of the pane, which begins after the sidebar.
xy=$(xdotool getwindowgeometry --shell "$id"); eval "$xy"; for y in 14 32 50; do row 300 $y; xdotool click --repeat 2 --delay 60 1; sleep 0.2; xdotool key ctrl+shift+c; sleep 0.3; c=$(timeout 2 xclip -o -selection clipboard | head -c 40); [[ "$c" == *pick* ]] && break; done
check "two clicks pick a word, and it can be copied" "$c" pick
"$t" send $p 'clear; seq 200' --enter; sleep 0.4; xdotool click --repeat 5 --delay 40 4; sleep 0.4; import -window "$id" "$dir/a.png"; cp "$dir/a.png" "$pics/x11.png"
c1=$("$t" pane ls --json | grep -o '"cols":[0-9]*' | head -1); xdotool windowsize --sync "$id" 700 500; sleep 0.6
check "the terminal follows the size" "$("$t" pane ls --json | grep -o '"cols":[0-9]*' | head -1 | sed "s/^$c1\$/same/")" cols
echo '{"keybindings": {"ZoomWindow": "ctrl-alt-m"}}' > "$dir/conf/config.json"; sleep 2; xdotool key ctrl+alt+m; sleep 0.6; check "maximized" "$(xprop -id "$id" _NET_WM_STATE)" MAXIMIZED_VERT; xdotool key ctrl+alt+m; sleep 0.5; check "and restored" "$(xprop -id "$id" _NET_WM_STATE | grep -c MAXIMIZED)" 0
mkdir -p "$dir/place"; check "a place opens in the window" "$("$t" "$dir/place" --json)" '"delivered":true,"launched":false'; check "as a tab" "$("$t" tab ls --json)" '"label":"place"'; check "ls names the window" "$("$t" ls)" "window"; "$t" pane close %$("$t" pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); sleep 0.5
xdotool key ctrl+comma; sleep 0.4; xdotool type 'zoompane'; sleep 0.2; xdotool key Return; sleep 0.3; xdotool key ctrl+alt+j; sleep 1.7; check "a shortcut is recorded by pressing it" "$(tr -d ' \n' < "$dir/conf/config.json")" '"ZoomPane":["ctrl-alt-j"]'
xdotool key Escape; sleep 0.2; xdotool key ctrl+comma; sleep 0.4; xdotool type 'closepane'; sleep 0.2; xdotool key Return; sleep 0.3; xdotool key ctrl+alt+j; sleep 1.7; xdotool key Return; sleep 0.4; check "taken from another action when told" "$(tr -d ' \n' < "$dir/conf/config.json")" '"ZoomPane":[],"ClosePane":["ctrl-alt-j"]'
xdotool key Return; sleep 0.3; xdotool key BackSpace; sleep 0.4; check "and taken away" "$(tr -d ' \n' < "$dir/conf/config.json")" '"ClosePane":[]'; xdotool key Escape; sleep 0.2
xdotool key F11; sleep 0.6; check "full screen" "$(xprop -id "$id" _NET_WM_STATE)" FULLSCREEN; xdotool key F11; sleep 0.5; check "and back" "$(xprop -id "$id" _NET_WM_STATE | grep -c FULLSCREEN)" 0
# A message to an agent, which `cat` stands in for: Shift-Enter is a line of it and Enter sends it.
"$t" send $p 'clear; cat > said' --enter; sleep 0.3; says() { TTB_PANE=${p#%} "$t" hook claude <<<"{\"hook_event_name\":\"$1\",\"session_id\":\"m1\"}"; sleep 0.4; }
says UserPromptSubmit; xdotool key ctrl+shift+i; sleep 0.3; xdotool type 'one'; xdotool key shift+Return; xdotool type 'two'; sleep 0.2; import -window "$id" "$pics/message.png"
xdotool key ctrl+shift+i; sleep 0.2; check "the message isn't sent before it is asked for" "$(wc -c < "$dir/said")" 0; xdotool key ctrl+shift+i; sleep 0.2; xdotool type ' three'; xdotool key Return; sleep 0.6; xdotool key ctrl+d; sleep 0.3
# A picture on the clipboard becomes a file, and its path is what an agent gets.
convert -size 40x30 xc:red "$dir/red.png"; xclip -selection clipboard -t image/png "$dir/red.png"; "$t" send $p 'clear; cat > said2' --enter; sleep 0.3
xdotool key ctrl+shift+v; sleep 0.6; xdotool key ctrl+shift+i; sleep 0.3; xdotool type 'see '; xdotool key ctrl+shift+v; sleep 0.5; xdotool key Return; sleep 0.6; xdotool key ctrl+d; sleep 0.3
read -r first _ second < "$dir/said2"; check "a picture is pasted as a file" "$(identify "$first" 2>&1)" "PNG 40x30"; check "also into a message" "$([ "$first" != "$second" ] && identify "$second" 2>&1)" "PNG 40x30"; rm -rf "$(dirname "${first:-/none/x}")" "$(dirname "${second:-/none/x}")" 2>/dev/null
"$t" send $p 'clear; ssh me@box.test' --enter; sleep 0.6; xdotool key ctrl+shift+v; sleep 1.2; xdotool key Return; sleep 0.4; f=$(tr -d ' \n' < "$dir/over")
check "over ssh it is copied there" "$f $(identify "$f" 2>&1) $(stat -c %a "$(dirname "$f")")" "/tmp/ttb-"; check "for its user alone" "$(identify "$f" 2>&1) $(stat -c %a "$(dirname "$f")")" "sRGB"; check "in a folder of its own" "$(stat -c %a "$(dirname "$f")")" 700; case "$f" in /tmp/ttb-*) rm -rf "$(dirname "$f")" ;; esac
check "a message of two lines, kept while the box was away" "$(tr '\n' '|' < "$dir/said")" "one|two three|"; says SessionEnd
# The sidebar's edge stays under the pointer, also where that is over a terminal; programs hear of the new size once.
xdotool windowsize --sync "$id" 1000 600; sleep 0.8; mkdir -p "$dir/bin"; "$t" send $p "clear; trap 'echo sized' WINCH" --enter; sleep 0.4
xdotool mousemove --window "$id" 208 300 mousedown 1; for to in $(seq 218 10 308); do xdotool mousemove --window "$id" $to 300; sleep 0.06; done; 
# Where the first pixel of the terminal is, for four steps in a row.
edge() { import -window "$id" -crop 1000x1+0+300 +repage "$dir/row.png"; convert "$dir/row.png" -depth 8 txt:- | awk -v b="$(convert "$dir/row.png" -depth 8 -format '%[hex:p{700,0}]' info:)" 'NR > 1 && index($3, b) { split($1, a, ","); print a[1]; exit }'; }
off=; for to in 312 316 320 324; do xdotool mousemove --window "$id" $to 300; sleep 0.15; e=$(edge); [ "${e:-999}" -ge $((to - 10)) ] && [ "$e" -le $((to + 12)) ] || off="$off $to:$e"; done; check "it doesn't jump on the way" "at$off." "at."; xdotool mousemove --window "$id" 308 300; sleep 0.1
wide() { tr -d ' \n' < "$dir/conf/config.json" | grep -o '"sidebar_columns":[0-9]*' | cut -d: -f2; }
xdotool mouseup 1; sleep 0.5; w=$(wide); check "the sidebar is as wide as it was dragged" "$([ "${w:-0}" -ge 37 ] && [ "$w" -le 40 ] && echo right || echo "$w columns")" right
"$t" send $p "" --enter; sleep 0.3; check "and the terminal took one new size" "$("$t" capture $p | grep -c '^sized')" 1
xdotool mousemove --window "$id" 308 300 mousedown 1; for to in $(seq 298 -10 208); do xdotool mousemove --window "$id" $to 300; sleep 0.03; done; xdotool mouseup 1; sleep 0.5; w=$(wide); check "and back again" "$([ "${w:-0}" -ge 25 ] && [ "$w" -le 27 ] && echo right || echo "$w columns")" right
xdotool mousemove --window "$id" 212 300 mousedown 1 mousemove --window "$id" 240 300 mousemove --window "$id" 292 300 mouseup 1; sleep 0.6; w=$(wide); check "also in one quick movement" "$([ "${w:-0}" -ge 35 ] && [ "$w" -le 38 ] && echo right || echo "$w columns")" right
echo '{"tab_bar_position": "top"}' > "$dir/conf/config.json"; sleep 2.2; check "tabs move to the top" "$(kill -0 $win && echo up; "$t" pane ls --json; cat "$dir/win.log")" up
echo '{"program_clipboard": true}' > "$dir/conf/config.json"; sleep 2.4
"$t" send $p "clear; awk 'BEGIN { for (i = 0; i < 300000; i++) printf \"k\" }' | base64 -w0 | (printf '\\033]52;c;'; cat; printf '\\007')" --enter; sleep 1.2
check "copying in many pieces" "$(timeout 5 xclip -o -selection clipboard | wc -c)" 300000
palette() { xdotool key ctrl+shift+p; sleep 0.4; xdotool type --delay 15 "$1"; sleep 0.5; xdotool key Return; sleep 0.6; }
mkdir "$dir/w"; git init -q "$dir/w"; cp "$pics/menu.png" "$dir/w/pic.png"; "$t" send $p "cd $dir/w; clear" --enter; sleep 0.6; palette 'go to file'; xdotool type --delay 15 'pic.png'; sleep 0.8; xdotool key Return; sleep 1.2
palette 'copy the picture'; check "a picture that is shown is copied" "$(timeout 5 xclip -o -selection clipboard -t image/png | file -)" "PNG image data"
mkdir "$dir/one" "$dir/two"; "$t" "$dir/one" "$dir/two" >/dev/null; check "several places at once" "$("$t" tab ls --json | grep -o '"label":"\(one\|two\)"' | sort -u | tr '\n' ' ')" '"label":"one" "label":"two"'
xdotool windowclose "$id" 2>/dev/null || true; sleep 0.1; "$t" window >"$dir/win.log" 2>&1 & win=$!; sleep 1.5
id=$(xdotool search --class ttb | tail -1); wmctl() { xprop -id "$id" WM_PROTOCOLS; }
check "it can be asked to close" "$(wmctl)" WM_DELETE_WINDOW
xdotool windowactivate --sync "$id" key --clearmodifiers alt+F4; for _ in $(seq 20); do kill -0 $win 2>/dev/null || break; sleep 0.1; done
check "and closes" "$(kill -0 $win 2>/dev/null && echo still || echo closed; cat "$dir/win.log")" closed
kill -0 $win 2>/dev/null; cat "$dir/win.log"
exit $bad
