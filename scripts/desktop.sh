#!/usr/bin/env bash
# The tray icon, notifications and the light/dark setting, on a session bus of its own. sway's bar
# hosts the icon; desktop.py stands in for the rest. Needs sway, swaybar, grim, dbus, python3-dbus
# and python3-gi.
# Usage: scripts/desktop.sh bin/ttb59 [picture.png]
set -uo pipefail
t=$(realpath "$1"); here=$(realpath "$(dirname "$0")"); pic=${2:-/dev/null}; dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf"
export XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
trap '"$t" server stop >/dev/null 2>&1; kill $(ours) $two $win $sway $desk $daemon 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
win= two= sway= desk= daemon=
# The windows of this check, however they were started.
ours() { for p in $(pgrep -f "$t window"); do tr '\0' '\n' 2>/dev/null < /proc/$p/environ | grep -qxF "TTB59_SOCKET=$dir/s.sock" && echo $p; done; true; }
dbus-daemon --session --nofork --nopidfile --address="unix:path=$dir/bus" >"$dir/bus.log" 2>&1 & daemon=$!
export DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/bus"
for _ in $(seq 30); do [ -S "$dir/bus" ] && break; sleep 0.1; done
python3 -I "$here/desktop.py" "$dir" >"$dir/desk.log" 2>&1 & desk=$!
printf 'output HEADLESS-1 resolution 1000x640\nbar {\n    position top\n    status_command while :; do sleep 60; done\n}\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
# Tries for up to 4 seconds until a command's output has a text, then checks it.
soon() { local what=$1 want=$2 got; shift 2; for _ in $(seq 20); do got=$("$@" 2>&1); [[ "$got" == *"$want"* ]] && break; sleep 0.2; done; check "$what" "$got" "$want"; }
echo '{"theme_follow_system": true, "theme_preset_light": "light", "theme_preset_dark": "nord", "notify_on_command_finish": "always"}' > "$dir/conf/config.json"
count() { grim -t ppm "$dir/pic.ppm"; python3 -I -c 'import sys; d=open(sys.argv[1],"rb").read(); h=len(d)%3; n=sum(1 for i in range(h,len(d),3) if d[i:i+3]==bytes.fromhex(sys.argv[2])); print("many" if n>int(sys.argv[3]) else n)' "$dir/pic.ppm" "$1" "$2"; }
"$t" window >"$dir/win.log" 2>&1 & win=$!
soon "a dark desktop gives the dark theme" many count 2e3440 50000
items() { busctl --user --address="$DBUS_SESSION_BUS_ADDRESS" get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems; }
soon "the bar takes the icon" StatusNotifierItem items
soon "and draws it" many count 1f2430 60
"$t" window >"$dir/two.log" 2>&1 & two=$!
sleep 1.2; check "a second window adds none" "$(items | awk '{print $2}')" 1
kill $two; two=; sleep 0.3
item=$(items | grep -o ':1\.[0-9]*' | head -1)
p=$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
"$t" send "%$p" "sleep 30" --enter; sleep 0.3
say() { TTB59_PANE=$p TTB59_WS=1 "$t" hook claude <<<"{\"hook_event_name\":\"$1\",\"session_id\":\"ab\",\"message\":\"$2\"}"; }
say UserPromptSubmit ""; say Notification "may I <b>go</b>?"
get() { gdbus call --address "$DBUS_SESSION_BUS_ADDRESS" --dest "$item" --object-path "$1" --method "${@:2}"; }
soon "an agent that asks turns it to attention" NeedsAttention get /StatusNotifierItem org.freedesktop.DBus.Properties.Get org.kde.StatusNotifierItem Status
soon "with a dot" many count ffa726 20
check "all properties are well formed" "$(get /StatusNotifierItem org.freedesktop.DBus.Properties.GetAll org.kde.StatusNotifierItem)" "An agent needs your input"
soon "the menu lists the agent" "claude  ● needs input · waiting" get /Menu com.canonical.dbusmenu.GetLayout 0 -- -1 '[]'
check "and the policy" "$(get /Menu com.canonical.dbusmenu.GetGroupProperties '[31, 33]' '[]')" "'toggle-state': <1>"
soon "a notification came, its text not markup" "may I &lt;b&gt;go&lt;/b&gt;? default Show" cat "$dir/notes"
"$t" tab new >/dev/null; sleep 0.5
now() { "$t" ls --json | grep -o '"active_tab":[0-9]*'; }
was=$(now); echo click > "$dir/do"; sleep 0.8
check "a click on it leads to its tab" "$([ "$(now)" != "$was" ] && echo moved || echo "$was $(now)")" moved
get /Menu com.canonical.dbusmenu.Event 31 clicked '<0>' 0 >/dev/null; sleep 0.5
check "the menu changes the policy" "$(cat "$dir/conf/config.json")" '"notify_on_command_finish": "never"'
echo light > "$dir/do"; sleep 0.8
soon "a light desktop gives the light theme" 0 count 2e3440 50000
grim "$pic" 2>/dev/null
check "the window is fine" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log" "$dir/desk.log")" up
# Closed by the desktop, the window leaves its icon.
shut() { swaymsg -s "$(ls "$dir"/sway-ipc.*)" kill >/dev/null; sleep 0.8; }
shows() { "$t" ls --json | grep -o '"clients":\["window"\]' || echo none; }
sed -i 's/"never"/"always"/' "$dir/conf/config.json"; sleep 2; shut
check "without a window the icon stays" "$(shows) $(items | awk '{print $2}') $(kill -0 $win 2>&1 && echo there)" "none 1 there"
say UserPromptSubmit ""; sleep 0.3; say Notification "and now?"; soon "it still tells of agents" "and now?" cat "$dir/notes"
soon "and lists them" "claude  ● needs input" get /Menu com.canonical.dbusmenu.GetLayout 0 -- -1 '[]'
get /StatusNotifierItem org.kde.StatusNotifierItem.Activate 0 0 >/dev/null; soon "a click opens a window again" window shows
soon "and the icon is that window's" gone sh -c "kill -0 $win 2>/dev/null || echo gone"
soon "of which there is one" "1" sh -c "busctl --user --address='$DBUS_SESSION_BUS_ADDRESS' get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems | awk '{print \$2}'"
echo '{"show_tray_icon": false}' > "$dir/conf/config.json"; sleep 2; shut
check "with the icon switched off nothing stays" "$(ours | wc -l)" 0
exit $bad
