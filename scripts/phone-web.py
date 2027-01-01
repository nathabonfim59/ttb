#!/usr/bin/env python3
"""Puts the web app in phone/web into phone/assets.blood, from where `ttb phone` serves it: python3 -I scripts/phone-web.py
With --check it only says whether that file is what would be written. The pictures come from packaging/ttb.svg with
--icons, which needs rsvg-convert."""
import base64, hashlib, pathlib, subprocess, sys

root = pathlib.Path(__file__).resolve().parent.parent
web, out = root / "phone/web", root / "phone/assets.blood"


def text(name):
    return (web / name).read_text(encoding="utf-8")


def quoted(s):
    return '"""\n' + s.replace("\\", "\\\\").replace("$", "$$").replace('"""', '\\"\\"\\"') + '"""'


if "--icons" in sys.argv:
    svg = (root / "packaging/ttb.svg").read_text(encoding="utf-8")
    # A phone cuts its own shape out, so the ground reaches the edges and the sign stays in the middle.
    inner = svg[svg.index("<path"):svg.index("</svg>")]
    full = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" fill="#1f2430"/>%s</svg>'
    small = '<g transform="translate(16 16) scale(.72) translate(-16 -16)">' + inner + "</g>"
    badge = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="6 6 20 20">' + inner.replace("#e6e9ef", "#fff") + "</svg>"
    for name, source, size in [("icon-192", svg, 192), ("icon-512", svg, 512), ("icon-mask", full % small, 512), ("icon-apple", full % inner, 180), ("badge", badge, 96)]:
        png = subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size)], input=source.encode(), capture_output=True, check=True).stdout
        (web / f"{name}.png").write_bytes(png)

script = '"use strict"\n' + "".join(p.read_text(encoding="utf-8") for p in sorted((web / "app").glob("*.js")))
parts = [("PAGE", text("index.html")), ("SCRIPT", script), ("STYLE", text("app.css")), ("MANIFEST", text("app.webmanifest"))]
pictures = [("ICON_192", "icon-192"), ("ICON_512", "icon-512"), ("ICON_MASK", "icon-mask"), ("ICON_APPLE", "icon-apple"), ("ICON_BADGE", "badge")]
data = {name: base64.b64encode((web / f"{file}.png").read_bytes()).decode() for name, file in pictures}
# The worker keeps the files of one version; another version has another name for them.
version = hashlib.sha256("".join([p[1] for p in parts] + [text("worker.js")] + list(data.values())).encode()).hexdigest()[:12]
parts.append(("WORKER", text("worker.js").replace("VERSION", version)))
made = "/// Made by scripts/phone-web.py out of phone/web; change it there.\nnamespace ttb.phone\n"
for name, s in parts:
    made += f"\nconst {name}: str = {quoted(s)}\n"
for name, s in data.items():
    made += f'\nconst {name}: str = "{s}"\n'
if "--check" in sys.argv:
    if not out.exists() or out.read_text(encoding="utf-8") != made:
        sys.exit("phone/assets.blood is old: run python3 -I scripts/phone-web.py")
else:
    out.write_text(made, encoding="utf-8")
