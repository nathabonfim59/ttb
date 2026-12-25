#!/usr/bin/env bash
# Pictures in the cells of a text, moving pictures, and programs that copy, in the window.
# Needs sway, grim and wl-paste. Usage: scripts/pictures.sh bin/ttb [folder for pictures]
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; pics=${2:-$dir}
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
win= sway=
trap '"$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir "$dir/conf"; echo '{}' > "$dir/conf/config.json"
printf 'output HEADLESS-1 resolution 1100x600\ndefault_border none\n' > "$dir/cfg"
sway -c "$dir/cfg" >"$dir/sway.log" 2>&1 & sway=$!
for _ in $(seq 50); do s=$(ls "$dir" | grep -m1 -E '^wayland-[0-9]+$') && break; sleep 0.1; done
[ -n "$s" ] || { echo "FAIL no compositor"; tail -5 "$dir/sway.log"; exit 1; }
export WAYLAND_DISPLAY=$s; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
# The colors on the screen, of those that are asked for.
colors() { grim -t ppm "$dir/pic.ppm"; python3 -I - "$dir/pic.ppm" "$@" <<'P'
import sys
d = open(sys.argv[1], "rb").read()[-1100 * 600 * 3:]
seen = {}
for i in range(0, len(d), 3): seen[d[i:i + 3]] = seen.get(d[i:i + 3], 0) + 1
print(" ".join(c for c in sys.argv[2:] if seen.get(bytes.fromhex(c), 0) > 200))
P
}
cd "$dir"; "$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 1.5; p=%$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
# A red picture in cells the program printed itself, as tmux has programs do.
printf '\033_Ga=T,U=1,q=2,i=9,f=24,s=1,v=1,c=8,r=2;/wAA\033\\\033[38;5;9m\U10eeee\u0305\u0305\U10eeee\U10eeee\U10eeee\U10eeee\n\U10eeee\u030d\U10eeee\U10eeee\U10eeee\U10eeee\033[0m\n' > cells
"$t" send $p 'cat cells' --enter; sleep 0.6; grim "$pics/cells.png"; check "a picture in the text's own cells" "$(colors ff0000)" ff0000
"$t" send $p clear --enter; sleep 0.5; check "it goes when they do" "[$(colors ff0000)]" "[]"
# By name: a file, one to delete, shared memory, and what must not be read.
cat > named.py <<'Q'
import base64, os, sys, termios, tty, select
kind, name, extra = sys.argv[1:4]
old = termios.tcgetattr(0); tty.setraw(0)
print("\033_Ga=T,i=31,f=24,s=8,v=8,c=8,r=3,t=%s%s;%s\033\\" % (kind, extra, base64.b64encode(name.encode()).decode()), end="", flush=True)
got = b""
while select.select([0], [], [], 1)[0] and not got.endswith(b"\033\\"): got += os.read(0, 200)
termios.tcsetattr(0, termios.TCSANOW, old)
print("\r\nnamed says", got.decode().strip("\033\\_"))
Q
python3 -c 'import sys; w = sys.stdout.buffer.write; w(b"junk" + bytes([0, 200, 255]) * 64 + b"more")' > raw; shm=ttb-check-$$; tail -c +5 raw > "/dev/shm/$shm"; trap 'rm -f "/dev/shm/$shm"; "$t" server stop >/dev/null 2>&1; kill $win $sway 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
tail -c +5 raw > "$dir/tty-graphics-protocol-x"; cp "$dir/tty-graphics-protocol-x" keep
named() { "$t" send $p clear --enter; sleep 0.3; "$t" send $p "$1" --enter; sleep 1.3; "$t" capture $p | grep -a 'named says' | tail -1; }
check "a picture by the name of its file" "$(named "python3 named.py f $dir/raw ,S=192,O=4") $(colors 00c8ff)" "Gi=31;OK 00c8ff"
check "in shared memory" "$(named "python3 named.py s /$shm ''") $(colors 00c8ff) $(ls "/dev/shm/$shm" 2>&1 | grep -c 'No such')" "Gi=31;OK 00c8ff 1"
check "in a file to delete" "$(named "python3 named.py t $dir/tty-graphics-protocol-x ''") $(ls)" "Gi=31;OK"; check "which is deleted" "[$(ls "$dir" | grep -c tty-graphics)]" "[0]"
check "others stay" "$(named "python3 named.py t $dir/keep ''") $(ls keep)" "OK keep"
check "what isn't a file is refused" "$(named "python3 named.py f /proc/self/environ ''")" "EINVAL"
check "and what isn't there" "$(named "python3 named.py f $dir/none ''")" "EBADF"
"$t" send $p clear --enter; sleep 0.4
# Green and blue, 400 ms each.
printf '\033_Ga=T,q=2,i=5,f=24,s=1,v=1,c=8,r=3;AP8A\033\\\033_Ga=f,q=2,i=5,f=24,s=1,v=1,z=400;AAD/\033\\\033_Ga=a,q=2,i=5,r=1,z=400,s=3,v=1\033\\' > moves
"$t" send $p 'cat moves' --enter; sleep 0.4; all=; for _ in 1 2 3 4 5 6 7 8; do all="$all $(colors 00ff00 0000ff)"; sleep 0.13; done
check "a moving picture moves" "$(tr ' ' '\n' <<< "$all" | sort -u | grep . | tr '\n' ' ')" "0000ff 00ff00"
check "one frame at a time" "[$(grep -c '00ff00 0000ff' <<< "$(for _ in 1 2 3; do colors 00ff00 0000ff; sleep 0.1; done)")]" "[0]"
echo '{"program_clipboard": true}' > conf/config.json; sleep 2.4
# A compositor gives the clipboard only to a window that was typed in.
wtype -s 200 -k Return -s 100
# Copying. A program that calls itself ssh stands for one on another machine.
"$t" send $p 'clear' --enter; cp "$here/copier.py" farbox; cp "$pics/cells.png" one.png; q() { "$t" send $p "$1" --enter; sleep 1; "$t" capture $p | grep -a 'copy says' | tail -1; }
"$t" machine add box me@farbox >/dev/null
check "a program on another machine may not copy" "$(q "bash -c 'exec -a ssh python3 farbox one.png image/png x2'")" "copy says EPERM"
check "whatever programs here may do" "$(q 'python3 farbox one.png image/png')" "copy says DONE"
check "a machine is allowed to" "$("$t" machine clipboard box on)" "may copy"
check "then it copies a picture" "$(q "bash -c 'exec -a ssh python3 farbox one.png image/png x3'")" "copy says DONE"
check "which is what others paste" "$(timeout 3 wl-paste -t image/png | cmp - one.png && echo same)" same
check "a picture that isn't one is refused" "$(q "bash -c 'exec -a ssh python3 farbox cells image/png x4'")" "copy says EINVAL"
"$t" send $p "printf '\\033]52;c;aGVsbG8=\\007'" --enter; sleep 0.8; check "and with the setting, programs here copy text" "$(timeout 3 wl-paste -n)" hello
echo '{"program_clipboard": false}' > conf/config.json; sleep 2.4; check "without it, they don't" "$(q 'python3 farbox one.png image/png')" "copy says EPERM"
kill $win; wait $win 2>/dev/null; win=
"$t" send $p 'python3 farbox one.png image/png x5' --enter; sleep 4.6; check "without a client there is no clipboard" "$("$t" capture $p | grep -a 'copy says' | tail -1)" "copy says ENOSYS"
exit $bad
