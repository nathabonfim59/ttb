"""The page for the phone in a real browser at the size of one: python3 phone_page.py URL PICTURES-FOLDER

URL has the code in it, as `ttb59 phone` prints it. Needs playwright; for trying by hand."""
import sys
from playwright.sync_api import sync_playwright

url, out = sys.argv[1], sys.argv[2]
with sync_playwright() as p:
    b = p.chromium.launch()
    c = b.new_context(**p.devices["Pixel 7"])
    g = c.new_page()
    g.on("console", lambda m: print("console:", m.type, m.text))
    g.on("pageerror", lambda e: print("error:", e))
    g.goto(url); g.screenshot(path=f"{out}/pair.png", scale="css")
    g.get_by_role("button", name="Pair").tap(); g.get_by_role("heading", name="desk").wait_for(); g.screenshot(path=f"{out}/spaces.png", scale="css")
    g.locator(".row").first.tap(); g.locator("#screen").wait_for()
    g.get_by_label("Message").fill("printf '\\033[32mgreen\\033[0m %s\\n' $((6*7)); ls --color"); g.get_by_role("button", name="Send").tap(); g.get_by_text("42").first.wait_for()
    g.wait_for_timeout(800); g.screenshot(path=f"{out}/pane.png", scale="css"); print("ok   types and shows")
    g.get_by_role("button", name="Fit to this screen").tap(); g.wait_for_timeout(900); g.screenshot(path=f"{out}/fit.png", scale="css")
    print("wider than the screen:", g.evaluate("(s => s.scrollWidth - s.clientWidth)(document.getElementById('screen'))"))
    g.get_by_label("Message").fill("cat"); g.get_by_role("button", name="Send").tap(); g.wait_for_timeout(500); g.get_by_role("button", name="Ctrl").tap(); g.get_by_label("Message").press_sequentially("c"); g.wait_for_timeout(900)
    print("ok   ctrl and a letter" if "^C" in g.locator("#screen").inner_text() else "FAIL ctrl: " + g.locator("#screen").inner_text()[-200:])
    g.get_by_role("button", name="Changes").tap(); g.get_by_text("fresh.txt").tap(); g.get_by_text("+new line").wait_for(); g.screenshot(path=f"{out}/diff.png", scale="css"); print("ok   changes")
    g.get_by_label("Back").tap(); g.get_by_text("fresh.txt").wait_for(); g.get_by_label("Back").tap(); g.get_by_role("button", name="Files").tap(); g.get_by_text("sub/").tap(); g.get_by_text("deep.txt").tap(); g.get_by_text("inside").wait_for(); print("ok   files")
    g.reload(); g.get_by_role("heading", name="desk").wait_for(); print("ok   stays paired")
    b.close()
