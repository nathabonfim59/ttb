// Files of the computer: looking around, reading, changing, and carrying them to the phone and back.
const PICTURES = { png: "image/png", jpg: "image/jpeg", jpeg: "image/jpeg", gif: "image/gif", webp: "image/webp", svg: "image/svg+xml", bmp: "image/bmp", ico: "image/x-icon", avif: "image/avif" }
const size = (n) => n < 1024 ? n + " bytes" : n < 1048576 ? (n / 1024).toFixed(1) + " KiB" : (n / 1048576).toFixed(1) + " MiB"
const filesAt = (dir) => "#/files/" + encodeURIComponent(dir), fileAt = (path, line) => "#/file/" + encodeURIComponent(path) + (line ? "/" + line : "")

function files(dir) {
  const box = el("div", { class: "list" }), filter = el("input", { type: "search", "aria-label": "Filter", placeholder: "Filter, or Enter to find in all folders", autocapitalize: "off", autocorrect: "off", spellcheck: "false" }); let got = null, hidden = false
  const row = (name, folder) => el("div", { class: "tab" }, el("button", { class: "row", onclick: () => go(folder ? filesAt(under(dir, name)) : fileAt(under(dir, name))) }, sign(folder ? "files" : "file"), el("span", {}, el("b", { text: name }))), tool("more", "More for " + name, () => fileMenu(under(dir, name), folder)))
  const draw = () => {
    const q = filter.value.toLowerCase(), ok = (n) => q ? n.toLowerCase().includes(q) : hidden || !n.startsWith("."), dirs = got.dirs.filter(ok), rest = got.files.filter(ok), dots = got.dirs.concat(got.files).filter((n) => n.startsWith(".")).length
    box.replaceChildren(...[!q && above(dir) !== dir ? el("button", { class: "row", onclick: () => go(filesAt(above(dir)), true) }, sign("back"), el("span", {}, el("b", { text: ".." }))) : null, ...dirs.map((d) => row(d, true)), ...rest.map((f) => row(f, false)), !dirs.length && !rest.length ? empty(q ? "Nothing here is called that." : "The folder is empty.") : null, dots && !q ? el("button", { class: "row faint", onclick: () => { hidden = !hidden; draw() } }, el("span", {}, el("b", { text: hidden ? "Hide those with a dot" : many(dots, "hidden one") }))) : null].filter(Boolean))
  }
  filter.addEventListener("input", () => got && draw()); filter.addEventListener("keydown", (e) => { if (e.key === "Enter" && filter.value) findFiles(dir, filter.value) })
  fill(box, async () => { got = await call("file.list", { path: dir }); setTimeout(draw); return [] })
  return page(leaf(dir), [crumbs(dir), filter, box], { actions: [tool("search", "Find in files", () => findText(dir)), tool("plus", "New", () => menu("New in " + leaf(dir), [
    { icon: "file", label: "New File…", go: () => form("New file", [{ name: "name", label: "Name" }], "Create", async (v) => { const p = under(dir, v.name.trim()); if (!v.name.trim()) throw new Error("It needs a name."); if ((await call("file.stat", { path: p })).kind !== "none") throw new Error("There is already something called that."); await call("file.write", { path: p, data: "" }); go(fileAt(p)) }) },
    unix(dir) && { icon: "files", label: "New Folder…", go: () => form("New folder", [{ name: "name", label: "Name" }], "Create", async (v) => { if (!v.name.trim()) throw new Error("It needs a name."); await must(["mkdir", "--", under(dir, v.name.trim())]); go(filesAt(under(dir, v.name.trim()))) }) },
    { icon: "clip", label: "From This Device…", go: () => bring(dir) },
    { icon: "work", label: "Open a Tab Here", go: () => openTab({ ws: String(((current && tabOf(current.id)) || { space: spaces()[0] }).space.id), cwd: dir }) },
  ]))] })
}
function crumbs(path) {
  const parts = path.split("/").filter(Boolean); let at = path.startsWith("/") ? "" : null
  const out = el("nav", { class: "crumbs", "aria-label": "Folder" }, path.startsWith("/") ? el("button", { text: "/", onclick: () => go(filesAt("/")) }) : null, ...parts.map((p) => { at = at === null ? p : at + "/" + p; const to = at; return el("button", { text: p, onclick: () => go(filesAt(to)) }) }))
  requestAnimationFrame(() => { out.scrollLeft = out.scrollWidth }); return out
}
function bring(dir) {
  const i = el("input", { type: "file", multiple: true, hidden: true, onchange: async () => {
    for (const f of i.files) await doing(async () => {
      if (f.size > 16777216) throw new Error(f.name + " is larger than 16 MiB.")
      const p = under(dir, f.name.replace(/[/\\]/g, "_"))
      if ((await call("file.stat", { path: p })).kind !== "none" && !await sure("Replace " + f.name + "?", "There is already one in " + leaf(dir) + ".", "Replace", true)) return
      await call("file.write", { path: p, data: b64Of(new Uint8Array(await f.arrayBuffer())) }); toast(f.name + " is in " + leaf(dir) + ".")
    })
    i.remove(); render()
  } })
  document.body.append(i); i.click()
}
function fileMenu(path, folder) {
  menu(leaf(path), [
    current && { icon: "inbox", label: "Give to the Terminal", more: "Types its path in " + nameOf(current.id), go: () => { const p = path; go("#/tab/" + current.id); setTimeout(() => current && current.input && current.input.put(/[\s'"()&;$]/.test(p) ? "'" + p.split("'").join("'\\''") + "' " : p + " "), 50) } },
    !folder && { icon: "pull", label: "Save to This Device", go: () => take(path) },
    { icon: "file", label: "Copy Its Path", go: () => copy(path, "The path") },
    unix(path) && { icon: "settings", label: "Rename…", go: () => form("Rename", [{ name: "name", label: "Name", value: leaf(path) }], "Rename", async (v) => { const to = under(above(path), v.name.trim()); if (!v.name.trim() || to === path) return; if ((await call("file.stat", { path: to })).kind !== "none") throw new Error("There is already something called that."); await must(["mv", "--", path, to]); if (route()[0] === "file") go(fileAt(to), true); else render() }) },
    unix(path) && { icon: "close", label: "Delete…", bad: true, go: async () => { if (await sure("Delete " + leaf(path) + "?", (folder ? "The folder and everything in it are" : "It is") + " gone for good.", "Delete", true) && await doing(() => must(["rm", "-rf", "--", path], "~", 60000), leaf(path) + " was deleted.")) { if (route()[0] === "file") back(); else render() } } },
  ])
}
// Reads a file piece by piece.
async function whole(path, most) {
  const out = []; let at = 0, total = 0
  do { const v = await call("file.part", { path, at, len: 1048576 }); const b = bytesOf(v.data); total = v.size; out.push(b); at += b.length; if (!b.length) break } while (at < total && at < most)
  return { blob: out, size: total, bytes: () => { const a = new Uint8Array(at); let n = 0; for (const b of out) { a.set(b, n); n += b.length } return a } }
}
const take = (path) => doing(async () => {
  toast("Fetching " + leaf(path) + "…")
  const w = await whole(path, 268435456); if (w.size > 268435456) throw new Error("It is larger than 256 MiB.")
  const kind = PICTURES[path.split(".").pop().toLowerCase()] || "application/octet-stream", f = new File(w.blob, leaf(path), { type: kind })
  // An app on an iPhone has no downloads, but it can share.
  if (/iPhone|iPad|Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1 && navigator.canShare && navigator.canShare({ files: [f] })) { try { await navigator.share({ files: [f] }) } catch (e) { if (e.name === "NotAllowedError") menu(leaf(path), [{ icon: "pull", label: "Share or Save", go: () => navigator.share({ files: [f] }).catch(() => {}) }]) } return }
  const to = URL.createObjectURL(f), a = el("a", { href: to, download: leaf(path) }); document.body.append(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(to), 60000)
})

function file(path, line) {
  const box = el("div", { class: "reader" }), ext = path.split(".").pop().toLowerCase(); let text = "", stamp = "", plain = false, cut = false
  const edit = tool("edit", "Edit", () => editor()), p = page(leaf(path), [box], { up: filesAt(above(path)), actions: [edit, tool("more", "More", () => fileMenu(path, false))] })
  edit.hidden = true
  const show = () => {
    const marked = /^(md|markdown|mdx)$/.test(ext)
    box.replaceChildren(...[cut ? el("p", { class: "note", text: "Only the first 2 MiB are shown." }) : null, marked ? el("div", { class: "choice" }, ["Read", "Source"].map((n, i) => el("button", { text: n, "aria-pressed": String(plain === !!i), onclick: () => { plain = !!i; show() } }))) : null, marked && !plain ? el("div", { class: "prose" }, prose(text, above(path))) : text ? code(text, ext) : empty("The file is empty.")].filter(Boolean))
    if (line) { const l = box.querySelectorAll(".code > div")[line - 1]; if (l) { l.classList.add("found"); requestAnimationFrame(() => l.scrollIntoView({ block: "center" })) } }
  }
  const editor = () => {
    const t = el("textarea", { class: "code", "aria-label": "Text of " + leaf(path), spellcheck: "false", autocapitalize: "off", autocorrect: "off", value: text })
    edit.hidden = true; p.guard = () => t.value !== text
    const save = async () => {
      // Another program may have written it meanwhile.
      const now = await call("file.stat", { path })
      if (now.stamp !== stamp && !await sure("Write over it?", leaf(path) + " was changed by another program since you opened it.", "Write Over It", true)) return
      await call("file.write", { path, data: b64Text(t.value) }); text = t.value; stamp = (await call("file.stat", { path })).stamp; p.guard = null; edit.hidden = false; show(); toast(leaf(path) + " was saved.")
    }
    box.replaceChildren(t, el("div", { class: "buttons stuck" }, el("button", { text: "Cancel", onclick: async () => { if (t.value === text || await sure("Throw away your changes?", "What you typed is gone then.", "Throw Away", true)) { p.guard = null; edit.hidden = false; show() } } }), el("button", { class: "go", text: "Save", onclick: () => doing(save) })))
    t.addEventListener("keydown", (e) => { if ((e.ctrlKey || e.metaKey) && e.key === "s") { e.preventDefault(); doing(save) } else if (e.key === "Tab" && !e.shiftKey) { e.preventDefault(); t.setRangeText(text.includes("\n\t") ? "\t" : "  ", t.selectionStart, t.selectionEnd, "end") } }); t.focus()
  }
  fill(box, async () => {
    if (PICTURES[ext]) { const w = await whole(path, 33554432), at = URL.createObjectURL(new Blob(w.blob, { type: PICTURES[ext] })); return [el("img", { class: "picture", src: at, alt: leaf(path), onload: () => URL.revokeObjectURL(at) }), el("p", { class: "note", text: size(w.size) })] }
    stamp = (await call("file.stat", { path })).stamp
    const w = await whole(path, 2097152), b = w.bytes()
    if (b.subarray(0, 8192).includes(0)) return empty("This isn't text. It has " + size(w.size) + ".", el("button", { text: "Save to This Device", onclick: () => take(path) }))
    text = new TextDecoder().decode(b); cut = w.size > b.length
    // What isn't whole, or wouldn't come out as it went in, is only to be read.
    edit.hidden = cut || b64Text(text) !== b64Of(b)
    setTimeout(show); return []
  })
  return p
}

// Colors for code, by rules that fit most languages.
const WORDS = new Set("abstract as async await break case catch class const continue def default defer del do elif else end enum export extends fail fails false finally fn for from func function go if impl implements import in interface is lambda let local loop match module move mut namespace needs new nil none not null of or package pass priv private protected pub public raise return select self static struct super switch then this throw trait true try type typeof union unsafe until use using var void when where while with yield False None True and echo fi done esac".split(" "))
function code(text, ext, from) {
  const hash = /^(py|sh|bash|zsh|fish|rb|yml|yaml|toml|conf|ini|pl|r|nix|make|mk|cmake|dockerfile|tf)$/.test(ext), rule = new RegExp("(" + (hash ? "#.*$" : ext === "sql" || ext === "lua" || ext === "hs" ? "--.*$" : "\\/\\/.*$|\\/\\*.*?(?:\\*\\/|$)|^\\s*\\*.*$") + ")|(\"(?:[^\"\\\\]|\\\\.)*\"?|'(?:[^'\\\\\\n]|\\\\.)*'|`(?:[^`\\\\]|\\\\.)*`?)|(\\b\\d[\\w.]*\\b)|([A-Za-z_$][\\w$]*)(\\s*\\()?", "g")
  const lines = text.replace(/\r?\n$/, "").split(/\r?\n/), box = el("div", { class: "code", tabindex: "0", style: "--wide:" + String(lines.length + (from || 1)).length + "ch" }), colored = lines.length < 6000 && !/^(txt|log|csv|md)$/.test(ext)
  for (const l of lines) {
    const row = el("div"); let at = 0
    if (colored && l.length < 2000) for (const m of l.matchAll(rule)) {
      const kind = m[1] ? "c" : m[2] ? "s" : m[3] ? "n" : WORDS.has(m[4]) ? "k" : m[5] ? "f" : /^[A-Z]/.test(m[4]) ? "t" : ""
      if (!kind) continue
      const word = m[4] || m[0]; row.append(l.slice(at, m.index), el("span", { class: kind, text: word })); at = m.index + word.length
    }
    row.append(l.slice(at)); box.append(row)
  }
  return box
}

// Markdown as it is meant, made of elements one by one: nothing in a file is ever taken for HTML.
function inline(s, dir) {
  const out = [], rule = /`([^`]+)`|!\[([^\]]*)\]\(([^)\s]+)[^)]*\)|\[([^\]]+)\]\(([^)\s]+)[^)]*\)|\*\*(.+?)\*\*|__(.+?)__|\*([^*\s][^*]*)\*|\b_([^_]+)_\b|~~(.+?)~~|(https?:\/\/[^\s<>)]+)/g; let at = 0
  const link = (to, kids) => /^https?:\/\//.test(to) ? el("a", { href: to, target: "_blank", rel: "noopener noreferrer" }, kids) : dir && !/^[a-z]+:|^#/i.test(to) ? el("a", { href: fileAt(to.startsWith("/") ? to : under(dir, to.replace(/^\.\//, "").split("#")[0])) }, kids) : el("span", {}, kids)
  for (const m of s.matchAll(rule)) {
    out.push(s.slice(at, m.index)); at = m.index + m[0].length
    out.push(m[1] ? el("code", { text: m[1] }) : m[3] ? link(m[3], [m[2] || leaf(m[3])]) : m[5] ? link(m[5], inline(m[4], dir)) : m[6] || m[7] ? el("strong", {}, inline(m[6] || m[7], dir)) : m[8] || m[9] ? el("em", {}, inline(m[8] || m[9], dir)) : m[10] ? el("s", {}, inline(m[10], dir)) : link(m[11], [m[11]]))
  }
  out.push(s.slice(at)); return out
}
function prose(text, dir) {
  const out = [], lines = text.replace(/\r/g, "").replace(/<!--[\s\S]*?-->/g, "").split(LF); let i = 0
  const starts = (l) => /^(#{1,6} |```|~~~|\s*([-*+]|\d+[.)]) |>|\s*\|)/.test(l) || /^\s*([-*_])(\s*\1){2,}\s*$/.test(l)
  while (i < lines.length) {
    const l = lines[i]; let m
    if (!l.trim()) { i++; continue }
    if ((m = /^\s*(```+|~~~+)\s*(\S*)/.exec(l))) { const body = []; i++; while (i < lines.length && !lines[i].trim().startsWith(m[1])) body.push(lines[i++]); i++; out.push(code(body.join(LF), m[2] || "txt")); continue }
    if ((m = /^(#{1,6})\s+(.*?)\s*#*$/.exec(l))) { out.push(el("h" + Math.min(6, m[1].length + 1), {}, inline(m[2], dir))); i++; continue }
    if (/^\s*([-*_])(\s*\1){2,}\s*$/.test(l)) { out.push(el("hr")); i++; continue }
    if (l.startsWith(">")) { const body = []; while (i < lines.length && lines[i].startsWith(">")) body.push(lines[i++].replace(/^> ?/, "")); out.push(el("blockquote", {}, prose(body.join(LF), dir))); continue }
    if (/^\s*\|/.test(l) && /^\s*\|?[\s:|-]+$/.test(lines[i + 1] || "")) { const cut = (x) => x.trim().replace(/^\||\|$/g, "").split("|"), t = el("table", {}, el("tr", {}, cut(l).map((c) => el("th", {}, inline(c.trim(), dir))))); i += 2; while (i < lines.length && /^\s*\|/.test(lines[i])) t.append(el("tr", {}, cut(lines[i++]).map((c) => el("td", {}, inline(c.trim(), dir))))); out.push(el("div", { class: "table" }, t)); continue }
    if ((m = /^(\s*)([-*+]|\d+[.)])\s+/.exec(l))) {
      const list = el(/\d/.test(m[2]) ? "ol" : "ul"), deep = m[1].length
      while (i < lines.length && (m = /^(\s*)([-*+]|\d+[.)])\s+(.*)$/.exec(lines[i])) && m[1].length >= deep) {
        const body = [m[3]], inset = m[1].length + m[2].length + 1; i++
        while (i < lines.length && lines[i].trim() && (/^\s*/.exec(lines[i])[0].length >= Math.min(inset, m[1].length + 2) || !starts(lines[i]))) body.push(lines[i++].slice(Math.min(inset, /^\s*/.exec(lines[i - 1])[0].length)))
        const tick = /^\[([ xX])\]\s+/.exec(body[0]); if (tick) body[0] = body[0].slice(tick[0].length)
        const kids = prose(body.join(LF), dir); if (kids[0] && kids[0].tagName === "P") kids.splice(0, 1, ...kids[0].childNodes)
        list.append(el("li", { class: tick ? "ticked" : "" }, tick ? el("input", { type: "checkbox", disabled: true, checked: tick[1] !== " " }) : null, kids))
        while (i < lines.length && !lines[i].trim() && /^\s*([-*+]|\d+[.)])\s/.test(lines[i + 1] || "")) i++
      }
      out.push(list); continue
    }
    const body = [l]; i++
    while (i < lines.length && lines[i].trim() && !starts(lines[i])) body.push(lines[i++])
    out.push(el("p", {}, inline(body.join(" "), dir)))
  }
  return out
}

function findFiles(dir, q) {
  const box = el("div", { class: "list" }); dialog("Files like “" + q + "”", box)
  fill(box, async () => { const r = best(await filesIn(dir), q.toLowerCase()).slice(0, 100); return r.length ? r.map((f) => el("button", { class: "row", onclick: (e) => { e.target.closest("dialog").close(); go(fileAt(under(dir, f))) } }, sign("file"), el("span", {}, el("b", { text: leaf(f) }), el("small", { text: f })))) : empty("No file here is called that, or this isn't in a repository.") })
}
function findText(dir) {
  const list = el("div", { class: "list" }), input = el("input", { type: "search", "aria-label": "Find in files", placeholder: "Find in files", autocapitalize: "off", autocorrect: "off", spellcheck: "false", enterkeyhint: "search" }), d = dialog("Find in " + leaf(dir), el("form", { onsubmit: (e) => {
    e.preventDefault(); const q = input.value; if (!q) return
    input.blur(); fill(list, async () => {
      const r = await run(["git", "-c", "core.quotePath=false", "grep", "--untracked", "-n", "-z", "-I", "-i", "-F", "--max-count=20", "-e", q], dir, 30000)
      if (r.code > 1) throw new Error(/not a git/.test(r.err) ? "Finding in files works in a repository." : r.err.trim() || "git grep failed.")
      const hits = r.out.split(LF).filter(Boolean).slice(0, 300).map((l) => l.split("\0")); let last = ""
      if (!hits.length) return empty("Nothing has “" + q + "” in it.")
      return hits.flatMap(([f, n, s]) => { const head = f !== last ? el("h3", { text: f }) : null; last = f; return [head, el("button", { class: "row", onclick: () => { d.close(); go(fileAt(under(dir, f), n)) } }, el("small", { class: "number", text: n }), el("span", {}, el("b", { class: "mono", text: (s || "").trim().slice(0, 200) })))] })
    })
  } }, input, list)); input.focus()
}
