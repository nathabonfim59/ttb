#!/usr/bin/env python3
"""Checks the site after a change or a translation. Usage: scripts/site-check.py docs BUILT-SITE

For every language that has a file in docs/_data/lang: that the file has the keys of en.yml, that all pages are there,
with the same headings (and their ids), code, tables, rows and pictures as in English, the same `code` in the text, and
the version. In the built site: that every link, picture and #fragment leads somewhere, and that links of a page stay in
its language, and that _data/moved.yml leads to places that exist. It only reads.
"""
import html.parser, pathlib, re, sys, urllib.parse

docs, site = map(pathlib.Path, sys.argv[1:3])
wrong = []
def bad(where, what): wrong.append(f"{where}: {what}")


def shape(file):
    """The keys of one of our YAML files with how deep they are, and how many entries each list has."""
    out = []
    for line in file.read_text().split("\n"):
        if m := re.match(r"( *(?:- )?)([\w-]+):(?=\s|$)", line): out.append((len(m[1]), m[2]))
        elif re.match(r" *- ", line): out.append((line.index("-"), "-"))
    # How many plural forms there are is up to the language.
    return [k for k in out if k[1] not in ("one", "few", "many", "other")]


def slug(text):
    text = re.sub(r"[`*]", "", text).strip().lower()
    return re.sub(r"[^\w\- ]", "", text).replace(" ", "-")


def page(file):
    text, code, prose, fence = file.read_text(), [], [], None
    for line in text.split("\n"):
        if line.strip().startswith("```"):
            if fence is None: code.append([]); fence = True
            else: fence = None
        elif fence: code[-1].append(line)
        else: prose.append(line)
    heads = []
    for i, line in enumerate(prose):
        if m := re.match(r"(#{1,6}) (.*)", line):
            own = re.match(r"\{: #([\w-]+)\}$", prose[i + 1]) if i + 1 < len(prose) else None
            heads.append((len(m[1]), own[1] if own else None if file.parent != docs else slug(m[2])))
    rows = [l for l in prose if l.strip().startswith("|")]
    body = "\n".join(prose)
    # Code without what is said about it, which is translated.
    bare = [[re.sub(r"(^|\s+)# .*", "", l) for l in block] for block in code]
    # Hints such as `^S save` and the choice `no` are words of the program, so they are translated.
    inline = [c for c in re.findall(r"`[^`\n]+`", body) if not re.match(r"`(\^S .*|ttb use \[WS .*|no|não|нет|否|いいえ)`", c)]
    return dict(headings=heads, code=bare, tables=sum(bool(re.match(r"\s*\|[ -]+\|[ |-]*$", r)) for r in rows), rows=len(rows),
        pictures=re.findall(r"assets/manual/([\w-]+)", body), links=sorted(re.findall(r"\]\((?!\.\./)([^)\s]+)\)", body)), inline=sorted(inline))


config = (docs / "_config.yml").read_text()
version = re.search(r"^version: (\S+)", config, re.M)[1]
if f"v={version};" not in (docs / "install.md").read_text(): bad("install.md", f"doesn't have version {version} of _config.yml")
names = [n for pages in re.findall(r"- \{ group: \w+, pages: \[([^\]]+)\]", config) for n in pages.split(", ")]
# Addresses from before: {page: {part: new place}}. A page with a place for "" only leads on, and isn't in the menu.
moved = {}
for line in (docs / "_data/moved.yml").read_text().split("\n"):
    if m := re.match(r"([\w-]+):$", line): here = moved[m[1]] = {}
    elif m := re.match(r'  "?([\w-]*)"?: (\S+)$', line): here[m[1]] = m[2]
    elif line and line[0] != "#": bad("moved.yml", f"what is {line!r}?")
names += [n for n in moved if "" in moved[n]]
unlisted = {f.stem for f in docs.glob("*.md")} - set(names) - {"index"}
if unlisted: bad("_config.yml", f"not in the menu: {sorted(unlisted)}")
english = {n: page(docs / f"{n}.md") for n in names}
langs = [f.stem for f in sorted((docs / "_data/lang").glob("*.yml"))]
for lang in langs:
    if lang == "en": continue
    here, there = shape(docs / "_data/lang/en.yml"), shape(docs / f"_data/lang/{lang}.yml")
    if here != there:
        at = next((i for i, (a, b) in enumerate(zip(here, there)) if a != b), min(len(here), len(there)))
        bad(f"{lang}.yml", f"other keys than en.yml, from number {at}: {there[at:at + 1]} instead of {here[at:at + 1]}")
    if not (docs / lang / "index.md").exists(): bad(lang, "no index.md")
    for n in names:
        file = docs / lang / f"{n}.md"
        if not file.exists(): bad(lang, f"no {n}.md"); continue
        own = page(file)
        for what, value in english[n].items():
            if what == "code":
                value = [[l.replace(f"v={version};", "v={{ site.version }};") for l in block] for block in value]
            if own[what] != value:
                if isinstance(value, list):
                    more, less = [x for x in own[what] if x not in value], [x for x in value if x not in own[what]]
                    bad(f"{lang}/{n}.md", f"{what} differ ({len(own[what])}, English {len(value)}): only here {more[:6]}, only in English {less[:6]}")
                else: bad(f"{lang}/{n}.md", f"{own[what]} {what}, English has {value}")
        print(f"{lang}/{n}.md: {len(own['headings'])} headings, {len(own['code'])} code blocks, {own['tables']} tables, {own['rows']} rows, {len(own['pictures'])} pictures")


class Built(html.parser.HTMLParser):
    def __init__(self, file):
        super().__init__(); self.ids, self.links, self.lang = set(), [], None; self.feed(file.read_text())
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "html": self.lang = a["lang"]
        if "id" in a:
            if a["id"] in self.ids: self.links.append((tag, "", "twice the id " + a["id"]))
            self.ids.add(a["id"])
        for k in ("href", "src", "srcset"):
            if k in a: self.links.append((tag, "hreflang" in a, a[k]))
        if tag == "img" and not a.get("alt"): self.links.append((tag, "", "no alt text at " + a["src"]))


pages = {f.relative_to(site).as_posix(): Built(f) for f in site.rglob("*.html")}
seen = 0
for name, p in pages.items():
    folder = lambda n: n.split("/")[0] if n.split("/")[0] in langs else "en"
    for tag, other, link in p.links:
        if link.startswith(("twice", "no alt")): bad(name, link); continue
        url = urllib.parse.urlparse(urllib.parse.urljoin(f"https://nathabonfim59.github.io/ttb/{name}", link))
        if url.netloc != "nathabonfim59.github.io": continue
        seen += 1
        to = url.path.removeprefix("/ttb/")
        if to == "" or to.endswith("/"): to += "index.html"
        if not (site / to).is_file(): bad(name, f"{link} leads nowhere"); continue
        if to.endswith(".md"): bad(name, f"{link} wasn't turned into a page: is the text of the link on one line?"); continue
        if url.fragment and url.fragment not in pages[to].ids: bad(name, f"no #{url.fragment} in {to}")
        if tag == "a" and not other and to.endswith(".html") and folder(to) != folder(name): bad(name, f"{link} leaves the language")
for lang in langs:
    for n, places in moved.items():
        folder = "" if lang == "en" else lang + "/"
        for part, to in places.items():
            at, _, there = to.partition("#")
            if f"{folder}{at}" not in pages: bad("moved.yml", f"{n}#{part} leads to {folder}{at}, which isn't there")
            elif there and there not in pages[folder + at].ids: bad("moved.yml", f"no #{there} in {folder}{at}")
            if part in pages[f"{folder}{n}.html"].ids: bad("moved.yml", f"{folder}{n}.html still has #{part}")
print(f"{len(pages)} built pages, {seen} links inside the site")
print("\n".join(wrong) or "all is well")
sys.exit(bool(wrong))
