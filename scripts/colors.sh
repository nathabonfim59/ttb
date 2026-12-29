#!/usr/bin/env bash
# What ttb does in terminals with all colors and in those without: the question, the notice and the fallback.
# Usage: scripts/colors.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; export SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" TTB_SOCKET="$dir/s.sock"
unset TTB_PANE TTB_WS COLORTERM TERM_PROGRAM TMUX
trap '"$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
mkdir "$dir/conf"; echo '{}' > "$dir/conf/config.json"
"$t" new /tmp >/dev/null
python3 -I - "$t" "$dir/conf/config.json" <<'P'
import fcntl, json, os, pty, re, select, struct, sys, termios, time
ttb, conf = sys.argv[1:]
bad = 0
def check(what, ok, seen=b""):
    global bad
    print(("ok   " if ok else "FAIL ") + what)
    if not ok: bad = 1; print(repr(seen[-1500:]))
ASKS = b"\x1bP$qm\x1b\\"
class Terminal:
    """One that answers the question as `says`, and what kind it is always."""
    def __init__(self, says, **env):
        self.out = b""; self.says = says; self.asked = 0
        self.pid, self.fd = pty.fork()
        if self.pid == 0:
            fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 120, 0, 0))
            os.execve(ttb, [ttb], {**os.environ, "TERM": "xterm-256color", **env})
        self.read(1.5)
    def read(self, seconds):
        until = time.time() + seconds; new = b""
        while time.time() < until:
            if not select.select([self.fd], [], [], 0.1)[0]: continue
            try: got = os.read(self.fd, 65536)
            except OSError: break
            new += got
            if ASKS in got:
                self.asked += 1
                # In two pieces, as over a slow line.
                os.write(self.fd, self.says + b"\x1b[?6"); time.sleep(0.05); os.write(self.fd, b"2;c")
        self.out += new
        return new
    def type(self, s, seconds=0.8): os.write(self.fd, s); return self.read(seconds)
    def click(self, word):
        # Where the word was drawn: the row that was written with it, and how far it is in it.
        at = max(m.start() for m in re.finditer(re.escape(word), self.out))
        start = [m for m in re.finditer(rb"\x1b\[(\d+);1H", self.out[:at])][-1]
        text = re.sub(rb"\x1b\[[0-9;:?]*[A-Za-z]", b"", self.out[start.end():at]).decode()
        row, col = int(start.group(1)), len(text) + 3
        return self.type(b"\x1b[<0;%d;%dM\x1b[<0;%d;%dm" % (col, row, col, row), 1.2)
    def leave(self):
        self.type(b"\x02d", 0.6); os.close(self.fd); os.waitpid(self.pid, 0)
YES, NO, NOTICE = b"\x1bP1$r0;48:2::1:2:3m\x1b\\", b"\x1bP1$r0;48;5;16m\x1b\\", b"may not show all colors"
EXACT = rb"\x1b\[[0-9;]*[34]8;2;"
PRINT = b"printf '\\033[38;2;255;0;0mRED\\033[0m\\n'\r"
a = Terminal(NO, COLORTERM="truecolor")
check("one that says it has all colors isn't asked", a.asked == 0 and NOTICE not in a.out, a.out)
new = a.type(b"printf '\\033]4;1;#123456;200;#654321\\007\\033[31mOWN\\033[38;5;200mTWO\\033[0m\\n'\r")
check("a program can set colors by their number", re.search(EXACT + rb"18;52;86", new) and re.search(EXACT + rb"101;67;33", new), new)
new = a.type(b"printf '\\033]104\\007'; clear\r"); new += a.type(b"printf '\\033[31mOWN\\033[0m\\n'\r")
check("and give them back", re.search(rb"\x1b\[[0-9;]*(31|38;5;1)m", new) and not re.search(EXACT + rb"18;52;86", new[-400:]), new)
import socket
s = socket.socket(socket.AF_UNIX); s.connect(os.environ["TTB_SOCKET"]); s.settimeout(5)
s.sendall(json.dumps({"id": 1, "method": "theme.show", "params": {"colors": ["0"] * 19, "shades": [str(0x120000 + n) for n in range(16, 256)]}}).encode() + b"\n"); s.recv(4096); s.close()
new = a.type(b"stty raw -echo; printf '\\033]4;100;?\\007'; dd bs=1 count=27 2>/dev/null | tr -d '\\033\\007'; stty sane; echo\r", 1.5)
check("one that asks hears the color of the theme", b"rgb:1212/0000/6464" in new, new)
a.leave()
b = Terminal(YES)
check("one that doesn't is asked, and believed", b.asked == 1 and NOTICE not in b.out, b.out)
b.type(PRINT); check("it gets the exact color", re.search(EXACT + rb"255;0;0", b.out), b.out)
b.type(b"\r" * 3, 2); check("it is asked only once", b.asked == 1, b.out)
check("no answer is typed into the shell", b"48:2" not in b.out and b"62;c" not in b.out, b.out)
b.leave()
c = Terminal(NO)
check("one without them gets a notice", c.asked == 1 and NOTICE in c.out, c.out)
new = c.type(PRINT); check("and all colors until that is answered", re.search(EXACT + rb"255;0;0", new), new)
new = c.click(b"Use Limited Colors")
check("limited ones are kept for this terminal", json.load(open(conf)).get("terminal_colors") == {"xterm-256color": "limited"}, new)
check("and the nearest color is sent from then on", b"38;5;196" in new and not re.search(EXACT, new), new)
c.leave()
d = Terminal(NO)
check("the next session neither asks nor tells", d.asked == 0 and NOTICE not in d.out and b"38;5;196" in d.out and not re.search(EXACT, d.out), d.out)
d.leave()
e = Terminal(NO, TERM="linux")
check("a console isn't asked, but told", e.asked == 0 and NOTICE in e.out, e.out)
e.click(b"Not Now"); e.leave()
check("not now keeps nothing", list(json.load(open(conf))["terminal_colors"]) == ["xterm-256color"])
sys.exit(bad)
P
exit $?
