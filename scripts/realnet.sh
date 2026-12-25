#!/usr/bin/env bash
# Another machine for real: a user behind a real sshd in a network of its own, whose links are cut.
# Adds a user, network devices and firewall rules with sudo and removes them again, so it is for a
# throwaway machine only and not part of check.sh. Takes two minutes; "files" does only the login and SFTP.
# Usage: THROWAWAY=1 scripts/realnet.sh all|files bin/ttb [folder for screenshots]
[ "${THROWAWAY:-}" = 1 ] || { echo "this changes users and networking; set THROWAWAY=1 on a machine you can lose"; exit 2; }
id far >/dev/null 2>&1 && { echo "there is a user called far already"; exit 2; }
bad=0; t=$(realpath "$2"); d=$(mktemp -d); pics=${3:-$d}; chmod 700 $d; mkdir -m 700 $d/o $d/n $d/run; win= sway= here=
F() { sudo -n -u far env -i HOME=/home/far USER=far SHELL=/bin/bash PATH=/usr/bin:/bin:/home/far/.local/bin "$@"; }
clean() {
  O server stop; N server stop; kill $win $sway $here 2>/dev/null; F /home/far/.local/bin/ttb server stop
  [ -s $d/sshd.pid ] && sudo kill $(sudo cat $d/sshd.pid); sudo pkill -u far; sudo iptables -D OUTPUT -d 10.99.1.2 -j DROP 2>/dev/null; sudo iptables -D INPUT -s 10.99.1.2 -j DROP 2>/dev/null
  sudo ip link del n1; sudo ip link del n2; sudo ip netns del t59; sleep 0.5; sudo userdel -r far; sudo rm -rf $d; } 
trap 'clean >/dev/null 2>&1' EXIT
unset TTB_PANE TTB_WS; export TTB_CONFIG_DIR=$d/conf SHELL=/bin/bash
O() { TTB_SOCKET=$d/o/s.sock timeout 20 $t "$@" 2>&1; }
N() { TTB_SOCKET=$d/n/s.sock timeout 60 $t "$@" 2>&1; }
ok() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else bad=1; echo "FAIL $1: wanted '$3' in:"; echo "$2" | grep -v '^ *$' | cut -c1-150 | tail -15; fi; }
sudo ip netns add t59
for i in 1 2; do sudo ip link add n$i type veth peer name f$i; sudo ip link set f$i netns t59; sudo ip addr add 10.99.$i.1/24 dev n$i; sudo ip link set n$i up; sudo ip -n t59 addr add 10.99.$i.2/24 dev f$i; sudo ip -n t59 link set f$i up; done; sudo ip -n t59 link set lo up
pw=pw$RANDOM$RANDOM; sudo useradd -m -s /bin/bash far; echo "far:$pw" | sudo chpasswd
ssh-keygen -qt ed25519 -N '' -f $d/key; ssh-keygen -qt ed25519 -N '' -f $d/hk
sudo install -d -o far -m 700 /home/far/.ssh; sudo install -o far -m 600 $d/key.pub /home/far/.ssh/authorized_keys; echo far-text | sudo -u far tee /home/far/notes.txt >/dev/null
printf "HostKey $d/hk\nPidFile $d/sshd.pid\nUsePAM yes\nPasswordAuthentication yes\nSubsystem sftp internal-sftp\n" > $d/sshd.conf
sudo mkdir -p /run/sshd; sudo ip netns exec t59 /usr/sbin/sshd -f $d/sshd.conf -E $d/sshd.log; sleep 0.5
opt="-o UserKnownHostsFile=$d/known -o StrictHostKeyChecking=accept-new"
for i in 1 2; do N machine add far$i far@10.99.$i.2 -- -i $d/key $opt >/dev/null; done
N machine add pwbox far@10.99.2.2 -- -o PubkeyAuthentication=no -o UserKnownHostsFile=$d/known -o StrictHostKeyChecking=accept-new >/dev/null
ok "machine install over real ssh" "$(N machine install far1)" "installed"
N -m far1 new --name test >/dev/null; ok "a workspace on the other machine" "$(N -m far1 ls)" test
fp=$(N -m far1 pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
ok "its hooks are asked for there" "$(N -m far1 hooks ls)" "HOOKS"; ok "and its skill" "$(N -m far1 skill show tasks)" "Handing over"
ok "doctor there" "$(N -m far1 doctor)" "agent hooks     unknown"
# password login through Search Everywhere, then the Files tab
O new $d >/dev/null; a=%$(O pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
O new $d >/dev/null; b=%$(O pane ls --all --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
python3 -I - $d/o/s.sock ${a#%} ${b#%} <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); s.settimeout(5)
for p in sys.argv[2:]: s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":30,"cols":140}}\n' % p.encode()); s.recv(4096)
P
N new $d --name home >/dev/null; O send $a "env -u TTB_PANE -u TTB_WS TTB_SOCKET=$d/n/s.sock $t attach home" --enter; sleep 1.5
O send $a --key C-b; O send $a ' '; sleep 0.6; O send $a pwbox; sleep 0.6; O send $a --key enter; for _ in $(seq 40); do sleep 0.2; O capture $a | grep -q "assword:" && break; done
ok "asks for the password in the tab" "$(O capture $a)" "assword:"
O send $a "$pw" --enter; kept() { for _ in $(seq 30); do sleep 0.1; O capture $a | grep -q 'Keep it in the' && { O send $a --key enter; break; }; done; }; kept
sleep 2; O send $a --key C-b; O send $a e; sleep 2
ok "the Files tab opens without asking again" "$(O capture $a)" "notes.txt"
O send $a --key down --key down; O send $a --key enter; sleep 1.5; ok "a far file opens" "$(O capture $a)" far-text
O send $a 'edited-'; O send $a --key C-s; sleep 1.5; ok "and is saved over there" "$(sudo cat /home/far/notes.txt)" edited-far-text
# ports: an ssh tab forwards what it is told, a remote workspace what its programs listen on
web() { curl -s -m 3 "http://localhost:$1/" | grep -c '<h1>Directory listing'; }
(cd $d && exec python3 -m http.server 8124 --bind 127.0.0.1 >/dev/null 2>&1) & here=$!
O send $b "env -u TTB_PANE -u TTB_WS HOME=$d TTB_SOCKET=$d/n/s.sock $t -m far1 attach test" --enter; sleep 1.5
ok "ls names who shows it" "$(N -m far1 ls)" "terminal on "
O send $b 'cd /usr; for p in 8123 8124; do python3 -m http.server $p --bind 127.0.0.1 >/dev/null 2>&1 & done' --enter
for _ in $(seq 40); do sleep 0.25; O capture $b | grep -q 'at http://localhost:18124' && break; done
ok "a port of the remote workspace is said to be here" "$(O capture $b)" "at http://localhost:"
ok "and is" "$(web 8123)" 1; ok "another number when it is taken here" "$(curl -s -m 3 localhost:18124/ | grep -c 'share/')" 1
F mkdir -p "/home/far/a b"; echo far-away | F tee "/home/far/a b/it's here" >/dev/null; O send $b 'cd; clear' --enter; sleep 0.6; O send $b --key C-b; O send $b e; sleep 1.5; O send $b d
for _ in $(seq 20); do sleep 0.2; [ -e "$d/Downloads/a b" ] && break; done; ok "a folder of a remote workspace is downloaded" "$(cat "$d/Downloads/a b/it's here" 2>&1; O capture $b)" far-away; O send $b --key escape
O send $a --key escape; sleep 0.4; O send $a --key C-b; O send $a i; sleep 1.5; ok "an ssh tab lists what listens there" "$(O capture $a)" 8123
O send $a +; sleep 0.4; O send $a 8200:8123; O send $a --key enter; sleep 1; ok "and forwards a port" "$(O capture $a)" "8123 → localhost:8200"; ok "that works" "$(web 8200)" 1
[ "$1" = files ] && { F pkill -f 'http.server 8123'; sleep 4; ok "a port that closed is let go of" "$(web 8123)" 0; }
# going there in the same window, with the password asked in a sheet
O send $a --key escape; O send $a --key C-b; O send $a ' '; sleep 0.5; O send $a 'New Workspace on pwbox'; sleep 0.5; O send $a --key enter; sleep 0.4; O send $a over --enter
for _ in $(seq 40); do sleep 0.2; O capture $a | grep -q "╭.*assword:" && break; done; ok "a sheet asks for the password" "$(O capture $a | grep ╭)" "assword:"
O send $a "$pw" --enter; kept; for _ in $(seq 40); do sleep 0.2; O capture $a | grep -q "pwbox:8124 is at\|over · pwbox" && break; done; O send $a --key enter; sleep 0.5; ok "and the workspace there shows" "$(O capture $a)" "over · pwbox"
O send $a 'whoami' --enter; sleep 1; ok "with a shell of that user" "$(O capture $a | grep -A1 whoami)" far
ok "a command without a terminal gives up" "$(N -m pwbox ls </dev/null)" "ermission denied"
ok "unless it may use the connection of a window" "$(for c in $d/n/ssh-*; do TTB_VIA=$c N -m pwbox ls </dev/null; done)" "over"
kill $here
[ "$1" = files ] && { ok "one password login for each connection" "$(sudo grep -cE 'Accepted (password|keyboard)' $d/sshd.log)" 2; exit $bad; }
# two clients of the other machine: a terminal on link 1, a window on link 2
export XDG_RUNTIME_DIR=$d/run WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
echo 'output HEADLESS-1 resolution 1000x640' > $d/cfg; sway -c $d/cfg >$d/sway.log 2>&1 & sway=$!
sleep 1.5; export WAYLAND_DISPLAY=$(ls $d/run | grep -m1 -E '^wayland-[0-9]+$')
TTB_SOCKET=$d/n/s.sock $t -m far2 window test >$d/win.log 2>&1 & win=$!; sleep 2.5
# It is in use in one of them at a time: the window has it now, until the terminal takes it back.
back() { for _ in $(seq 25); do O capture $b | grep -q 'Take Back' && break; sleep 0.2; done; }; back
ok "the window has the workspace, and the terminal says so" "$(O capture $b)" "Take Back"
O send $b --key enter; for _ in $(seq 25); do O capture $b | grep -q 'Take Back' || break; sleep 0.2; done; ok "the terminal takes it back" "$(O capture $b | grep -c 'Take Back')" 0
O send $b 'for i in $(seq 300); do echo tick-$i; sleep 1; done' --enter; sleep 2.5; ok "and shows the far shell" "$(O capture $b)" tick-2
sudo iptables -I OUTPUT -d 10.99.1.2 -j DROP; sudo iptables -I INPUT -s 10.99.1.2 -j DROP; sudo ip link set n2 down; t0=$SECONDS
for _ in $(seq 75); do O capture $b | grep -q 'Lost the' && break; sleep 1; done
ok "terminal, packets vanish: says it lost the connection (after $((SECONDS-t0)) s)" "$(O capture $b)" "Lost the connection"
O capture $b | grep -o 'Lost the.*'; ok "and keeps the screen" "$(O capture $b)" tick-
while [ $((SECONDS-t0)) -lt 62 ]; do sleep 1; done
grim $pics/lost.png; ok "window, link down: still open" "$(kill -0 $win 2>&1 && echo up; cat $d/win.log)" up
sudo iptables -D OUTPUT -d 10.99.1.2 -j DROP; sudo iptables -D INPUT -s 10.99.1.2 -j DROP; sudo ip link set n2 up; t0=$SECONDS
for _ in $(seq 32); do O capture $b | grep -q 'Connected again' && break; sleep 1; done
ok "terminal connects again by itself (after $((SECONDS-t0)) s)" "$(O capture $b)" "Connected again"
n=$(O capture $b | grep -o 'tick-[0-9]*' | tail -1 | cut -d- -f2); ok "the far command never stopped: tick $n" "$([ "${n:-0}" -gt 55 ] && echo yes)" yes
while [ $((SECONDS-t0)) -lt 18 ]; do sleep 1; done
ok "and its ports" "$(web 8123)" 1
ok "the terminal still has it" "$(O capture $b | grep -c 'Take Back')" 0
wtype -s 150 -k Return; back; ok "the window is back too, and takes it" "$(O capture $b)" "Take Back"
wtype -s 150 -M ctrl c -m ctrl; sleep 0.3; wtype -s 150 'clear; echo typed-in-window'; wtype -s 150 -k Return; sleep 1; grim $pics/back.png
ok "its keys reach the far shell" "$(N -m far1 capture %$fp)" "typed-in-window"
exit $bad
