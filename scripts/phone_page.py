"""What phone-page.sh does in the browser. It also looks at the computer, where all of it has to arrive."""
import base64, json, os, re, signal, subprocess, sys, time
from urllib.parse import quote
from playwright.sync_api import sync_playwright

at, code, p1, p2, p3, shop, engine, ttb, served, pics = (sys.argv[1:] + [""])[:10]
bad, S = 0, quote(shop, safe="")

def check(what, ok, got=""):
    global bad
    print(f"ok   {what}" if ok else f"FAIL {what}: {str(got)[-700:]}", flush=True)
    if not ok: bad = 1

def until(f, wait=6):
    end = time.time() + wait
    while True:
        try: v = f()
        except Exception as e: v = None; last = e
        if v or time.time() > end: return v
        time.sleep(0.1)

def cli(*a): return subprocess.run([ttb, *a], capture_output=True, text=True, timeout=20).stdout
def git(*a): return subprocess.run(["git", *a], cwd=shop, capture_output=True, text=True).stdout
def shows(pane, want): return until(lambda: want in cli("capture", "%" + pane)) or False
def part(f):
    """One that fails doesn't keep the others from being tried."""
    start = time.time()
    try: f()
    except Exception as e: check(f.__name__, False, e)
    print(f"     {f.__name__}: {time.time() - start:.1f} s", flush=True)

with sync_playwright() as pw:
    b = pw.chromium.launch(**({"executable_path": "/usr/bin/google-chrome"} if os.path.exists("/usr/bin/google-chrome") else {}), args=["--no-sandbox"]) if engine == "chromium" else pw.webkit.launch()
    c = b.new_context(viewport={"width": 390, "height": 780}, is_mobile=True, has_touch=True, color_scheme="dark")
    g = c.new_page(); g.set_default_timeout(6000); errors = []
    g.on("pageerror", lambda e: errors.append(str(e)))
    if os.environ.get("TRACE"):
        t0, began = time.time(), {}
        def say(r, how): print(f"     {began.get(r, 0) - t0:7.2f} {time.time() - began.get(r, 0):6.2f} {how} {r.url[len(at):][:90]}", flush=True)
        g.on("request", lambda r: began.__setitem__(r, time.time())); g.on("requestfinished", lambda r: say(r, "ok")); g.on("requestfailed", lambda r: say(r, "FAILED " + str(r.failure)))
    def shot(n):
        if pics: g.screenshot(path=f"{pics}/{engine}-{n}.png")
    def to(h): g.evaluate("h => { go(h) }", h); g.wait_for_timeout(150)
    def where(): return g.evaluate("location.href")
    def button(n, **k): return g.get_by_role("button", name=n, exact=True, **k)
    def screen(): return g.locator("#stage .screen").first.inner_text()
    def toast(t): g.locator(".toast", has_text=t).first.wait_for()

    def pairs():
        g.goto(at + "/#AAAA-AAAA"); button("Pair").tap(); g.locator(".pair .bad").wait_for(); check("a wrong code is said", True)
        g.get_by_label("Code").fill(code); g.get_by_label("Name of this device").fill("Pocket"); button("Pair").tap()
        g.locator("#side .row", has_text="Prices in yen").wait_for(); check("pairs and lists the tabs", "needs you" in g.locator("#side").inner_text())
        check("the address has no code left", code not in where(), where()); g.reload(); g.locator("#side .row", has_text="Prices in yen").wait_for(); check("stays paired", True)

    def types():
        to("#/pane/" + p1); f = g.get_by_label("Type into the terminal"); f.wait_for(); f.tap(); f.press_sequentially("echo $((6*7))x"); f.press("Enter"); check("each key goes to the shell", shows(p1, "\n42x"))
        check("and what it says shows", until(lambda: "42x" in screen()), screen())
        # As the keyboards of phones do it: a word is put in place of what was typed.
        g.evaluate("""() => { const f = document.activeElement; const set = (v) => { f.value = v; f.dispatchEvent(new InputEvent('input', { bubbles: true })) }; set('  echo teh'); set('  echo the-word') }"""); f.press("Enter"); check("a corrected word is corrected there", shows(p1, "\nthe-word"), cli("capture", "%" + p1))
        f.press_sequentially("sleep 50"); f.press("Enter"); g.wait_for_timeout(300); button("Ctrl").tap(); f.press_sequentially("c"); check("Ctrl from the row and a letter", shows(p1, "^C"))
        check("it is let go after one", g.get_by_role("button", name="Ctrl", exact=True).get_attribute("aria-pressed") == "false")
        f.press_sequentially("echo ab"); button("Left").tap(); f.press_sequentially("X"); f.press("Enter"); check("an arrow from the row", shows(p1, "\naXb"))
        f.press_sequentially("héllo ✓"); check("letters beyond ASCII", shows(p1, "héllo ✓")); button("Control C").tap()
        button("Write a whole message").tap(); m = g.get_by_label("Message", exact=True); m.fill("echo one; echo two"); g.locator(".write .go").tap(); check("a whole line", shows(p1, "one\ntwo"))
        check("the pane has the size of the screen", g.evaluate("() => { const s = document.querySelector('#stage .screen'); return s.scrollWidth - s.clientWidth }") <= 1); button("Type each key").tap(); shot("phone-tab")

    def scrolls():
        to("#/pane/" + p3); until(lambda: "line 300" in screen()); s = g.locator("#stage .screen").first
        for _ in range(8): s.evaluate("e => { e.scrollTop = 0 }"); g.wait_for_timeout(150)
        check("the scrollback is there", until(lambda: "line 120\n" in screen()), screen()[:200])
        before = s.evaluate("e => e.scrollTop"); cli("send", "%" + p3, "echo more", "--enter"); g.wait_for_timeout(700); check("new output doesn't pull one down", abs(s.evaluate("e => e.scrollTop") - before) < 60 or s.evaluate("e => e.scrollHeight - e.scrollTop - e.clientHeight") > 200)
        button("To the end").tap() if button("To the end").count() else g.locator(".low").tap(); check("and there is a way back", until(lambda: s.evaluate("e => e.scrollHeight - e.scrollTop - e.clientHeight") < 30))
        g.locator("#stage").get_by_role("button", name="More", exact=True).tap(); g.get_by_role("button", name="Find in the Scrollback…").tap(); g.get_by_label("Find", exact=True).last.fill("line 77"); g.locator("dialog .row", has_text="line 77").first.tap(); check("find goes there", until(lambda: "line 77\n" in screen()))

    def answers():
        to("#/inbox"); card = g.locator(".card.waiting"); card.locator(".top").tap(); card.locator(".screen").wait_for(); until(lambda: "1. Yes" in card.locator(".screen").inner_text()); shot("phone-inbox")
        card.get_by_role("button", name="2", exact=True).tap(); card.get_by_role("button", name="Enter", exact=True).tap(); check("an agent is answered from the inbox", shows(p2, "you said 2"), cli("capture", "%" + p2))
        check("and no longer needs you", until(lambda: not g.locator(".card.waiting").count()))

    def sends():
        to("#/pane/" + p2); m = g.get_by_label("Message", exact=True); m.wait_for(); m.press_sequentially("see @tot"); g.locator(".offers .row", has_text="src/total.ts").tap(); check("an @ finds files", m.input_value() == "see @src/total.ts ", m.input_value())
        with g.expect_file_chooser() as fc: button("Send a picture or file").tap()
        fc.value.set_files({"name": "a shot.png", "mimeType": "image/png", "buffer": b"\x89PNG" + bytes(range(256)) * 900})
        v = until(lambda: m.input_value() if "pasted" in m.input_value() else None) or ""; path = (re.search(r"'([^']*)'", v) or [0, ""])[1]
        check("a picture goes along", os.path.exists(path) and os.path.getsize(path) == 4 + 256 * 900, v)
        g.reload(); m.wait_for(); check("what wasn't sent is still there", "@src/total.ts" in m.input_value(), m.input_value()); m.fill("")

    def edits():
        to("#/files/" + S); g.locator("#page .row", has_text="notes.md").tap(); g.locator(".prose", has_text="Yen has no cents").wait_for(); button("Edit").tap(); t = g.locator("textarea.code"); t.fill("Yen has none.\n"); button("Save").tap(); toast("was saved"); check("a file is changed", open(shop + "/notes.md").read() == "Yen has none.\n")
        button("Edit").tap(); g.locator("textarea.code").fill("mine\n"); open(shop + "/notes.md", "w").write("theirs, longer\n"); button("Save").tap(); g.locator("dialog", has_text="changed by another program").wait_for(); g.locator("dialog").get_by_role("button", name="Cancel").tap(); check("nobody's work is written over unasked", open(shop + "/notes.md").read() == "theirs, longer\n")
        g.evaluate("() => { go('#/inbox') }"); g.locator("dialog", has_text="Leave without saving").wait_for(); g.locator("dialog").get_by_role("button", name="Leave").tap(); g.locator(".cards").wait_for()
        to("#/files/" + S); button("New").tap(); g.get_by_role("button", name="New Folder…").tap(); g.get_by_label("Name", exact=True).fill("with space"); g.locator("dialog").get_by_role("button", name="Create").tap(); check("a folder is made", until(lambda: os.path.isdir(shop + "/with space")))
        to("#/file/" + quote(shop + "/logo.png", safe="")); check("a picture shows", until(lambda: g.locator("img.picture").evaluate("e => e.naturalWidth") == 192)); to("#/file/" + quote(shop + "/README.md", safe="")); g.locator(".prose table").wait_for(); shot("phone-file")

    def commits():
        to("#/changes/" + S); g.locator("#page .row", has_text="total.ts").first.tap(); g.locator(".diff .add", has_text="return sum").wait_for(); check("a diff", g.locator(".diff .del", has_text="Math.round").count() == 1); shot("phone-diff"); button("Back").locator("visible=true").tap()
        g.get_by_role("checkbox", name="Stage src/total.ts").tap(); g.get_by_role("checkbox", name="Unstage src/total.ts").wait_for(); check("stages", git("diff", "--cached", "--name-only").strip() == "src/total.ts"); shot("phone-changes")
        g.get_by_label("Message of the commit").fill("Keep the cents"); button("Commit & Push").tap(); toast("committed and pushed"); check("commits what was staged and pushes it", "Keep the cents" in git("log", "-1", "origin/main", "--stat") and "notes.md" in git("status", "-s"), git("status", "-s"))
        row = g.locator("#page .tab", has_text="notes.md"); row.get_by_label("More for notes.md").tap(); g.get_by_role("button", name="Discard Changes…").tap(); g.locator("dialog").get_by_role("button", name="Discard", exact=True).tap(); check("discards", until(lambda: not os.path.exists(shop + "/notes.md")))
        button("History").tap(); g.locator("#page .row", has_text="Keep the cents").tap(); g.locator(".diff .add").first.wait_for(); check("the history has it", True)
        to("#/item/" + S + "/pr/41"); g.locator(".card", has_text="rounded twice").wait_for(); check("what others wrote is no HTML", g.locator("#page img").count() == 0 and "<img" in g.locator("#page").inner_text())

    def tabs():
        to("#/"); button("New tab in shop").tap() if button("New tab in shop").count() else g.locator("#side .head .tool").first.tap(); g.locator("dialog .row", has_text="Shell").wait_for(); shot("phone-new"); n = len(json.loads(cli("tab", "ls", "--json"))["tabs"])
        g.locator("dialog .row", has_text="Shell").first.tap(); check("a new tab opens", until(lambda: len(json.loads(cli("tab", "ls", "--json"))["tabs"]) == n + 1 and "/tab/" in where()), where())
        g.locator("#stage").get_by_role("button", name="More", exact=True).tap(); g.get_by_role("button", name="Split to the Right").tap(); check("splits, with one pane at a time", until(lambda: g.locator(".dots button").count() == 2) and g.locator("#stage .screen").count() == 1)
        g.set_viewport_size({"width": 1180, "height": 820}); check("on a tablet both are there", until(lambda: g.locator("#stage .screen").count() == 2)); check("beside the list", until(lambda: g.locator("#side .row").first.is_visible()))
        bar = g.locator(".bar").first.bounding_box(); g.mouse.move(bar["x"], bar["y"] + 200); g.mouse.down(); g.mouse.move(bar["x"] - 150, bar["y"] + 200, steps=4); g.mouse.up(); check("the line between them can be dragged", until(lambda: abs(g.locator(".bar").first.bounding_box()["x"] - bar["x"] + 150) < 25), g.locator(".bar").first.bounding_box()); g.wait_for_timeout(600)
        check("dragged on the computer too", '"ratio":0.5,' not in json.dumps(g.evaluate("() => all.layout"), separators=(",", ":"))); to("#/changes/" + S); g.locator("#page header h1", has_text="Changes").wait_for(); check("a page opens beside the terminals", g.locator("#stage .screen").first.is_visible()); shot("tablet")
        g.set_viewport_size({"width": 820, "height": 1180}); g.wait_for_timeout(500); check("held upright the page has the place", not g.locator("#stage").is_visible()); g.set_viewport_size({"width": 390, "height": 780}); g.wait_for_timeout(400)

    def finds():
        to("#/search"); i = g.get_by_label("Search everywhere").last; i.fill("total"); g.locator("#page .row", has_text="src/total.ts").tap(); check("search finds files", until(lambda: "/file/" in where()), where())
        to("#/search"); g.locator("#page input").fill("yen"); g.locator("#page .row", has_text="Prices in yen").first.tap(); check("and tabs", until(lambda: "/tab/" in where()), where())

    def sets():
        to("#/settings"); button("Light").tap(); light = g.evaluate("getComputedStyle(document.body).backgroundColor"); button("Dark").tap(); g.wait_for_timeout(200); check("colors", light != g.evaluate("getComputedStyle(document.body).backgroundColor"), light); shot("phone-settings")
        to("#/settings/keys"); g.get_by_role("button", name="Text of Your Own…").tap(); g.get_by_label("Text", exact=True).fill("echo own"); g.locator("dialog").get_by_role("button", name="Add").tap(); to("#/pane/" + p1); button("echo own⏎").tap(); check("a key with text of one's own", shows(p1, "\nown"))
        to("#/settings"); g.get_by_role("button", name="Add a Device…").tap(); g.locator("dialog .qr").wait_for(); new = g.locator(".code-big").inner_text(); shot("phone-code"); g.keyboard.press("Escape")
        o = b.new_context(); h = o.new_page(); h.goto(at); h.get_by_label("Code").fill(new); h.get_by_label("Name of this device").fill("Slate"); h.get_by_role("button", name="Pair").click(); h.locator("#side .row").first.wait_for(); check("a code for one more device", "Slate" in cli("phone", "ls"))
        to("#/settings"); g.locator("#page .tab", has_text="Slate").get_by_role("button", name="Forget").tap(); g.locator("dialog").get_by_role("button", name="Forget").tap(); check("a forgotten one is out at once", until(lambda: h.get_by_role("button", name="Pair").is_visible(), 35)); o.close()

    def installs():
        m = json.loads(g.evaluate("async () => (await fetch(document.querySelector('link[rel=manifest]').href)).text()")); check("it says what it is to be installed as", m["display"] == "standalone" and any(i["sizes"] == "512x512" for i in m["icons"]))
        if engine == "chromium":
            cdp = c.new_cdp_session(g); wrong = [e["errorId"] for e in cdp.send("Page.getInstallabilityErrors")["installabilityErrors"]]; check("Chrome finds it can be installed", [e for e in wrong if e != "in-incognito"] == [], wrong)
            c.grant_permissions(["notifications"]); cli("send", "%" + p2, "--key", "C-c"); time.sleep(0.5); cli("send", "%" + p2, "aider 'Second'", "--enter"); cli("wait", "%" + p2, "--until", "waiting", "--timeout", "6")
            cdp.send("ServiceWorker.enable"); reg = []; cdp.on("ServiceWorker.workerRegistrationUpdated", lambda e: reg.extend(e["registrations"])); cdp.send("ServiceWorker.disable"); cdp.send("ServiceWorker.enable"); g.wait_for_timeout(300)
            cdp.send("ServiceWorker.deliverPushMessage", {"origin": at, "registrationId": reg[0]["registrationId"], "data": ""})
            got = until(lambda: g.evaluate("async () => (await (await navigator.serviceWorker.ready).getNotifications()).map(n => [n.title, n.body, n.data])")) or []; check("an empty push becomes a notification with what is asked", got and "aider needs you" in got[0][0] and "make migrate" in got[0][1] and got[0][2] == "#/pane/" + p2, got)
            g.goto(at + "/share?title=Look&text=at%20this"); g.locator("dialog .row", has_text="Second").tap(); check("what another app shares goes to an agent", until(lambda: "at this" in g.get_by_label("Message", exact=True).input_value()))

    def calm():
        g.evaluate("""() => { window.gone = 0; new MutationObserver(() => { if (document.body.classList.contains('away')) window.gone++ }).observe(document.body, { attributes: true }) }""")
        for _ in range(25): g.evaluate("() => { hearAgain(); lookAgain() }"); cli("send", "%" + p1, "echo .", "--enter")
        g.wait_for_timeout(500); check("asking anew isn't taken for a lost connection", g.evaluate("window.gone") == 0)

    def offline():
        to("#/"); g.evaluate("() => navigator.serviceWorker.ready.then(() => 1)"); g.wait_for_timeout(500)
        os.kill(int(served), signal.SIGTERM); check("a lost connection is said", until(lambda: "away" in g.evaluate("document.body.className"), 12), g.evaluate("document.body.className")); shot("phone-away")
        if engine == "chromium": g.reload(); check("without the computer the app still opens", until(lambda: g.locator("nav.main").is_visible()), g.content()[:300])

    for f in [pairs, types, scrolls, answers, sends, edits, commits, tabs, finds, sets, installs, calm, offline]: part(f)
    check("no error in the page", not errors, errors)
    b.close()
sys.exit(bad)
