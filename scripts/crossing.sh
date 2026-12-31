#!/usr/bin/env bash
# Going to the workspaces of another machine and back in one window, and passwords in a keychain.
# With RING=kwallet the keychain is that of KDE; it needs kwalletd5, libqca-qt5-2-plugins, Xvfb, openbox and xdotool.
# With RING=keepassxc it is KeePassXC. RING=mute is one that stops answering.
# The other machine is a stand-in ssh that asks as the real one does. Usage: scripts/crossing.sh bin/ttb
set -uo pipefail
[ "${IN_BUS:-}" = 1 ] || { IN_BUS=1 exec dbus-run-session -- "$0" "$@"; }
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir -m 700 "$dir/far" "$dir/near" "$dir/bin" "$dir/run"
unset TTB_PANE TTB_WS; export SHELL=/bin/sh HOME="$dir" XDG_RUNTIME_DIR="$dir/run" TTB_CONFIG_DIR="$dir/conf" PATH="$dir/bin:$PATH"
near() { TTB_SOCKET="$dir/near/s.sock" timeout 20 "$t" "$@" 2>&1; }
far() { HOME="$dir/far" TTB_SOCKET="$dir/far/s.sock" timeout 20 "$t" "$@" 2>&1; }
ring=; trap 'near server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; [ -n "$ring" ] && kill $ring 2>/dev/null; sleep 0.3; rm -rf "$dir"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
lacks() { if [[ "$2" != *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: '$3' is in:"; echo "$2"; bad=1; fi; }
see() { for _ in $(seq ${RING:+1}50); do out=$(near capture $p); [[ "$out" == *"$2"* ]] && break; sleep 0.1; done; check "$1" "$out" "$2"; }
if [ "${RING:-}" = kwallet ]; then
  mkdir "$dir/kde"; printf '[Wallet]\nEnabled=true\nFirst Use=false\n[org.freedesktop.secrets]\napiEnabled=true\n' > "$dir/kde/kwalletrc"
  Xvfb -displayfd 3 -screen 0 900x600x24 -nolisten tcp 3>"$dir/number" >/dev/null 2>&1 & ring=$!
  for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; screen=:$(cat "$dir/number")
  DISPLAY=$screen openbox >/dev/null 2>&1 & ring="$ring $!"
  DISPLAY=$screen QT_QPA_PLATFORM=xcb XDG_CONFIG_HOME="$dir/kde" XDG_DATA_HOME="$dir/kde" KDE_FULL_SESSION=true kwalletd5 >"$dir/wallet.log" 2>&1 & ring="$ring $!"
  # Whoever sits there: a wallet of the plain kind, without a password, and yes, really.
  (export DISPLAY=$screen; for _ in $(seq 150); do grep -q "without parent" "$dir/wallet.log" && break; sleep 0.2; done; sleep 1
   xdotool mousemove 290 246 click 1; sleep 0.3; for _ in 1 2 3; do xdotool key Return; sleep 1; done) & ring="$ring $!"
  sleep 1
elif [ "${RING:-}" = mute ]; then
  # One that opens a session and answers nothing after that, as when it waits to be unlocked.
  python3 - <<'S' & ring=$!
import dbus, dbus.service, dbus.mainloop.glib
from gi.repository import GLib
dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
name = dbus.service.BusName("org.freedesktop.secrets", dbus.SessionBus())
class Mute(dbus.service.Object):
    @dbus.service.method("org.freedesktop.Secret.Service", in_signature="sv", out_signature="vo")
    def OpenSession(self, kind, x): return dbus.String("", variant_level=1), dbus.ObjectPath("/s/1")
    @dbus.service.method("org.freedesktop.Secret.Service", in_signature="a{ss}", out_signature="aoao", async_callbacks=("ok", "no"))
    def SearchItems(self, x, ok, no): pass
Mute(name, "/org/freedesktop/secrets")
GLib.timeout_add_seconds(90, lambda: GLib.MainLoop().quit())
GLib.MainLoop().run()
S
  sleep 1
elif [ "${RING:-}" = keepassxc ]; then
  # A database whose top group is shared with other programs.
  id=$(head -c 16 /dev/urandom | base64); hex=$(echo "$id" | base64 -d | od -An -tx1 | tr -d ' \n'); uuid="{${hex:0:8}-${hex:8:4}-${hex:12:4}-${hex:16:4}-${hex:20}}"
  mkdir "$dir/kp"; printf '[General]\nConfigVersion=2\nUpdateCheckMessageShown=true\n[FdoSecrets]\nEnabled=true\nShowNotification=false\nConfirmAccessItem=false\nConfirmDeleteItem=false\n[GUI]\nCheckForUpdates=false\n' > "$dir/kp/keepassxc.ini"
  echo "<KeePassFile><Meta><DatabaseName>ring</DatabaseName><CustomData><Item><Key>FDO_SECRETS_EXPOSED_GROUP</Key><Value>$uuid</Value></Item></CustomData></Meta><Root><Group><UUID>$id</UUID><Name>Root</Name></Group></Root></KeePassFile>" > "$dir/kp/ring.xml"
  printf 'secret-ring\nsecret-ring\n' | keepassxc-cli import -p "$dir/kp/ring.xml" "$dir/kp/ring.kdbx" >"$dir/wallet.log" 2>&1
  printf 'secret-ring\n' | QT_QPA_PLATFORM=offscreen keepassxc --config "$dir/kp/keepassxc.ini" --localconfig "$dir/kp/local.ini" --pw-stdin "$dir/kp/ring.kdbx" >>"$dir/wallet.log" 2>&1 & ring=$!
  sleep 3
else
  printf secret-ring | gnome-keyring-daemon --unlock --foreground --components=secrets >/dev/null 2>&1 & ring=$!
fi
cat > "$dir/bin/ssh" <<S
#!/bin/bash
[ "\$1" = -G ] && exit 0
[ "\$1" = -S ] && exit 1
if [ -e "$dir/new" ]; then
  a=\$("\$SSH_ASKPASS" "The authenticity of host 'box (10.0.0.1)' can't be established.
ED25519 key fingerprint is SHA256:abcdef.
Are you sure you want to continue connecting (yes/no/[fingerprint])? ")
  [ "\$a" = yes ] || { echo "Host key verification failed." >&2; exit 255; }
  rm "$dir/new"
fi
if [ -e "$dir/locked" ]; then
  for i in 1 2 3; do a=\$("\$SSH_ASKPASS" "me@box's password: "); [ "\$a" = "\$(cat "$dir/locked")" ] && break; [ \$i = 3 ] && { echo "me@box: Permission denied (password)." >&2; exit 255; }; done
fi
echo in >> "$dir/logins"
case "\${@: -1}" in
  *bridge*) [ -e "$dir/empty" ] && { echo "sh: exec: ttb: not found" >&2; exit 127; }; TTB_SOCKET="$dir/far/s.sock" exec "$t" server bridge;;
  *"ls --json"*) TTB_SOCKET="$dir/far/s.sock" exec "$t" ls --json;;
  "echo ttb-signed-in") echo ttb-signed-in;;
  *) echo "a shell on box"; exec sleep 30;;
esac
S
chmod +x "$dir/bin/ssh"
near machine add box me@box >/dev/null
far new "$dir" --name over-there >/dev/null; q=%$(far pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
near new "$dir" --name here >/dev/null; p=%$(near pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
near new "$dir" --name home >/dev/null
# Wide enough for the panel.
python3 - "$dir/near/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":24,"cols":130}}\n' % sys.argv[2].encode())
s.recv(4096)
P
near send $p "env -u TTB_PANE -u TTB_WS $t attach home" --enter; see "it starts here" " home "
sw() { near send $p --key C-b; near send $p ' '; sleep 0.4; near send $p "$1"; sleep 0.4; }

echo wrong-first > "$dir/locked"; touch "$dir/new"
sw 'New Workspace on box'; see "a machine is offered" "New Workspace on box"
near send $p --key enter; see "asks for a name" "Name of the new workspace"
near send $p made-there --enter; see "shows the key of a new machine" "SHA256:abcdef"
near send $p --key up; near send $p --key enter; see "asks for the password" "me@box's password:"
[ "${RING:-}" = mute ] && exit $bad
near send $p 'bad one'; sleep 0.4; out=$(near capture $p); check "which doesn't show" "$out" "•••••••"; lacks "in any way" "$out" "bad one"
near send $p --key enter; see "offers to keep it" "Keep it in the keychain?"; near send $p --key enter
sleep 0.6; see "a wrong one is asked for again" "me@box's password:"
near send $p wrong-first --enter; see "offers again" "Only this time"; near send $p --key down; near send $p --key enter
see "a workspace made on the other machine" "made-there · box"
check "it is there" "$(far ls)" made-there; check "and remembered as a machine with workspaces" "$(cat "$dir/conf/servers.json")" '"workspaces": true'
near send $p 'echo typed-ov''er' --enter; sleep 0.5; check "keys go there" "$(far capture "$(far pane ls --all --json | grep -o '"pane":[0-9]*' | tail -1 | sed 's/.*:/%/')")" typed-over
sw 'home computer'; see "this computer is in the list" "on this computer"; near send $p --key enter; see "and back" " home [1]"; lacks "without the other name" "$(near capture $p | tail -1)" "· box"
sw 'ssh machines'; near send $p --key enter; sleep 0.3; near send $p box --enter; sleep 0.3; near send $p 'spaces there' --enter; see "a machine's menu has its workspaces" "over-there"; near send $p --key escape; sleep 0.4
sw 'over-th'; see "its workspaces are in the switcher" "· box"; near send $p --key enter; see "one step to it, from the keychain" "over-there · box"
near send $p --key C-b; near send $p i; see "info says how far away it is" "Distance"; lacks "in time" "$(near capture $p | grep Distance)" "Distance   "; near send $p --key C-b; near send $p i
mkdir -p "$dir/far/.claude/projects/x"; printf '{"type":"user","cwd":"/srv/shop","gitBranch":"dev","message":{"content":"paint the shed"}}\n' > "$dir/far/.claude/projects/x/s-77.jsonl"
near send $p --key C-b; near send $p ' '; sleep 0.6; near send $p 'paint the'; see "sessions over there are found, with branch and age" "claude  now  dev  /srv/shop"; near send $p --key escape
sw 'New Workspace on This'; near send $p --key enter; sleep 0.4; near send $p third --enter; see "a new one here again" " third "

check "commands use the keychain too" "$(near -m box ls)" over-there
near new "$dir" --name plain >/dev/null; r=%$(near pane ls --all --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
seer() { for _ in $(seq 50); do out=$(near capture $r); [[ "$out" == *"$2"* ]] && break; sleep 0.1; done; check "$1" "$out" "$2"; }
check "forgetting" "$(near machine forget box)" "forgot 1 for box"
form() { sw 'ssh machines'; near send $p --key enter; sleep 0.3; near send $p box --enter; sleep 0.3; near send $p 'edit' --enter; sleep 0.5; for _ in 1 2 3 4; do near send $p --key tab; done; sleep 0.2; }
form; near send $p 'not-that'; near send $p --key C-t; see "a wrong password in the form is no good" "none that fits is kept"
near send $p --key C-u; near send $p 'wrong-first'; sleep 0.4; out=$(near capture $p); check "the form has a password" "$out" "•••••••••••"; lacks "which doesn't show" "$out" "wrong-first"
near send $p --key C-r; see "unless asked to" "wrong-first"; near send $p --key C-r
near send $p --key C-t; see "it is tried as it stands there" "signed in, "
lacks "and isn't kept by that" "$(near machine forget box)" "forgot 1"
near send $p --key enter; see "it is kept with the machine" "saved box"; lacks "but not in the file" "$(cat "$dir/conf/servers.json")" "wrong-first"
check "and ssh gets it" "$(near -m box ls </dev/null)" over-there
form; near send $p --key C-r; see "the form has it again" "wrong-first"; near send $p --key C-u; near send $p --enter ''; sleep 0.8
check "emptying it forgets it" "$(near machine forget box)" "forgot 0"
near send $r "$t -m box ls" --enter; seer "then it asks in the terminal" "me@box's password:"
near send $r wrong-first --enter; seer "and offers to keep it" "Keep it in the keychain? [y/N]"; lacks "nothing shows there either" "$out" "wrong-first"
near send $r y --enter; seer "and goes on" over-there
near send $r clear --enter; near send $r "$t -m box ls" --enter; seer "the next one doesn't ask" over-there; lacks "at all" "$out" "password"
near machine forget box >/dev/null; near send $r clear --enter; near send $r "$t -m box ls; echo le''ft" --enter; seer "asks again" "password:"
near send $r --key C-c; seer "ctrl-c gives up" left

sw 'over-th'; near send $p --key enter; see "a password is needed again" "me@box's password:"; near send $p --key escape; sleep 0.6
check "escape stays here" "$(near capture $p | tail -1)" third
# A connection that ends, and a password that was only for that time.
sw 'over-th'; near send $p --key enter; see "there with a password" "me@box's password:"; near send $p wrong-first --enter; see "only for now" "Only this time"; near send $p --key enter; see "it shows that one" "over-there · box"
far server restart >/dev/null; see "without the password it stays away, and says why" "Permission denied"; check "and what can be done" "$out" "Try Now"
near send $p --key enter; see "trying now asks" "me@box's password:"; near send $p --key escape; see "giving up brings the box back" "Try Now"
near send $p --key enter; see "it asks once more" "me@box's password:"; near send $p wrong-first --enter; see "offers to keep it" "Only this time"; near send $p --key enter; see "and is back" "Connected again"
sw 'home computer'; near send $p --key enter; see "home again" " home [1]"
rm "$dir/locked"; touch "$dir/empty"; sw 'New Workspace on box'; near send $p --key enter; sleep 0.3; near send $p x --enter
see "a machine without ttb" "box has no ttb yet"; near send $p --key escape
near machine rm box >/dev/null; lacks "gone from the file" "$(cat "$dir/conf/servers.json")" '"box"'
exit $bad
