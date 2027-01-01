"""The pictures of the web app, for phone-pictures.sh: python3 docs-phone.py ADDRESS CODE FOLDER dark|light REPOSITORY"""
import os, sys
from urllib.parse import quote
from playwright.sync_api import sync_playwright

at, code, out, theme, repo = sys.argv[1:]
with sync_playwright() as pw:
    b = pw.chromium.launch(**({"executable_path": "/usr/bin/google-chrome"} if os.path.exists("/usr/bin/google-chrome") else {}), args=["--no-sandbox", "--hide-scrollbars"])
    c = b.new_context(viewport={"width": 390, "height": 760}, device_scale_factor=2, is_mobile=True, has_touch=True, color_scheme=theme, user_agent="Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 Version/18.0 Mobile/15E148 Safari/604.1")
    g = c.new_page(); g.set_default_timeout(8000)
    def shot(name):
        # The folder of the check and the name of the computer it runs on say nothing to a reader.
        g.evaluate("""() => { const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT), m = localStorage.getItem("machine") || "\\0"
          while (w.nextNode()) { const s = w.currentNode.data, n = s.replace(/\\/tmp\\/\\S*?\\/work(?=\\/|$)/, "/home/sam").replace(m, "workstation"); if (n !== s) w.currentNode.data = n }
          for (const t of document.querySelectorAll(".toast")) t.remove() }""")
        g.screenshot(path=f"{out}/{theme}-phone-{name}.png")
    def to(h): g.evaluate("h => { go(h) }", h); g.wait_for_timeout(900)
    # A mark on the Home Screen is asked for where the page is safe; the picture shows the plain way in.
    g.goto(at + "/" + code); g.wait_for_timeout(500); g.evaluate("() => document.querySelectorAll('.hint').forEach(e => e.remove())"); shot("pair")
    g.get_by_role("button", name="Pair").tap(); g.locator("#side .row", has_text="needs you").first.wait_for(); g.wait_for_timeout(600); shot("list")
    pane = g.evaluate("() => waiting()[0].pane"); to(f"#/pane/{pane}"); shot("pane")
    to("#/inbox"); g.locator(".card.waiting .top").tap(); g.wait_for_timeout(900); shot("inbox")
    to("#/changes/" + quote(repo, safe="")); g.locator("#page .tab").first.wait_for(); shot("changes")
    g.set_viewport_size({"width": 1180, "height": 820}); g.wait_for_timeout(600); first = g.evaluate("() => spaces()[0].tabs[0].root"); to(f"#/tab/{g.evaluate('() => spaces()[0].tabs[0].id')}")
    to("#/changes/" + quote(repo, safe="")); g.wait_for_timeout(600); shot("tablet"); b.close()
