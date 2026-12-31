#!/usr/bin/env bash
# The pictures of forwarded ports for the manual, with a real sshd: "devbox" is a user in a network and under a host name
# of its own. Adds that user and network with sudo and removes them again, so it is for a throwaway machine only:
#   THROWAWAY=1 scripts/port-pictures.sh bin/ttb PICTURES-FOLDER [dark|light]...
# looks.sh plays the second half of this file, in its made-up projects.
if [ -z "${pics:-}" ]; then
    set -uo pipefail
    [ "${THROWAWAY:-}" = 1 ] || { echo "this changes users and networking; set THROWAWAY=1 on a machine you can lose"; exit 2; }
    id sam >/dev/null 2>&1 && { echo "there is a user called sam already"; exit 2; }
    t=$(realpath "$1"); to=$2; shift 2; here=$(realpath "$(dirname "$0")"); far=$(mktemp -d); export far
    clean() { [ -s "$far/sshd.pid" ] && sudo kill "$(sudo cat "$far/sshd.pid")"; sudo pkill -u sam; sudo ip link del ports1; sudo ip netns del ports; sleep 0.5; sudo userdel -r sam; sudo rm -rf "$far"; }
    trap 'clean >/dev/null 2>&1' EXIT
    sudo ip netns add ports; sudo ip link add ports1 type veth peer name ports2; sudo ip link set ports2 netns ports
    sudo ip addr add 10.99.7.1/24 dev ports1; sudo ip link set ports1 up; sudo ip -n ports addr add 10.99.7.2/24 dev ports2; sudo ip -n ports link set ports2 up; sudo ip -n ports link set lo up
    sudo useradd -m -s /bin/bash -p '*' sam; ssh-keygen -qt ed25519 -N '' -f "$far/key"; ssh-keygen -qt ed25519 -N '' -f "$far/hk"
    sudo install -d -o sam -m 700 /home/sam/.ssh; sudo install -o sam -m 600 "$far/key.pub" /home/sam/.ssh/authorized_keys; sudo -u sam mkdir /home/sam/storefront; sudo -u sam touch /home/sam/.hushlogin
    printf 'PS1="\\[\\e[32m\\]\\u@\\h\\[\\e[0m\\]:\\[\\e[34m\\]\\w\\[\\e[0m\\]\\$ "\n' | sudo -u sam tee /home/sam/.bashrc /home/sam/.bash_profile >/dev/null
    sudo -u sam tee /home/sam/storefront/shop.py >/dev/null <<'P'
import http.server
class Shop(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200); self.end_headers(); self.wfile.write(b"Storefront")
        print(f"  GET  {self.path:<16} 200", flush=True)
    def log_message(self, *a): pass
print("Shop on http://localhost:3000\n", flush=True)
http.server.ThreadingHTTPServer(("127.0.0.1", 3000), Shop).serve_forever()
P
    printf 'HostKey %s\nPidFile %s\nPasswordAuthentication no\nPrintMotd no\nPrintLastLog no\nSubsystem sftp internal-sftp\n' "$far/hk" "$far/sshd.pid" > "$far/sshd.conf"
    sudo mkdir -p /run/sshd; chmod 755 "$far"; sudo ip netns exec ports unshare -u sh -c "hostname devbox; exec /usr/sbin/sshd -f $far/sshd.conf -E $far/sshd.log"; sleep 0.5
    for theme in "${@:-dark}"; do Z=2 SCENE=port-pictures.sh "$here/looks.sh" "$t" "$to" "$theme" 1960x1500; sudo pkill -u sam; sleep 0.5; sudo rm -rf /home/sam/.local /home/sam/.cache /home/sam/.config; done
    exit
fi
"$t" machine rm build >/dev/null; "$t" machine add devbox sam@devbox -- -o HostName=10.99.7.2 -i "$far/key" -o UserKnownHostsFile="$far/known" -o StrictHostKeyChecking=accept-new >/dev/null
"$t" machine install devbox 2>&1 | tail -1; "$t" -m devbox new /home/sam/storefront --name storefront >/dev/null; "$t" -m devbox tab rename 1 "Web server" >/dev/null 2>&1
# A workspace over there: what listens is here as well.
# The list of what is over there comes when it comes.
there() { "$t" -m devbox ls | grep -q window; }
for wait in 2 4 6 8; do k ctrl+shift+o; w '@devbox storefront'; sleep $wait; k Return; for _ in 1 2 3 4 5 6 7 8; do there && break 2; sleep 0.4; done; k Escape; k Escape; done
there || { echo "FAIL the window isn't on devbox"; shot lost; exit 1; }
w 'clear'; k Return
m() { "$t" machine ports "$@" >/dev/null; }
m devbox add R 11434 --note Ollama; m devbox add 5432:db:5432 --note Database; m --every add R 9222 --note Browser
sleep 1; k ctrl+shift+e; sleep 0.6; at $((W - 21)) 26 1; sleep 0.6; at 400 $((H - 90)) 1
w 'python3 shop.py'; k Return; sleep 4.5; for p in / /cart /products; do /usr/bin/curl -s -m 3 "http://localhost:3000$p" >/dev/null || echo "FAIL the forward of 3000"; done; sleep 0.6; shot port-there
# A forward is kept with a right click; then the machine in the settings, its ports and the form of one.
at $((W - 200)) 371 3; sleep 0.8; shot port-menu; k Escape
python3 -I -m http.server 8025 --bind 127.0.0.1 >/dev/null 2>&1 & held=$!; sleep 0.5; m devbox add 8025 --note Mail; sleep 1.5
find 'ssh machines'; sleep 0.8; shot machines; k Return; sleep 0.8; at 3 3; shot machine; k Down; k Down; k Return; sleep 0.6; w '9229'; k Tab; k Tab; w 'Debugger'; shot machine-port; k Escape; k Escape
k Down; k Return; sleep 0.6; shot machine-every; k Escape; k Escape
# The page with the mouse: a switch, both buttons of the header and the way back.
state() { "$t" machine ports devbox | grep ':11434' | cut -f3; }
find 'ssh machines'; k Return; at 881 215 1; sleep 0.8; [ "$(state)" = off ] || echo "FAIL a click on the switch"; at 881 215 1; sleep 1.5; [ "$(state)" = open ] || echo "FAIL and another one: $(state)"
at 789 110 1; shot machine-edit; k Escape; at 861 110 1; shot machine-more; k Escape; at 345 111 1; shot machine-back; k Escape
k ctrl+comma; w '11434'; shot machine-found; k Escape; k Escape; kill $held
# An ssh tab: it lists what listens there, and one is forwarded.
k ctrl+c; k ctrl+shift+o; w 'shop'; sleep 1; k Return; sleep 2; sudo pkill -u sam; sleep 0.5
sudo ip netns exec ports sudo -u sam sh -c 'cd /home/sam/storefront; python3 shop.py >/dev/null 2>&1 & for p in 5432 8025; do python3 -m http.server $p --bind 127.0.0.1 >/dev/null 2>&1 & done'
sleep 0.5; find 'devbox'; sleep 2.5; w 'cd storefront'; k Return; w 'clear; ls'; k Return; sleep 0.5; sleep 2.5
at $((W - 330)) 495 1; sleep 1.5; k plus; sleep 0.6; w '15432'; k Tab; w '5432'; k Tab; w 'database'; sleep 0.4; shot port-form; k Return; sleep 1.5; shot port-ssh
/usr/bin/curl -s -m 3 http://localhost:15432/ | grep -q shop.py || echo "FAIL the forward to 5432"; /usr/bin/curl -s -m 3 http://localhost:3000/ | grep -q Storefront || echo "FAIL the forward to 3000"
echo "$(ls "$pics" | grep -c "^$theme-") pictures"
