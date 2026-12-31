#!/usr/bin/env python3
"""Writes the themes and signs of the program into docs/_data, where the site takes them from: GitHub builds the site from
docs/ alone. .github/workflows/site.yml runs it whenever one of the two files changes on main, so nobody has to."""
import pathlib, re

root = pathlib.Path(__file__).resolve().parent.parent
look, theme = ((root / f"client/{n}.blood").read_text() for n in ("look", "theme"))
pages = re.findall(r'^    "([lcd] .*)",$', look, re.M)
names = dict(re.findall(r'^        (?:SIGN_)?([A-Z_]+) => "([lcd] .*)",$', look, re.M))

def svg(sign):
    path = dots = ""
    for part in sign.split(";"):
        kind, *n = part.split()
        if kind == "l": path += "M" + "L".join(f"{n[i]} {n[i + 1]}" for i in range(0, len(n), 2))
        elif kind == "c":
            x, y, r = map(float, n)
            path += f"M{x - r:g} {y:g}a{r:g} {r:g} 0 1 0 {2 * r:g} 0a{r:g} {r:g} 0 1 0 {-2 * r:g} 0"
        else: dots += f'<circle cx="{n[0]}" cy="{n[1]}" r="{n[2]}"/>'
    return f'<path d="{path}"/>{dots}'

# The groups of the manual have the signs of the settings' pages, the others their own.
use = dict(start=pages[1], window=pages[2], code=names["FILES"], agents=pages[3], machines=pages[6], reference=pages[7], look=pages[0], folder=names["FOLDER_OPEN"])
for n in ("find", "branch", "close", "files", "changes", "pull", "page", "tick", "down"): use[n] = names[n.upper()]
use["globe"] = "c 8 8 5.6;l 2.4 8 13.6 8;l 8 2.4 5.8 5 5.8 11 8 13.6;l 8 2.4 10.2 5 10.2 11 8 13.6"
signs = "# The signs of the program, 16 by 16, from `sign_lines` in client/look.blood by scripts/site-data.py. `globe` is only there.\n"
for k, v in use.items(): signs += f"{k}: '{svg(v)}'\n"

def light(h): return sum(w * (v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4) for w, v in zip((.2126, .7152, .0722), [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]))
themes = "# The themes of the program for the site, from THEMES in client/theme.blood by scripts/site-data.py: background, text, accent, then red to cyan.\n"
for l in re.search(r'THEMES: str = """\n(.*?)"""', theme, re.S)[1].strip().split("\n"):
    name, title, c, *more = l.split("|"); c = c.split()
    also = dict(p.split("=") for p in more[0].split()) if more else {}
    extra = "".join(f', {k}: "#{also[k]}"' for k in ("frame", "marked", "lines") if k in also)
    colors = ", ".join(f'"#{x}"' for x in c[:3] + c[4:10])
    themes += f'- {{ id: {name}, name: {title}, kind: {"light" if light(c[0]) > light(c[1]) else "dark"}, colors: [{colors}]{extra} }}\n'

for file, text in (("signs", signs), ("themes", themes)): (root / f"docs/_data/{file}.yml").write_text(text)
