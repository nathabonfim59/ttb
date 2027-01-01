"""The page for the phone in Safari of a simulated iPhone, through macOS' safaridriver: python3 iphone.py URL PICTURES-FOLDER DEVICE
URL has the code in it, as `ttb phone` prints it. `sudo safaridriver --enable` comes first, once."""
import base64, json, subprocess, sys, time, urllib.error, urllib.request

url, out = sys.argv[1], sys.argv[2]
PORT, bad, lost = 4723, 0, []
driver = subprocess.Popen(["safaridriver", "--port", str(PORT)])

def ask(method, path, body=None, wait=60):
    r = urllib.request.Request(f"http://127.0.0.1:{PORT}{path}", method=method, data=None if body is None else json.dumps(body).encode(), headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(r, timeout=wait) as a: return json.load(a)["value"]
    except urllib.error.HTTPError as e: raise RuntimeError(f"{path}: {e.read().decode()[:400]}")

def check(what, ok, got=""):
    global bad
    print(f"ok   {what}" if ok else f"FAIL {what}: {str(got)[-600:]}", flush=True)
    if not ok: bad = 1

session = None
try:
    time.sleep(2)
    for n in range(3):
        try:
            session = "/session/" + ask("POST", "/session", {"capabilities": {"alwaysMatch": {"browserName": "Safari", "platformName": "iOS", "safari:useSimulator": True, "safari:deviceUDID": sys.argv[3]}}}, 300)["sessionId"]
            break
        except Exception as e: print("no session yet:", e, flush=True); time.sleep(10)
    if not session: raise SystemExit("FAIL Safari in a simulated iPhone doesn't start")
    def run(js, *a): return ask("POST", session + "/execute/sync", {"script": js, "args": list(a)})
    def find(xpath, wait=20):
        end = time.time() + wait
        while True:
            got = ask("POST", session + "/elements", {"using": "xpath", "value": xpath})
            # Of several the one that shows: what is behind a tab is there too.
            seen = [e for e in got if run("return arguments[0].getClientRects().length > 0", e)]
            if seen: return list(seen[0].values())[0]
            if time.time() > end: raise RuntimeError(f"nothing like {xpath} in: " + run("return document.body.innerText"))
            time.sleep(0.3)
    # What reaches the page is written down: a driver that loses a tap is not the page's fault, and only then is it tapped again.
    LISTEN = "if (!window.came) { window.came = []; for (const k of ['pointerdown', 'touchstart', 'pointerup', 'pointercancel', 'touchend', 'touchcancel', 'click', 'submit', 'input']) addEventListener(k, (e) => came.push(k + ' ' + e.target.tagName), true) } came.length = 0"
    def tap(xpath):
        run(LISTEN); one = find(xpath); ask("POST", f"{session}/element/{one}/click", {})
        # It holds the finger down until it is told to let go.
        try: ask("DELETE", session + "/actions")
        except Exception as e: print("     letting go:", e)
        time.sleep(0.4)
        came = run("return window.came ? came.join(', ') : 'another page'"); print("     came:", came, "of", xpath, flush=True)
        if "click" in came or came == "another page": return
        lost.append(xpath); run("arguments[0].click()", {"element-6066-11e4-a52e-4f735466cecf": one})
    def button(name): tap(f"//button[normalize-space()='{name}' or @aria-label='{name}']")
    def write(text):
        one = find('//*[@aria-label="Message"]')
        run(LISTEN); ask("POST", f"{session}/element/{one}/value", {"text": text}); time.sleep(0.3)
        if "input" in run("return came.join(', ')"): return
        if run("return arguments[0].value", {"element-6066-11e4-a52e-4f735466cecf": one}) == text: return
        lost.append("typing"); run("arguments[0].value = arguments[1]; arguments[0].dispatchEvent(new InputEvent('input', {bubbles: true, data: arguments[1]}))", {"element-6066-11e4-a52e-4f735466cecf": one}, text)
    def shot(name): open(f"{out}/{name}.png", "wb").write(base64.b64decode(ask("GET", session + "/screenshot")))
    def screen(want, wait=15):
        end = time.time() + wait
        while True:
            s = run("return (document.querySelector('.in-tab .screen') || document.body).innerText")
            if want in s or time.time() > end: return s
            time.sleep(0.3)
    if len(sys.argv) > 4: ask("POST", session + "/url", {"url": sys.argv[4]}); print("     on a plain page"); tap("//button"); lost.clear()
    ask("POST", session + "/url", {"url": url}); print(run("return navigator.userAgent"))
    check("it is an iPhone", "iPhone" in run("return navigator.userAgent")); shot("iphone-pair")
    button("Pair"); find("//*[@id='side']//*[contains(@class,'row')]"); shot("iphone-spaces"); check("pairs, and shows the workspaces", True)
    tap("//*[@id='side']//*[contains(@class,'tab')]//*[contains(@class,'row')]"); find("//*[contains(@class,'screen')]"); button("Write a whole message")
    write("echo typed-$((6*7))"); button("Send"); s = screen("typed-42"); check("what it types runs", "typed-42" in s, s); shot("iphone-pane"); time.sleep(1)
    wide = run("const s = document.querySelector('.screen'); return s.scrollWidth - s.clientWidth"); check("the pane fits the screen", wide <= 1, wide)
    check("the page is no wider than the phone", run("return document.documentElement.scrollWidth <= innerWidth + 1"))
    write("cat"); button("Send"); time.sleep(0.6); button("Control C"); s = screen("^C"); check("a key of the row", "^C" in s, s)
    button("Changes"); tap("//*[@id='page']//button[contains(., 'fresh.txt')]"); s = screen("new line"); check("changes", "new line" in s, s); shot("iphone-diff")
    button("Files"); tap("//*[@id='page']//button[contains(., 'sub')]"); tap("//*[@id='page']//button[contains(., 'deep.txt')]"); s = screen("inside"); check("files", "inside" in s, s)
    ask("POST", session + "/refresh", {}); find("//*[contains(@class,'reader')]"); check("stays paired, where it was", True)
except Exception as e:
    check("goes on to the end", False, e)
    try: shot("iphone-trouble")
    except Exception: pass
finally:
    if lost: print(f"     {len(lost)} times the driver's tap or key never reached the page, and the page's own button was pressed by a script instead")
    if session:
        try: ask("DELETE", session)
        except Exception as e: print("ending:", e)
    driver.terminate()
sys.exit(bad)
