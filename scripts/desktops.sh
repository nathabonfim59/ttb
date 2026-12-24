#!/usr/bin/env bash
# The window in a real GNOME Shell or KDE Plasma that has no screen: tray icon, notification, keys and
# dark mode. Not part of check.sh, as it takes a gigabyte of packages: gnome-shell with
# gjs and gnome-shell-extension-appindicator, or plasma-workspace with plasma-desktop,
# kwin-wayland, qtwayland5, kdialog and kde-spectacle. With ibus-libpinyin, Chinese is typed too.
# Usage: scripts/desktops.sh bin/ttb59 gnome|kde [picture.png]
set -uo pipefail
t=$(realpath "$1"); which=$2; pic=${3:-/dev/null}; dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/conf" "$dir/home" "$dir/work"
export HOME="$dir/home" XDG_RUNTIME_DIR="$dir" TTB59_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/bus" LIBGL_ALWAYS_SOFTWARE=1
unset DISPLAY XAUTHORITY WAYLAND_DISPLAY
# What a desktop starts by itself has this folder in its environment too.
ours() { grep -lzxF "XDG_RUNTIME_DIR=$dir" /proc/[0-9]*/environ 2>/dev/null | cut -d/ -f3 | grep -vx "$$"; }
trap '"$t" server stop >/dev/null 2>&1; XDG_RUNTIME_DIR=; kill $(ours) 2>/dev/null; sleep 1; kill -9 $(ours) 2>/dev/null; wait 2>/dev/null; for m in doc gvfs; do fusermount3 -u "$dir/$m" 2>/dev/null; done; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2" | tail -15; bad=1; fi; }
soon() { local what=$1 want=$2 got; shift 2; for _ in $(seq 40); do got=$("$@" 2>&1); [[ "$got" == *"$want"* ]] && break; sleep 0.25; done; check "$what" "$got" "$want"; }
dbus-daemon --session --nofork --nopidfile --address="unix:path=$dir/bus" >"$dir/bus.log" 2>&1 &
for _ in $(seq 30); do [ -S "$dir/bus" ] && break; sleep 0.1; done
bus() { busctl --user --address="$DBUS_SESSION_BUS_ADDRESS" "$@"; }
echo '{"theme_follow_system": true, "theme_preset_light": "light", "theme_preset_dark": "nord", "notify_on_command_finish": "always"}' > "$dir/conf/config.json"
if [ "$which" = gnome ]; then
  export XDG_CURRENT_DESKTOP=GNOME XDG_SESSION_TYPE=wayland
  gsettings set org.gnome.shell enabled-extensions "['ubuntu-appindicators@ubuntu.com']"; gsettings set org.gnome.shell welcome-dialog-last-shown-version 99; gsettings set org.gnome.desktop.interface color-scheme prefer-dark
  [ -x /usr/libexec/ibus-engine-libpinyin ] && gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'us'), ('ibus', 'libpinyin')]"
  gnome-shell --headless --wayland --no-x11 --virtual-monitor 1280x800 --unsafe-mode >"$dir/desk.log" 2>&1 &
  js() { bus call org.gnome.Shell /org/gnome/Shell org.gnome.Shell Eval s "$1"; }
  up() { js 'Main.layoutManager._startingUp'; }; ready='false'
  shot() { [ "$pic" = /dev/null ] || bus call org.gnome.Shell /org/gnome/Shell/Screenshot org.gnome.Shell.Screenshot Screenshot bbs true false "$1" >/dev/null; }
  windows() { js 'global.get_window_actors().map(a => a.meta_window.get_wm_class() + (a.meta_window.has_focus() ? " focused" : "")).join()'; }
  # A keyboard of the shell's own.
  type() { js "const k = imports.gi.Clutter.get_default_backend().get_default_seat().create_virtual_device(1); let n = 0; for (const c of '$1${2-\\n}') { const v = c == '\\n' ? 0xff0d : c.charCodeAt(0); for (const s of [1, 0]) imports.gi.GLib.timeout_add(0, 20 * ++n, () => { k.notify_keyval(global.get_current_time() * 1000, v, s); return false; }); }; globalThis.keep = k; 1" >/dev/null; }
  # Its mouse: \"m X Y\", \"d\" and \"u\" for the button, one after the other.
  mouse() { js "const t = '$*'.split(' '); const p = globalThis.mouse ??= imports.gi.Clutter.get_default_backend().get_default_seat().create_virtual_device(0); let n = 0; for (let i = 0; i < t.length; i++) { const a = t[i]; const at = a == 'm' ? [+t[++i], +t[++i]] : null; imports.gi.GLib.timeout_add(0, 60 * ++n, () => { const now = global.get_current_time() * 1000; if (at) p.notify_absolute_motion(now, at[0], at[1]); else p.notify_button(now, 1, a == 'd' ? 1 : 0); return false; }); } 1" >/dev/null; sleep 1; }
  frame() { js 'global.get_window_actors().map(a => { const r = a.meta_window.get_frame_rect(); return [r.x, r.y, r.width, r.height].join(" ") + (a.meta_window.minimized ? " minimized" : "") + (a.meta_window.get_maximized() ? " large" : ""); }).join()' | grep -o '[0-9-]* [0-9-]* [0-9]* [0-9]*[a-z ]*' | head -1; }
  tray() { js 'Object.keys(Main.panel.statusArea).join()'; }; mark=appindicator
  notes() { js 'Main.messageTray.getSources().map(s => s.notifications.map(n => n.title + ": " + n.body)).join()'; }
else
  export XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland KDE_FULL_SESSION=true KDE_SESSION_VERSION=5 KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 QT_QUICK_BACKEND=software
  mkdir -p "$HOME/.config"; printf '[General]\nColorScheme=BreezeDark\n' > "$HOME/.config/kdeglobals"
  kwin_wayland --virtual --width 1280 --height 800 --no-lockscreen --no-global-shortcuts --socket wayland-kde >"$dir/desk.log" 2>&1 &
  for _ in $(seq 50); do [ -S "$dir/wayland-kde" ] && break; sleep 0.1; done
  export WAYLAND_DISPLAY=wayland-kde; dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_RUNTIME_DIR HOME KDE_FULL_SESSION KDE_SESSION_VERSION LIBGL_ALWAYS_SOFTWARE QT_QUICK_BACKEND QT_QPA_PLATFORM=wayland; QT_QPA_PLATFORM=wayland plasmashell >"$dir/shell.log" 2>&1 &
  up() { bus --no-pager list | grep -o 'org.kde.plasmashell\|org.kde.StatusNotifierWatcher' | LC_ALL=C sort -u | tr '\n' ' '; }; ready='org.kde.StatusNotifierWatcher org.kde.plasmashell'
  shot() { [ "$pic" = /dev/null ] || spectacle -b -n -f -o "$1" >/dev/null 2>&1; }
fi
soon "$which starts" "$ready" up; sleep 2
# GNOME starts in its overview, where typing searches.
[ $which = gnome ] && js 'Main.overview.hide()' >/dev/null
export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$')}
cd "$dir/work"; "$t" window >"$dir/win.log" 2>&1 & win=$!
items() { bus get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems; }
soon "its tray takes the icon" StatusNotifierItem items
p=%$("$t" pane ls --all --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
[ $which = gnome ] && { soon "and shows it" "$mark" tray; soon "the window has the keys" "focused" windows; type 'echo typed-ok'; soon "typing reaches the shell" "typed-ok" "$t" capture $p; }
if [ $which = gnome ] && [ -x /usr/libexec/ibus-engine-libpinyin ]; then
  src() { js 'const m = Main.panel.statusArea.keyboard._inputSourceManager; Object.keys(m.inputSources).map(k => m.inputSources[k].type + ":" + m.inputSources[k].id).join() + " now " + m.currentSource?.id + " ready " + m._ibusReady + " dis " + m._disableIBus'; }
  soon "an input method is ready" "ready true" src
  js 'Main.panel.statusArea.keyboard._inputSourceManager.inputSources[1].activate(true)' >/dev/null; sleep 3
  type nihao ''; sleep 2; shot "${pic%.png}-pinyin.png"; type ' '; soon "nihao gives Chinese" 你好 "$t" capture $p
  js 'Main.panel.statusArea.keyboard._inputSourceManager.inputSources[0].activate(true)' >/dev/null; sleep 1
fi
if [ $which = gnome ]; then
  # What GNOME itself has to say would lie over the title bar.
  js 'Main.messageTray.getSources().forEach(s => s.destroy())' >/dev/null; sleep 1.5
  read -r x y w h _ <<< "$(frame)"; echo "     the window is at $x $y, $w by $h"
  mouse m $((x + w / 3)) $((y + 17)); shot "${pic%.png}-bar.png"
  mouse m $((x + w / 3)) $((y + 17)) d m $((x + w / 3 + 20)) $((y + 30)) m $((x + w / 3 + 60)) $((y + 47)) u
  # GNOME shows no pointer of its own over a window that gives none.
  js 'const t = imports.gi.Meta.CursorTracker.get_for_display(global.display); globalThis.seen = [t.get_sprite() != null, t.get_hot().join(" ")].join()' > "$dir/bar-pointer"
  mouse m $((x + w / 2 + 60)) $((y + h / 2)); check "the pointer has a picture" "$(cat "$dir/bar-pointer"; js 'const u = imports.gi.Meta.CursorTracker.get_for_display(global.display); [u.get_sprite() != null, u.get_hot().join(" ")].join()')" "true,"
  shot "${pic%.png}-text.png"
  check "the title bar moves it" "$(frame)" "$((x + 60)) $((y + 30)) $w $h"; x=$((x + 60)); y=$((y + 30))
  mouse m $((x + w + 3)) $((y + h + 3)) d m $((x + w - 20)) $((y + h - 20)) m $((x + w - 97)) $((y + h - 57)) u
  check "its corner makes it smaller" "$(frame)" "$x $y $((w - 100)) $((h - 60))"; w=$((w - 100)); h=$((h - 60))
  mouse m $((x + w - 51)) $((y + 17)) d u; soon "a button makes it large" "1280 768 large" frame
  shot "${pic%.png}-large.png"; mouse m $((1280 - 51)) $((32 + 17)) d u; soon "and small again" "$x $y $w $h" frame
  mouse m $((x + w / 3)) $((y + 17)) d u d u; soon "so does a double click" "large" frame
  mouse m 400 49 d u; sleep 0.5; mouse m 400 49 d u d u; soon "and back" "$x $y $w $h" frame
fi
if [ $which = gnome ]; then
  mouse m $((x + w - 85)) $((y + 17)) d u; soon "a button puts it away" minimized frame
  "$t" send $p "printf '\\033]777;notify;From ttb59;look here\\007'" --enter
  soon "a notification arrives" "From ttb59" notes
  js 'global.get_window_actors()[0].meta_window.unminimize(); global.get_window_actors()[0].meta_window.activate(0)' >/dev/null; sleep 1
fi
if [ $which = kde ]; then
  # Another window in front, as nobody is told about what they look at.
  kdialog --title other --msgbox other >/dev/null 2>&1 & sleep 2
  "$t" send $p "printf '\\033]777;notify;From ttb59;look here\\007'" --enter; sleep 1.5
fi
shot "$pic"
check "nothing went wrong" "$(cat "$dir/win.log"; kill -0 $win && echo up)" up
[ $which = gnome ] && { mouse m $((x + w - 17)) $((y + 17)) d u; soon "a button closes it, and the icon stays" "none up" sh -c "[ -n \"\$(gdbus call --session -d org.gnome.Shell -o /org/gnome/Shell -m org.gnome.Shell.Eval 'global.get_window_actors().length' | grep \"'0'\")\" ] && echo none \$(kill -0 $win && echo up)"; }
[ $bad = 0 ] || { tail -12 "$dir/desk.log"; [ -f "$dir/shell.log" ] && tail -8 "$dir/shell.log"; }
exit $bad
