#!/usr/bin/env python3
"""How much work a window and its server do, and how soon a key is seen. Prints one line for each number.

A headless sway shows the window; between the two stands a proxy that counts frames and presses keys itself, so
that times are exact. Another machine is a stand-in `ssh` with a delay and a limited rate.

Usage: python3 -I scripts/perf.py bin/ttb [--only name,name] [--json out.json]
Compare: python3 -I scripts/perf.py --compare before.json after.json
Needs sway and wtype. Runs on its own sockets and leaves nothing behind."""
import array, base64, json, os, re, select, shlex, shutil, signal, socket, statistics, struct, subprocess, sys, tempfile, threading, time, random

NOISE = "import time,sys\nend=time.time()+float(sys.argv[1])\nn=0\nwhile time.time()<end:\n    n+=1; sys.stdout.write(sys.argv[2].replace('N',str(n)).encode().decode('unicode_escape')); sys.stdout.flush(); time.sleep(float(sys.argv[3]))\n"

RELAY = r'''
import os, select, subprocess, sys, time
# Carries bytes both ways with a delay, and at most so many of them a second towards us.
delay, rate = float(sys.argv[1]), float(sys.argv[2])
p = subprocess.Popen(sys.argv[3:], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
pairs = [[0, p.stdin.fileno(), [], 1e12, 0.0, False], [p.stdout.fileno(), 1, [], rate, 0.0, False]]
for q in pairs: os.set_blocking(q[1], False)
while True:
    now = time.time(); wait = 1.0; reads = []; writes = []
    for q in pairs:
        # A link holds about 256 KB; then whoever sends has to wait.
        if not q[5] and sum(len(b) for _, b in q[2]) < 262144: reads.append(q[0])
        if q[2]:
            if q[2][0][0] <= now: writes.append(q[1])
            else: wait = min(wait, q[2][0][0] - now)
        elif q[5]: p.kill(); sys.exit(0)
    r, w, _ = select.select(reads, writes, [], wait)
    now = time.time()
    for q in pairs:
        if q[0] in r:
            b = os.read(q[0], 16384)
            # What the window asks, with the time, for finding what it waits for.
            if q is pairs[0] and os.environ.get('PERF_ASKS'): open(os.environ['PERF_ASKS'], 'ab').write(b''.join(b'%.3f ' % now + l + b'\n' for l in b.split(b'\n') if l))
            if not b: q[5] = True
            else:
                q[4] = max(q[4], now) + len(b) / q[3]
                q[2].append((q[4] + delay, b))
        if q[1] in w:
            try: n = os.write(q[1], q[2][0][1])
            except BlockingIOError: n = 0
            except BrokenPipeError: p.kill(); sys.exit(0)
            t, b = q[2][0]
            if n == len(b): q[2].pop(0)
            else: q[2][0] = (t, b[n:])
'''

class Proxy(threading.Thread):
    """Stands between one window and the compositor. With `hold` pictures come back late and in any order, as from a
    compositor that shows them without a copy; sway gives each back at once."""
    hold = False
    def __init__(self, listen, to):
        super().__init__(daemon=True)
        self.s = socket.socket(socket.AF_UNIX); self.s.bind(listen); self.s.listen(1); self.to = to
        self.commits = []; self.damage = []; self.keyboard = 0; self.surface = 0; self.lock = threading.Lock(); self.client = None; self.serial = 90000
        self.kinds = {1: 'display'}; self.tails = {0: b'', 1: b''}; self.fresh = False; self.focus = False; self.held = []; self.rest = b''; self.most_out = 0; self.out = set(); self.fds = []; self.pools = {}; self.pics = {}; self.next = 0; self.last = None; self.named = []; self.wrong = []; self.checked = 0
    def run(self):
        self.client, _ = self.s.accept()
        up = socket.socket(socket.AF_UNIX); up.connect(self.to); self.up = up
        while True:
            self.give_back()
            for a in select.select([self.client, up], [], [], 0.01 if self.held else None)[0]:
                b = up if a is self.client else self.client
                try: data, anc, _, _ = a.recvmsg(65536, socket.CMSG_SPACE(28 * 4))
                except OSError: return
                if not data: self.client.close(); up.close(); return
                fds = array.array('i')
                for l, t, d in anc:
                    if t == socket.SCM_RIGHTS: fds.frombytes(d[:len(d) - len(d) % 4])
                if self.hold and a is self.client: self.fds += [os.dup(f) for f in fds]
                kept = self.look(0 if a is self.client else 1, data)
                if self.hold and a is up: data = kept
                if not data and not fds: continue
                if not data: data = b''
                with self.lock:
                    try:
                        at = b.sendmsg([data], [(socket.SOL_SOCKET, socket.SCM_RIGHTS, fds)] if fds else [])
                        if at < len(data): b.sendall(data[at:])
                    except OSError: return
                for f in fds: os.close(f)
    def give_back(self):
        now = time.perf_counter(); ready = [h for h in self.held if len(self.commits) >= h[1] or now >= h[2]]
        if ready:
            self.held = [h for h in self.held if h not in ready]
            for h in ready: self.out.discard(h[0])
            with self.lock: self.client.sendall(b''.join(struct.pack('<II', h[0], 8 << 16) for h in ready))
    def compare(self):
        "Rows of a picture that its commit doesn't name have to be those of the picture before."
        fd, w, h, line = self.pics[self.next]; now = os.pread(fd, h * line, 0); was = self.last; self.last = (w, h, now); self.checked += 1
        if was is None or was[:2] != (w, h): return
        new = set(y for _, y0, _, n in self.named for y in range(max(y0, 0), min(y0 + n, h)))
        bad = [y for y in range(h) if y not in new and now[y * line:(y + 1) * line] != was[2][y * line:(y + 1) * line]]
        if bad: self.wrong.append((len(self.commits), bad[0], bad[-1], len(bad)))
    def look(self, way, data):
        "Notes what goes by; answers with the whole messages of it, without those that are held."
        d = self.tails[way] + data; at = 0; now = time.perf_counter(); pass_on = b''
        while at + 8 <= len(d):
            obj, x = struct.unpack_from('<II', d, at); op, n = x & 0xffff, x >> 16
            if n < 8 or at + n > len(d): break
            body = d[at + 8:at + n]; whole = d[at:at + n]; at += n; kind = self.kinds.get(obj)
            if way == 0:
                if kind == 'display' and op == 1: self.kinds[struct.unpack('<I', body[:4])[0]] = 'registry'
                elif kind == 'registry' and op == 0:
                    l = struct.unpack_from('<I', body, 4)[0]; self.kinds[struct.unpack('<I', body[-4:])[0]] = body[8:8 + l - 1].decode()
                elif kind == 'wl_compositor' and op == 0 and not self.surface: self.surface = struct.unpack('<I', body[:4])[0]
                elif kind == 'wl_seat' and op == 1: self.keyboard = struct.unpack('<I', body[:4])[0]; self.kinds[self.keyboard] = 'keyboard'
                elif obj == self.surface and op == 1: self.fresh = True
                elif obj == self.surface and op == 9: self.damage.append(struct.unpack('<iiii', body))
                elif obj == self.surface and op == 6 and self.fresh: self.commits.append(now); self.fresh = False
            elif kind == 'keyboard' and op == 1: self.focus = True
            if way == 0 and self.hold:
                if kind == 'wl_shm' and op == 0: self.kinds[struct.unpack('<I', body[:4])[0]] = 'pool'; self.pools[struct.unpack('<I', body[:4])[0]] = self.fds.pop(0)
                elif kind == 'pool' and op == 0: b, _, w, h, line, _ = struct.unpack('<IiiiiI', body); self.kinds[b] = 'buffer'; self.pics[b] = (self.pools[obj], w, h, line)
                elif kind == 'buffer' and op == 0: self.held = [h for h in self.held if h[0] != obj]; self.out.discard(obj); self.kinds.pop(obj); os.close(self.pics.pop(obj)[0])
                elif obj == self.surface and op == 9: self.named.append(struct.unpack('<iiii', body))
                elif obj == self.surface and op == 6 and self.next: self.compare(); self.next = 0; self.named = []
                elif obj == self.surface and op == 1 and struct.unpack('<I', body[:4])[0]: self.next = struct.unpack('<I', body[:4])[0]; self.out.add(self.next); self.most_out = max(self.most_out, len(self.out))
            elif kind == 'buffer' and op == 0 and self.hold: self.held.append((obj, len(self.commits) + random.randint(1, 3), now + 0.15)); continue
            pass_on += whole
        self.tails[way] = d[at:]; return pass_on
    def key(self, code):
        ms = int(time.time() * 1000) & 0xffffffff; m = b''
        for state in (1, 0):
            self.serial += 1; m += struct.pack('<IIIIII', self.keyboard, 24 << 16 | 3, self.serial, ms, code, state)
        with self.lock: self.client.sendall(m)
        return time.perf_counter()

class Server:
    def __init__(self, path):
        self.s = socket.socket(socket.AF_UNIX); self.s.connect(path); self.f = self.s.makefile('rb'); self.n = 0
    def ask(self, method, **params):
        self.n += 1; self.s.sendall(json.dumps({'id': self.n, 'method': method, 'params': params}).encode() + b'\n')
        while True:
            line = self.f.readline()
            if not line: raise EOFError
            v = json.loads(line)
            if v.get('id') == self.n:
                if 'error' in v: raise RuntimeError(v['error'])
                return v['result']
    def type(self, pane, text): self.ask('pane.send', pane=pane, data=base64.b64encode(text.encode()).decode())

def proc(pid):
    io = dict(l.split(': ') for l in open(f'/proc/{pid}/io').read().splitlines())
    st = open(f'/proc/{pid}/stat').read().rsplit(')', 1)[1].split(); tick = os.sysconf('SC_CLK_TCK')
    return {'wrote': int(io['wchar']), 'read': int(io['rchar']), 'user': int(st[11]) / tick, 'sys': int(st[12]) / tick}

# A machine to use for the far ones instead of the stand-in for ssh: its name for ssh, and where ttb is on it. Delay is
# up to the link then, and what its server uses isn't measured.
HOST = None

class Rig:
    def __init__(self, ttb, far=None, size='2560x1440', link=None):
        self.t = ttb; self.dir = tempfile.mkdtemp(prefix='ttb-perf-'); os.chmod(self.dir, 0o700); d = self.dir; self.kids = []; self.far = far is not None
        for x in ('conf', 'bin', 'home', 'near', 'there'): os.mkdir(f'{d}/{x}', 0o700)
        open(f'{d}/conf/config.json', 'w').write('{"cursor_blink": false, "keep_window_size": false}'); open(f'{d}/home/.bashrc', 'w').write('PS1="> "\n')
        open(f'{d}/noise.py', 'w').write(NOISE); open(f'{d}/relay.py', 'w').write(RELAY)
        self.git_log = f'{d}/git.log'; real = shutil.which('git')
        open(f'{d}/bin/git', 'w').write(f'#!/bin/sh\necho "$@" >> {d}/git.log\nexec {real} "$@"\n')
        env = {k: v for k, v in os.environ.items() if not k.startswith(('TTB', 'WAYLAND', 'DISPLAY'))}
        env.update(HOME=f'{d}/home', XDG_RUNTIME_DIR=d, TTB_CONFIG_DIR=f'{d}/conf', SHELL='/bin/bash', TTB_SOCKET=f'{d}/near/s.sock', PATH=f'{d}/bin:{env["PATH"]}', TTB_UPDATE_URL='file:///nowhere', DBUS_SESSION_BUS_ADDRESS='unix:path=/nowhere',
            WLR_BACKENDS='headless', WLR_RENDERER='pixman', WLR_LIBINPUT_NO_DEVICES='1', GIT_AUTHOR_NAME='t', GIT_AUTHOR_EMAIL='t@localhost', GIT_COMMITTER_NAME='t', GIT_COMMITTER_EMAIL='t@localhost')
        self.env = env; self.sock = f'{d}/{"there" if self.far else "near"}/s.sock'
        if self.far:
            delay, rate = far
            open(f'{d}/bin/ssh', 'w').write(f'#!/bin/sh\necho x >> {d}/ssh.log\n[ "$1" = -G ] && exit 0\n[ "$1" = -S ] && exit 1\nfor last; do :; done\nexport TTB_SOCKET={self.sock} PATH={d}/tools:$PATH\nexec python3 -I {d}/relay.py {delay} {rate} sh -c "$last"\n')
            os.mkdir(f'{d}/tools'); os.symlink(ttb, f'{d}/tools/ttb')
            if HOST:
                self.there = f'/tmp/{os.path.basename(d)}'; self.sock = f'{d}/there.sock'; self.on = f'export TTB_SOCKET={self.there}/s.sock TTB_CONFIG_DIR={self.there}/conf TTB_UPDATE_URL=file:///nowhere SHELL=/bin/bash PATH={os.path.dirname(HOST[1])}:$PATH; '
                # Everything else that is given to ssh stays as ttb wrote it.
                open(f'{d}/bin/ssh', 'w').write(f'#!/bin/bash\necho x >> {d}/ssh.log\n[ "$1" = -G ] && exec /usr/bin/ssh "$@"\n[ "$1" = -S ] && exec /usr/bin/ssh "$@"\nn=$#; a=("$@"); w=()\nfor x in "${{a[@]:0:n-1}}"; do [ "$x" = -C ] && [ -n "$PERF_PLAIN" ] || w+=("$x"); done\nexec /usr/bin/ssh "${{w[@]}}" {shlex.quote(self.on)}"${{a[n-1]}}"\n')
        for x in os.listdir(f'{d}/bin'): os.chmod(f'{d}/bin/{x}', 0o755)
        open(f'{d}/cfg', 'w').write(f'output HEADLESS-1 resolution {size}\ndefault_border none\n')
        self.go(['sway', '-c', f'{d}/cfg']); self.way = self.until(lambda: next((x for x in os.listdir(d) if re.fullmatch(r'wayland-\d+', x)), None)); env['WAYLAND_DISPLAY'] = self.way
        self.go(['wtype', '-s', '3000000', 'abcdefghijklmnopqrstuvwxyz']); time.sleep(0.3)
        if self.far and HOST:
            self.repo = f'{self.there}/one'; self.run_there(f'umask 077; mkdir -p {self.there}/conf {self.repo}; cd {self.repo}; git init -q -b main .; seq 2000 > a.txt; git add -A; git -c user.name=t -c user.email=t@localhost commit -qm one; echo more >> a.txt; ttb new {self.repo} --name one >/dev/null')
            self.go(['/usr/bin/ssh', '-N', '-o', 'ExitOnForwardFailure=yes', '-L', f'{self.sock}:{self.there}/s.sock', HOST[0]]); self.until(lambda: os.path.exists(self.sock)); self.s = Server(self.sock); self.server = os.getpid()
        else:
            self.repo = self.make_repo('one'); self.ttb('new', self.repo, '--name', 'one'); self.s = Server(self.sock); self.server = self.s.ask('status')['pid']
        self.pane = self.s.ask('ws.list')['workspaces'][0]['tabs'][0]['active']; self.ws = self.s.ask('ws.list')['workspaces'][0]['id']
    def run_there(self, what): return subprocess.run(['/usr/bin/ssh', HOST[0], self.on + what], capture_output=True, text=True, timeout=60).stdout
    def make_repo(self, name):
        r = f'{self.dir}/{name}'; os.mkdir(r); g = lambda *a: subprocess.run([shutil.which('git'), *a], cwd=r, env=self.env, check=True, stdout=subprocess.DEVNULL)
        g('init', '-q', '-b', 'main', '.'); open(f'{r}/a.txt', 'w').write('x\n' * 2000); g('add', '-A'); g('commit', '-qm', 'one'); open(f'{r}/a.txt', 'a').write('more\n'); return r
    def go(self, argv, **more):
        p = subprocess.Popen(argv, env={**self.env, **more}, cwd=self.dir, stdout=open(f'{self.dir}/log', 'ab'), stderr=subprocess.STDOUT); self.kids.append(p); return p
    def until(self, f, secs=20):
        end = time.time() + secs
        while time.time() < end:
            x = f()
            if x: return x
            time.sleep(0.005)
        raise TimeoutError(open(f'{self.dir}/log').read()[-2000:])
    def ttb(self, *a): return subprocess.run([self.t, *a], env={**self.env, 'TTB_SOCKET': self.sock}, cwd=self.dir, capture_output=True, text=True, timeout=30).stdout
    def window(self, *args):
        n = sum(1 for x in os.listdir(self.dir) if x.startswith('proxy')); p = Proxy(f'{self.dir}/proxy{n}', f'{self.dir}/{self.way}'); p.start(); t0 = time.perf_counter()
        w = self.go([self.t, 'window', *args], WAYLAND_DISPLAY=f'{self.dir}/proxy{n}', **({'TTB_MACHINE': 'box'} if self.far else {}))
        self.until(lambda: p.commits, 40); p.took = p.commits[0] - t0; self.quiet(p); p.pid = w.pid; return p
    def quiet(self, p, still=0.7, most=40):
        end = time.time() + most
        while time.time() < end:
            n = len(p.commits); time.sleep(still)
            if len(p.commits) == n: return
    def noise(self, pane, secs, text, gap): self.s.type(pane, f'clear; python3 -I {self.dir}/noise.py {secs} {shlex.quote(text)} {gap}\r')
    def measure(self, p, secs):
        a, f, q = proc(p.pid), len(p.commits), proc(self.server); time.sleep(secs); b, r = proc(p.pid), proc(self.server)
        return {'MB written/s': (b['wrote'] - a['wrote']) / secs / 1e6, 'KB read/s': (b['read'] - a['read']) / secs / 1e3, 'window CPU %': (b['user'] + b['sys'] - a['user'] - a['sys']) / secs * 100, 'server CPU %': (r['user'] + r['sys'] - q['user'] - q['sys']) / secs * 100, 'frames/s': (len(p.commits) - f) / secs}
    def keys(self, p, n=40, gap=0.11):
        took = []
        for i in range(n):
            t = p.key(1 + i % 20); end = t + 5
            while time.perf_counter() < end and p.commits[-1] <= t: time.sleep(0.0003)
            took.append((next((c for c in list(p.commits) if c > t), end) - t) * 1000); time.sleep(gap + (i % 7) * 0.013)
        took.sort(); return {'key ms, median': statistics.median(took), 'key ms, 95 %': took[int(n * 0.95) - 1], 'key ms, worst': took[-1]}
    def gits(self): return len(open(self.git_log).read().splitlines()) if os.path.exists(self.git_log) else 0
    def close(self):
        try: self.s.ask('stop')
        except Exception: pass
        for p in reversed(self.kids): p.kill()
        for p in self.kids: p.wait()
        if self.far and HOST: self.run_there(f'rm -rf {self.there}')
        time.sleep(0.2); shutil.rmtree(self.dir, ignore_errors=True)

SPIN = r'\r working N '
def calm(t):
    r = Rig(t); p = r.window(); out = {'start ms': p.took * 1000, **r.measure(p, 4)}; r.close(); return out
def spinner(t):
    "One line of a 2560x1440 window changes 30 times a second, as while an agent works."
    r = Rig(t); p = r.window(); r.noise(r.pane, 7, SPIN, 0.033); time.sleep(1); out = r.measure(p, 5); r.close(); return out
def typing(t):
    r = Rig(t); p = r.window(); r.s.type(r.pane, 'clear; cat\r'); r.quiet(p); out = r.keys(p); r.close(); return out
def scrolling(t):
    "Every row changes, 60 times a second."
    r = Rig(t); p = r.window(); r.noise(r.pane, 7, r'\r\nline N ' + 'word ' * 20, 0.016); time.sleep(1); out = r.measure(p, 5); r.close(); return out
def flood(t):
    r = Rig(t); p = r.window(); r.s.type(r.pane, 'clear; time seq 1 2000000; echo do""ne\r'); t0 = time.perf_counter(); a, q, n = proc(p.pid), proc(r.server), len(p.commits)
    r.until(lambda: 'done' in r.s.ask('pane.capture', pane=r.pane)['text'][-400:] or time.sleep(0.05), 120); done = time.perf_counter() - t0; r.quiet(p, 0.5, 120)
    seen = p.commits[-1] - t0; b, z = proc(p.pid), proc(r.server); all = [c for c in p.commits[n:]]; gaps = [y - x for x, y in zip(all, all[1:])]
    out = {'program done s': done, 'all seen s': seen, 'longest without a frame ms': max(gaps) * 1000, 'frames': len(all), 'window CPU s': b['user'] + b['sys'] - a['user'] - a['sys'], 'server CPU s': z['user'] + z['sys'] - q['user'] - q['sys']}; r.close(); return out
def stop_flood(t, far=None):
    "Ctrl-C while `yes` runs: until nothing moves any more."
    r = Rig(t, far); p = r.window(); r.s.type(r.pane, 'clear; yes "$(seq -s \' \' 30)"\r'); time.sleep(4); n = len(p.commits); time.sleep(2); f = (len(p.commits) - n) / 2; rss = int(re.search(r'VmRSS:\s+(\d+)', open(f'/proc/{r.server}/status').read())[1]) / 1024
    t0 = time.perf_counter(); r.s.type(r.pane, '\x03'); r.quiet(p, 1.5, 90); alive = 'yes' if os.path.exists(f'/proc/{p.pid}') and p.client.fileno() >= 0 else 'no'
    out = {'frames/s': f, 'still moving after ms': max(p.commits[-1] - t0, 0) * 1000, 'server MB': rss}; r.close(); return out
def hidden_tab(t):
    "Another tab of the same workspace prints without end."
    r = Rig(t); x = r.s.ask('tab.new', ws=str(r.ws), cwd=r.repo); r.s.ask('tab.select', tab=r.s.ask('ws.list')['workspaces'][0]['tabs'][0]['id']); p = r.window(); r.s.type(x['pane'], 'yes "$(seq -s \' \' 30)"\r'); time.sleep(1); out = r.measure(p, 5); r.s.type(r.pane, 'clear; cat\r'); time.sleep(0.5); out.update(r.keys(p, 20)); r.close(); return out
def other_titles(t, far=None):
    "A program in another workspace changes its title ten times a second; twelve tabs here are in folders of git."
    r = Rig(t, far)
    for i in range(11): r.s.ask('tab.new', ws=str(r.ws), cwd=r.make_repo(f'r{i}'))
    r.s.ask('tab.select', tab=r.s.ask('ws.list')['workspaces'][0]['tabs'][0]['id']); o = r.s.ask('ws.new', name='two', cwd=r.repo); p = r.window(); r.s.type(r.pane, 'clear; cat\r'); r.quiet(p)
    r.noise(o['pane'], 25, r'\x1b]0;title N\x07', 0.1); time.sleep(1); g = r.gits(); out = r.measure(p, 5); out['git runs/s'] = (r.gits() - g) / 5; out.update(r.keys(p)); r.close(); return out
def own_titles(t, far=None):
    "The same in the workspace that is shown."
    r = Rig(t, far); x = [r.s.ask('tab.new', ws=str(r.ws), cwd=r.make_repo(f'r{i}')) for i in range(11)]
    r.s.ask('tab.select', tab=r.s.ask('ws.list')['workspaces'][0]['tabs'][0]['id']); p = r.window(); r.s.type(r.pane, 'clear; cat\r'); r.quiet(p)
    r.noise(x[3]['pane'], 25, r'\x1b]0;title N\x07', 0.1); time.sleep(1); g = r.gits(); out = r.measure(p, 5); out['git runs/s'] = (r.gits() - g) / 5; out.update(r.keys(p)); r.close(); return out
def layouts(t, far=None):
    "Another workspace is renamed twice a second while this one shows a pane with a full scrollback."
    r = Rig(t, far); r.s.type(r.pane, 'clear; seq -f "%g some words to fill the line with, so that it is not short" 12000; cat\r'); time.sleep(1.5); r.s.ask('ws.new', name='two', cwd=r.repo); p = r.window(); stop = []
    def rename():
        s = Server(r.sock); i = 0
        while not stop: i += 1; s.ask('ws.rename', ws='two' if i == 1 else f'two{i - 1}', name=f'two{i}'); time.sleep(0.5)
    h = threading.Thread(target=rename); h.start(); time.sleep(1); out = r.measure(p, 5); out.update(r.keys(p)); stop.append(1); h.join(); r.close(); return out
def switch(t, far=None):
    "Going from one tab to another and back, each with a full scrollback: until it is on screen."
    r = Rig(t, far); a = r.s.ask('ws.list')['workspaces'][0]['tabs'][0]; b = r.s.ask('tab.new', ws=str(r.ws), cwd=r.repo)
    for x in (r.pane, b['pane']): r.s.type(x, 'clear; seq -f "%g some words to fill the line with, so that it is not short" 12000\r')
    time.sleep(2); p = r.window(); took = []
    for i in range(12):
        r.s.ask('tab.select', tab=a['id'] if i % 2 == 0 else b['tab']); t0 = time.perf_counter(); n = len(p.commits); r.until(lambda: len(p.commits) > n, 30); r.quiet(p, 0.4); took.append((p.commits[-1] - t0) * 1000)
    out = {'on screen ms, median': statistics.median(took), 'on screen ms, worst': max(took)}; r.close(); return out
def windows(t):
    "Twelve windows on one server, in all of which a line changes 30 times a second."
    r = Rig(t, size='1920x1080'); ps = [r.window()]; panes = [r.pane]
    for i in range(11): panes.append(r.s.ask('ws.new', name=f'w{i}', cwd=r.repo)['pane']); ps.append(r.window(f'w{i}'))
    for x in panes: r.noise(x, 12, SPIN, 0.033)
    time.sleep(2); a = [proc(p.pid) for p in ps]; q = proc(r.server); time.sleep(5); b = [proc(p.pid) for p in ps]; z = proc(r.server); s = lambda k: sum(y[k] - x[k] for x, y in zip(a, b)) / 5
    out = {'MB written/s': s('wrote') / 1e6, 'windows CPU %': (s('user') + s('sys')) * 100, 'server CPU %': (z['user'] + z['sys'] - q['user'] - q['sys']) * 20}; r.close(); return out
def many_panes(t):
    "Thirty panes with 10000 rows of scrollback and nobody looking."
    r = Rig(t); xs = [r.s.ask('tab.new', ws=str(r.ws), cwd=r.repo)['pane'] for _ in range(29)]
    for x in xs: r.s.type(x, 'clear; seq -f "%g some words to fill the line with, so that it is not short" 12000\r')
    time.sleep(6); q = proc(r.server); time.sleep(5); z = proc(r.server); rss = int(re.search(r'VmRSS:\s+(\d+)', open(f'/proc/{r.server}/status').read())[1]) / 1024
    t0 = time.perf_counter(); r.s.ask('ws.view', ws=str(r.ws)); v = time.perf_counter() - t0; out = {'server CPU %, at rest': (z['user'] + z['sys'] - q['user'] - q['sys']) * 20, 'server MB': rss, 'ws.view ms': v * 1000}; r.close(); return out

def machines(t):
    "Twenty saved machines, each a second and a half away, and the switcher opened twice, 12 s apart."
    r = Rig(t); d = r.dir; open(f'{d}/bin/ssh', 'w').write(f'#!/bin/bash\n[ "$1" = -G ] && exit 0\n[ "$1" = -S ] && exit 1\necho "+ $(date +%s.%N)" >> {d}/ssh.log; sleep 1.5; echo "- $(date +%s.%N)" >> {d}/ssh.log\ncase "${{@: -1}}" in *"ls --json"*) echo \'[{{"id":"1","name":"there"}}]\';; esac\n'); os.chmod(f'{d}/bin/ssh', 0o755)
    r.ttb('machine', 'add', 'm0', 'me@m0'); f = next(os.path.join(a, x) for a, _, b in os.walk(d) for x in b if x.endswith('.json') and 'me@m0' in open(os.path.join(a, x)).read()); v = json.load(open(f)); at = v if isinstance(v, list) else next(x for x in v.values() if isinstance(x, list) and x)
    # Only those where a workspace was opened once are asked.
    one = at.pop(); at += [{**one, 'name': f'm{i}', 'host': f'me@m{i}', 'workspaces': True} for i in range(20)]; json.dump(v, open(f, 'w'))
    r.s.ask('pane.resize', pane=r.pane, rows=40, cols=130); r.s.ask('ws.new', name='shown', cwd=r.repo); r.s.type(r.pane, f'clear; env -u TTB_PANE -u TTB_WS {t} attach shown\r'); time.sleep(1.5); t0 = time.time()
    r.s.type(r.pane, '\x02'); r.s.type(r.pane, ' '); time.sleep(12); r.s.type(r.pane, '\x1b'); time.sleep(0.6); r.s.type(r.pane, '\x02'); r.s.type(r.pane, ' '); time.sleep(5)
    log = [l.split() for l in open(f'{d}/ssh.log')]; n = most = 0
    for k, _ in sorted(log, key=lambda x: float(x[1])): n += 1 if k == '+' else -1; most = max(most, n)
    first = [float(x) - t0 for k, x in log if k == '-' and float(x) - t0 < 12]; out = {'ssh started': sum(k == '+' for k, _ in log), 'ssh at once': most, 'all answered s': max(first)}; r.close(); return out

FAR = (0.04, 1.25e6)  # 80 ms there and back, 10 Mbit/s
def far_start(t): r = Rig(t, FAR); r.s.type(r.pane, 'clear; seq -f "%g some words to fill the line with, so that it is not short" 12000\r'); time.sleep(1.5); p = r.window(); out = {'start ms': p.took * 1000}; r.close(); return out
def far_typing(t): r = Rig(t, FAR); p = r.window(); r.s.type(r.pane, 'clear; cat\r'); r.quiet(p); out = r.keys(p); r.close(); return out
def far_document(t):
    "Typing while a file of the other machine is open, which is looked at every second."
    r = Rig(t, FAR); r.s.ask('pane.resize', pane=r.pane, rows=40, cols=130); d = r.dir; near = lambda *a: subprocess.run([t, *a], env={**r.env, 'TTB_SOCKET': f'{d}/near/s.sock'}, cwd=d, capture_output=True, text=True, timeout=30).stdout
    near('new', r.repo, '--name', 'outer'); n = Server(f'{d}/near/s.sock'); o = n.ask('ws.list')['workspaces'][0]['tabs'][0]['active']; n.ask('pane.resize', pane=o, rows=40, cols=160)
    n.type(o, f'clear; env -u TTB_PANE -u TTB_WS TTB_MACHINE=box {t} attach one\r'); time.sleep(3); see = lambda: n.ask('pane.capture', pane=o)['text']
    for k in ('\x02', ' '): n.type(o, k)
    time.sleep(1)
    for k in ('go to file', '\r', 'a.txt', '\r'): n.type(o, k); time.sleep(1.5)
    if ' 1:1 ' not in see(): raise RuntimeError('the file is not open: ' + see()[:1500])
    took = []
    # Down and up move the line and column in the status bar, all on this side: only waiting can hold them up.
    for i in range(60):
        was = see(); t0 = time.perf_counter(); n.type(o, '\x1b[B' if i % 2 == 0 else '\x1b[A')
        while see() == was and time.perf_counter() < t0 + 3: time.sleep(0.002)
        took.append((time.perf_counter() - t0) * 1000); time.sleep(0.07 + (i % 7) * 0.013)
    took.sort(); out = {'key ms, median': statistics.median(took), 'key ms, 95 %': took[56], 'key ms, worst': took[-1]}
    try: n.ask('stop')
    except Exception: pass
    r.close(); return out
def far_beside(t):
    "Typing in one pane while the one above it prints without end."
    r = Rig(t, FAR); r.s.ask('pane.resize', pane=r.pane, rows=40, cols=130); d = r.dir; near = lambda *a: subprocess.run([t, *a], env={**r.env, 'TTB_SOCKET': f'{d}/near/s.sock'}, cwd=d, capture_output=True, text=True, timeout=30).stdout
    near('new', r.repo, '--name', 'outer'); n = Server(f'{d}/near/s.sock'); o = n.ask('ws.list')['workspaces'][0]['tabs'][0]['active']; n.ask('pane.resize', pane=o, rows=40, cols=160); b = r.s.ask('pane.split', pane=r.pane, down=True)['pane']
    n.type(o, f'clear; env -u TTB_PANE -u TTB_WS TTB_MACHINE=box {t} attach one\r'); time.sleep(3); r.s.type(b, 'clear; cat\r'); r.s.type(r.pane, 'clear; yes "$(seq -s \' \' 30)"\r'); r.s.ask('pane.focus', pane=b); time.sleep(4); took = []
    for i in range(30):
        t0 = time.perf_counter(); n.type(o, 'Q')
        while 'Q' * (i + 1) not in n.ask('pane.capture', pane=o)['text'] and time.perf_counter() < t0 + 4: time.sleep(0.003)
        took.append((time.perf_counter() - t0) * 1000); time.sleep(0.05)
    took.sort(); out = {'key ms, median': statistics.median(took), 'key ms, 95 %': took[28], 'key ms, worst': took[-1]}
    try: n.ask('stop')
    except Exception: pass
    r.close(); return out
def far_wheel(t):
    "The wheel turned for two seconds, 60 steps a second, over a full-screen program that asks for the mouse: until it had all of them."
    r = Rig(t, FAR); r.s.ask('pane.resize', pane=r.pane, rows=40, cols=130); d = r.dir; near = lambda *a: subprocess.run([t, *a], env={**r.env, 'TTB_SOCKET': f'{d}/near/s.sock'}, cwd=d, capture_output=True, text=True, timeout=30).stdout
    near('new', r.repo, '--name', 'outer'); n = Server(f'{d}/near/s.sock'); o = n.ask('ws.list')['workspaces'][0]['tabs'][0]['active']; n.ask('pane.resize', pane=o, rows=40, cols=160)
    open(f'{d}/turns.py', 'w').write("import os,tty\ntty.setraw(0); os.write(1,b'\\x1b[?1049h\\x1b[?1000h\\x1b[?1006hturns=0;'); b=b''\nwhile True:\n    x=os.read(0,65536)\n    if not x: break\n    b+=x; os.write(1,b'\\x1b[Hturns=%d;' % b.count(b'\\x1b[<64;'))\n")
    n.type(o, f'clear; env -u TTB_PANE -u TTB_WS TTB_MACHINE=box {t} attach one\r'); time.sleep(3); r.s.type(r.pane, f'clear; python3 -I {d}/turns.py\r')
    turns = lambda: int((re.findall(r'turns=(\d+);', n.ask('pane.capture', pane=o)['text']) or [-1])[-1]); r.until(lambda: turns() == 0); t0 = time.perf_counter()
    for i in range(120):
        time.sleep(max(t0 + i / 60 - time.perf_counter(), 0)); n.type(o, '\x1b[<64;80;20M')
    # A step is three rows, and a report for each.
    end = time.perf_counter(); r.until(lambda: turns() >= 360, 40); out = {'goes on after ms': (time.perf_counter() - end) * 1000, 'turns': turns()}
    try: n.ask('stop')
    except Exception: pass
    r.close(); return out
def far_titles(t): return other_titles(t, FAR)
def far_own_titles(t): return own_titles(t, FAR)
def far_layouts(t): return layouts(t, FAR)
def far_switch(t): return switch(t, FAR)
def far_stop_flood(t): return stop_flood(t, FAR)

ALL = [calm, spinner, typing, scrolling, flood, stop_flood, hidden_tab, other_titles, own_titles, layouts, switch, windows, many_panes, machines, far_start, far_typing, far_beside, far_wheel, far_document, far_titles, far_own_titles, far_layouts, far_switch, far_stop_flood]
if __name__ == '__main__':
    a = sys.argv[1:]
    if a[0] == '--compare':
        x, y = (json.load(open(f)) for f in a[1:3])
        for k in x:
            for n in x[k]:
                if n in y.get(k, {}):
                    o, w = x[k][n], y[k][n]; print(f'{k:16} {n:28} {o:10.1f} {w:10.1f}   {"" if min(o, w) <= 0 else f"{o / w:.1f} x"}')
        sys.exit(0)
    if '--host' in a: i = a.index('--host'); HOST = a[i + 1:i + 3]
    only = a[a.index('--only') + 1].split(',') if '--only' in a else []; out = {}
    for f in ALL:
        if only and f.__name__ not in only: continue
        try: out[f.__name__] = f(os.path.realpath(a[0]))
        except Exception as e: out[f.__name__] = {}; print(f'{f.__name__:16} FAILED {type(e).__name__}: {e}', flush=True); continue
        if HOST: out[f.__name__] = {k: v for k, v in out[f.__name__].items() if not k.startswith(('server', 'git'))}
        for k, v in out[f.__name__].items(): print(f'{f.__name__:16} {k:28} {v:10.1f}', flush=True)
    if '--json' in a: json.dump(out, open(a[a.index('--json') + 1], 'w'), indent=1)
