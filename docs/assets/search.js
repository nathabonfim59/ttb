// Ctrl+K: searches the manual by section. The text comes from the pages themselves when the dialog first opens.
const mac = /Mac|iPhone|iPad/.test(navigator.platform), make = (tag, props = {}, ...inside) => { const e = Object.assign(document.createElement(tag), props); e.append(...inside); return e }
const button = document.getElementById("search"), key = button.querySelector("kbd")
key.textContent = mac ? "⌘K" : "Ctrl K"; button.setAttribute("aria-keyshortcuts", mac ? "Meta+K" : "Control+K"); button.hidden = false

const field = make("input", { type: "text", placeholder: "Search the docs", autocomplete: "off", spellcheck: false })
const list = make("div", { id: "found" }), said = make("p", { className: "said" })
const box = make("dialog", { className: "search" }, make("div", { className: "ask" }, field, make("button", { type: "button", textContent: "Close", onclick: () => box.close() })), list, said)
for (const [k, v] of Object.entries({ role: "combobox", "aria-label": "Search the docs", "aria-controls": "found", "aria-expanded": "true", "aria-autocomplete": "list" })) field.setAttribute(k, v)
box.setAttribute("aria-label", "Search the docs"); list.setAttribute("role", "listbox"); list.setAttribute("aria-label", "Results"); said.setAttribute("role", "status")
document.body.append(box)

// Every page as its sections: { page, title, href, text }, the first one being what is above the first heading.
let parts, loading
const load = () => loading ??= Promise.all([...document.querySelectorAll("footer nav a")].filter(a => a.origin == location.origin).map(async a => {
  const r = await fetch(a.href); if (!r.ok) throw r.status
  const main = new DOMParser().parseFromString(await r.text(), "text/html").getElementById("text"), out = []
  main.querySelectorAll(".here, .turn, h1").forEach(e => e.remove())
  let part = { page: a.textContent, title: "", href: a.href, text: "" }; out.push(part)
  for (const e of main.children) {
    if (/^H[23]$/.test(e.tagName)) out.push(part = { page: a.textContent, title: e.textContent.trim(), href: `${a.href}#${e.id}`, text: "" })
    else part.text += " " + (e.matches("table, ul, ol, dl") ? [...e.querySelectorAll("tr, li, dt, dd")].map(x => [...x.children].some(c => /^T[DH]$/.test(c.tagName)) ? [...x.children].map(c => c.textContent).join(": ") : x.textContent).join(" · ") : e.textContent)
  }
  for (const p of out) p.text = p.text.replace(/\s+/g, " ").trim()
  return out
})).then(all => { parts = all.flat() }).catch(() => { loading = null; said.textContent = "The pages couldn't be loaded. Try again." })

// Every word has to be there; the heading counts more than the page's name, and that more than the text.
const score = (p, words) => {
  const title = p.title.toLowerCase(), page = p.page.toLowerCase(), text = p.text.toLowerCase(); let n = 0
  for (const w of words) {
    const at = title.indexOf(w), inPage = page.includes(w), inText = text.includes(w)
    if (at < 0 && !inPage && !inText) return 0
    n += (at == 0 ? 12 : at > 0 ? (title[at - 1] == " " ? 10 : 6) : 0) + (inPage ? (p.title ? 2 : 11) : 0) + (inText ? 1 : 0)
  }
  return n + (text.includes(words.join(" ")) ? 2 : 0)
}
const marked = (text, words) => {
  const hit = new RegExp(`(${words.map(w => w.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")).join("|")})`, "gi")
  return text.split(hit).map((s, i) => i % 2 ? make("mark", {}, s) : s)
}
const around = (text, words) => {
  const low = text.toLowerCase(), hits = words.map(w => low.indexOf(w)).filter(i => i >= 0), from = Math.max(0, (hits.length ? Math.min(...hits) : 0) - 50)
  const start = from ? text.indexOf(" ", from) + 1 : 0
  return (start ? "… " : "") + text.slice(start, start + 170) + (text.length > start + 170 ? " …" : "")
}

let now = 0
const pick = i => {
  const all = [...list.children]; now = all.length ? (i + all.length) % all.length : 0
  all.forEach((e, j) => e.setAttribute("aria-selected", j == now))
  if (all[now]) { field.setAttribute("aria-activedescendant", all[now].id); all[now].scrollIntoView({ block: "nearest" }) } else field.removeAttribute("aria-activedescendant")
}
const show = () => {
  if (!parts) return
  const words = field.value.toLowerCase().split(/\s+/).filter(Boolean)
  const found = words.length ? parts.map(p => [score(p, words), p]).filter(x => x[0]).sort((a, b) => b[0] - a[0]).slice(0, 20).map(x => x[1]) : parts.filter(p => !p.title)
  list.replaceChildren(...found.map((p, i) => {
    const a = make("a", { href: p.href, id: `found-${i}`, tabIndex: -1, onclick: () => box.close(), onpointermove: () => { if (now != i) pick(i) } }, make("b", {}, ...(words.length ? marked(p.title || p.page, words) : [p.page])))
    a.setAttribute("role", "option")
    if (p.title) a.append(make("small", {}, p.page))
    if (words.length) a.append(make("span", {}, ...marked(around(p.text, words), words)))
    return a
  }))
  said.textContent = found.length ? "" : `Nothing about “${field.value.trim()}”.`
  list.scrollTop = 0; pick(0)
}
const open = async () => {
  if (box.open) return
  box.showModal(); field.select()
  if (!parts) said.textContent = "Loading the pages…"
  await load(); show()
}
button.onclick = open; field.oninput = show
box.onclick = e => { if (e.target == box) box.close() }
field.onkeydown = e => {
  if (e.isComposing) return
  if (e.key == "ArrowDown" || e.key == "ArrowUp") { e.preventDefault(); pick(now + (e.key == "ArrowDown" ? 1 : -1)) }
  else if (e.key == "Enter") { e.preventDefault(); list.children[now]?.click() }
}
addEventListener("keydown", e => {
  if (e.key.toLowerCase() != "k" || !(mac ? e.metaKey : e.ctrlKey) || e.altKey || e.shiftKey) return
  e.preventDefault(); box.open ? box.close() : open()
})
