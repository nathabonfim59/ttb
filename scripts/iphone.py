"""The page for the phone in Safari of a simulated iPhone, through macOS' safaridriver: python3 iphone.py URL PICTURES-FOLDER DEVICE
URL has the code in it, as `ttb59 phone` prints it. `sudo safaridriver --enable` comes first, once."""
import base64, json, subprocess, sys, time, urllib.error, urllib.request

url, out = sys.argv[1], sys.argv[2]
PORT, bad = 4723, 0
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
            if got: return list(got[0].values())[0]
            if time.time() > end: raise RuntimeError(f"nothing like {xpath} in: " + run("return document.body.innerText"))
            time.sleep(0.3)
    # What reaches the page is written down: a driver that loses a tap is not the page's fault, and only then is it tapped again.
    LISTEN = "if (!window.came) { window.came = []; for (const k of ['pointerdown', 'touchstart', 'click', 'submit']) addEventListener(k, (e) => came.push(k + ' ' + e.target.tagName), true) } came.length = 0"
    def tap(xpath):
        for how in ("click", "touch", "touch"):
            run(LISTEN); one = find(xpath)
            if how == "click": ask("POST", f"{session}/element/{one}/click", {})
            else:
                ask("POST", session + "/actions", {"actions": [{"type": "pointer", "id": "finger", "parameters": {"pointerType": "touch"}, "actions": [
                    {"type": "pointerMove", "duration": 0, "x": 0, "y": 0, "origin": {"element-6066-11e4-a52e-4f735466cecf": one}}, {"type": "pointerDown", "button": 0}, {"type": "pause", "duration": 80}, {"type": "pointerUp", "button": 0}]}]})
            time.sleep(0.5); came = run("return window.came ? came.join(', ') : 'another page'")
            if came: break
            print(f"     the driver's {how} on {xpath} never reached the page", flush=True)
        if "Pair" in xpath: print("     came:", came, flush=True)
    def button(name): tap(f"//button[normalize-space()='{name}' or @aria-label='{name}']")
    def write(text): ask("POST", f"{session}/element/{find('//*[@aria-label=\"Message\"]')}/value", {"text": text})
    def shot(name): open(f"{out}/{name}.png", "wb").write(base64.b64decode(ask("GET", session + "/screenshot")))
    def screen(want, wait=15):
        end = time.time() + wait
        while True:
            s = run("return (document.getElementById('screen') || document.body).innerText")
            if want in s or time.time() > end: return s
            time.sleep(0.3)
    ask("POST", session + "/url", {"url": url}); print(run("return navigator.userAgent"))
    check("it is an iPhone", "iPhone" in run("return navigator.userAgent")); shot("iphone-pair")
    button("Pair"); find("//h1[.='desk'] | //h2[.='desk']"); shot("iphone-spaces"); check("pairs, and shows the workspaces", True)
    tap("(//*[contains(@class,'row')])[1]"); find("//*[@id='screen']")
    write("echo typed-$((6*7))"); button("Send"); s = screen("typed-42"); check("what it types runs", "typed-42" in s, s); shot("iphone-pane")
    button("Fit to this screen"); time.sleep(1.5); wide = run("const s = document.getElementById('screen'); return s.scrollWidth - s.clientWidth"); check("the pane fits the screen", wide <= 1, wide); shot("iphone-fit")
    check("the page is no wider than the phone", run("return document.documentElement.scrollWidth <= innerWidth + 1"))
    write("cat"); button("Send"); time.sleep(0.6); button("Ctrl"); write("c"); s = screen("^C"); check("ctrl and a letter", "^C" in s, s)
    button("Changes"); tap("//button[contains(., 'fresh.txt')]"); s = screen("+new line"); check("changes", "+new line" in s, s); shot("iphone-diff")
    button("Back"); find("//button[contains(., 'fresh.txt')]"); button("Back"); button("Files"); tap("//button[contains(., 'sub/')]"); tap("//button[contains(., 'deep.txt')]"); s = screen("inside"); check("files", "inside" in s, s)
    ask("POST", session + "/refresh", {}); find("//h1[.='desk'] | //h2[.='desk']"); check("stays paired", True)
except Exception as e:
    check("goes on to the end", False, e)
    try: shot("iphone-trouble")
    except Exception: pass
finally:
    if session:
        try: ask("DELETE", session)
        except Exception as e: print("ending:", e)
    driver.terminate()
sys.exit(bad)
