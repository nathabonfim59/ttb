"""See steady.sh. The window, the proxy and the slow link are those of perf.py."""
import importlib.util, json, os, random, subprocess, sys, threading, time
spec = importlib.util.spec_from_file_location('perf', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'perf.py')); perf = importlib.util.module_from_spec(spec); spec.loader.exec_module(perf); perf.Proxy.hold = True

def shot(r):
    d = subprocess.run(['grim', '-t', 'ppm', '-'], env=r.env, capture_output=True, check=True).stdout
    head = d.split(b'\n', 3); w, h = map(int, head[1].split()); return w, h, head[3]
def differ(a, b):
    w, h, x = a; w2, h2, y = b
    if (w, h) != (w2, h2): return list(range(h))
    rows = [i for i in range(h) if x[i * w * 3:(i + 1) * w * 3] != y[i * w * 3:(i + 1) * w * 3]]
    # A line between panes can end one pixel further than in a new window (0.3.0 had this too). No letter is that small.
    if len(rows) <= 8 and sum(x[(i * w + c) * 3:(i * w + c) * 3 + 3] != y[(i * w + c) * 3:(i * w + c) * 3 + 3] for i in rows for c in range(w)) <= 8: return []
    return rows

def spots(a, b, rows):
    w = a[0]
    if a[:2] != b[:2]: return f'of {a[:2]} and {b[:2]}'
    c = [x for i in rows for x in range(w) if a[2][(i * w + x) * 3:(i * w + x) * 3 + 3] != b[2][(i * w + x) * 3:(i * w + x) * 3 + 3]]; return f'{min(c)} to {max(c)} ({len(c)} pixels)'

# Single rows here and there, some faster than pictures come back.
DOTS = '''import random, sys, time
r = random.Random(int(sys.argv[1]))
for i in range(60): sys.stdout.write(f"\\x1b7\\x1b[{r.randint(1, 12)};{r.randint(1, 30)}H{i:02}\\x1b8"); sys.stdout.flush(); time.sleep(r.choice([0, 0.004, 0.017, 0.035]))
'''

def go(name, ttb, far, seed):
    rnd = random.Random(seed); r = perf.Rig(ttb, far, size='1400x900'); said = []
    try:
        s = r.s; ws = str(r.ws); first = s.ask('ws.list')['workspaces'][0]['tabs'][0]['id']; b = s.ask('tab.new', ws=ws, cwd=r.repo); tabs = [first, b['tab']]; panes = [r.pane, b['pane']]
        s.ask('tab.select', tab=first); p = r.window()
        for step in range(20):
            what = rnd.choice(['lines', 'lines', 'colors', 'flood', 'tab', 'tab', 'split', 'clear', 'screen', 'size', 'pause']); x = rnd.choice(panes); said.append(f'{what} {x}')
            if what == 'lines': s.type(x, f'seq -f "row %g of {step}" {rnd.randint(1, 90)}\r')
            elif what == 'colors': s.type(x, f"for i in $(seq 1 {rnd.randint(3, 40)}); do printf '\\033[4%dm%s\\033[0m\\n' $((i % 8)) \"$i $RANDOM\"; done\r")
            elif what == 'flood': s.type(x, f'seq {rnd.randint(20000, 150000)}\r')
            elif what == 'tab': s.ask('tab.select', tab=rnd.choice(tabs))
            elif what == 'split' and len(panes) < 5: panes.append(s.ask('pane.split', pane=x, down=rnd.random() < 0.5)['pane'])
            elif what == 'clear': s.ask('pane.clear', pane=x)
            elif what == 'screen': s.type(x, "printf '\\033[?1049h\\033[2J\\033[5;5Hother screen'; sleep 0.3; printf '\\033[?1049l'\r")
            elif what == 'size': subprocess.run(['swaymsg', '-s', next(f'{r.dir}/{f}' for f in os.listdir(r.dir) if f.startswith('sway-ipc')), f'output HEADLESS-1 resolution {rnd.choice([1400, 1280, 1000])}x{rnd.choice([900, 720])}'], env=r.env, capture_output=True)
            time.sleep(rnd.choice([0, 0.01, 0.05, 0.3]))
        for x in panes: s.type(x, 'echo the end\r')
        # What is there after single rows changed is what is there once all was painted again.
        open(f'{r.dir}/dots.py', 'w').write(DOTS); right = lambda a: (a[0] - 220, a[1], b''.join(a[2][(i * a[0] + 220) * 3:(i + 1) * a[0] * 3] for i in range(a[1])))
        for turn in range(5):
            here = tabs[turn % 2]; s.ask('tab.select', tab=here); time.sleep(0.5)
            for x in panes: s.type(x, f'python3 -I {r.dir}/dots.py {rnd.randint(1, 999)}\r')
            time.sleep(1.8); r.quiet(p, 0.8); one = right(shot(r)); s.ask('tab.select', tab=tabs[1 - turn % 2]); time.sleep(0.5); s.ask('tab.select', tab=here); time.sleep(0.5); r.quiet(p, 0.8); two = right(shot(r)); rows = differ(one, two)
            if rows: print(f'FAIL {name}, seed {seed}, turn {turn + 1}: rows {rows[0]} to {rows[-1]} ({len(rows)}), columns {spots(one, two, rows)} are old after single rows changed', flush=True); return False
        print(f'ok   {name}, seed {seed}: no old rows after single ones changed, with {p.most_out} pictures out', flush=True)
        # A shell writes its prompt again when a window opens, which would take away digits that were put over it.
        for x in panes: s.type(x, 'clear; seq -f "%g is one of the last rows" 40\r')
        def each():
            out = []
            # Each tab once before, so that none has a dot for what nobody saw.
            for t in tabs: s.ask('tab.select', tab=t); time.sleep(0.6)
            for t in tabs: s.ask('tab.select', tab=t); time.sleep(2.5 if not far else 3.5); out.append(shot(r))
            return out
        r.quiet(p, 1.6); one = each()
        # The first is closed before the second opens, so that both have the whole screen and the workspace.
        os.kill(p.pid, 15); time.sleep(0.5)
        q = subprocess.Popen([ttb, 'window'], env={**r.env, **({'TTB_MACHINE': 'box'} if far else {})}, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); time.sleep(2 if not far else 4)
        two = each(); q.terminate(); q.wait(); good = True
        if p.most_out < 2 or p.checked < 50: print(f'FAIL {name}, seed {seed}: {p.checked} pictures, {p.most_out} out at once, so this proves nothing'); return False
        if p.wrong: print(f'FAIL {name}, seed {seed}: {len(p.wrong)} of {p.checked} pictures have old rows, the first is number {p.wrong[0][0]}, rows {p.wrong[0][1]} to {p.wrong[0][2]}'); return False
        print(f'ok   {name}, seed {seed}: none of {p.checked} pictures has an old row')
        for t, (x, y) in enumerate(zip(one, two)):
            rows = differ(x, y); good = good and not rows
            if rows:
                for i, (w, h, d) in enumerate((x, y)): open(f'/tmp/steady-{name}-{seed}-{i}.ppm', 'wb').write(b'P6\n%d %d\n255\n' % (w, h) + d)
            print(f'{"FAIL" if rows else "ok  "} {name}, seed {seed}, tab {t + 1}: ' + (f'rows {rows[0]} to {rows[-1]} ({len(rows)}), columns {spots(x, y, rows)} differ after: {", ".join(said)}' if rows else 'as in a new window'), flush=True)
        # A picture that is the same everywhere shows nothing: the check itself must be able to see a difference.
        if len(tabs) > 1 and not differ(one[0], one[1]): print(f'FAIL {name}, seed {seed}: both tabs look the same, so this proves nothing'); return False
        return good
    except Exception as e: print(f'FAIL {name}, seed {seed}: {type(e).__name__}: {e} after: {", ".join(said)}', flush=True); return False
    finally: r.close()

seed = int(sys.argv[2]) if len(sys.argv) > 2 else 1; good = []
jobs = [threading.Thread(target=lambda a=a: good.append(go(*a))) for a in [('near', os.path.realpath(sys.argv[1]), None, seed), ('far', os.path.realpath(sys.argv[1]), (0.04, 1.25e6), seed)]]
for j in jobs: j.start()
for j in jobs: j.join()
sys.exit(0 if len(good) == 2 and all(good) else 1)
