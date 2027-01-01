// Notices, sheets that come up from below, questions and forms.
function toast(text, act, go) {
  const t = el("div", { class: "toast" }, el("span", { text }), act ? el("button", { class: "quiet", text: act, onclick: () => { t.remove(); go() } }) : null)
  $("toasts").replaceChildren(t)
  setTimeout(() => t.remove(), 6000)
}
function failed(e) { if (!(e instanceof Unpaired)) toast(offline(e) ? "No connection to " + machine() + "." : e.message) }
// Runs something that a press asked for; what goes wrong is said.
async function doing(work, done) { try { const v = await work(); if (done) toast(done); return v === undefined ? true : v } catch (e) { failed(e); return undefined } }

function dialog(title, body, kind) {
  const d = el("dialog", { class: kind || "sheet", "aria-label": title }, el("div", { class: "grip", "aria-hidden": "true" }), title ? el("h2", { text: title }) : null, body)
  d.addEventListener("close", () => d.remove())
  // Beside the box is a way out, but not out of a form or a question.
  if (!kind || kind === "sheet") d.addEventListener("click", (e) => { if (e.target === d) d.close() })
  document.body.append(d); d.showModal()
  return d
}

// Things to choose from: { icon, label, more, go, bad, on }.
function menu(title, items) {
  const list = el("div", { class: "list" }), d = dialog(title, list)
  for (const i of items.filter(Boolean)) list.append(i.head ? el("h3", { text: i.head }) : el("button", { class: "row" + (i.bad ? " bad" : ""), onclick: () => { d.close(); i.go() }, disabled: i.off }, i.icon ? sign(i.icon) : null, el("span", {}, el("b", { text: i.label }), i.more ? el("small", { text: i.more }) : null), i.on ? sign("check") : null))
  return d
}

// A question; what keeps things as they are has the focus.
function sure(title, text, verb, bad) {
  return new Promise((done) => {
    let yes = false
    const no = el("button", { text: "Cancel", autofocus: true, onclick: () => d.close() })
    const d = dialog(title, el("div", { class: "ask" }, el("p", { text }), el("div", { class: "buttons" }, no, el("button", { class: bad ? "loss" : "go", text: verb, onclick: () => { yes = true; d.close() } }))), "box")
    d.addEventListener("close", () => done(yes)); no.focus()
  })
}

// A form: fields are { name, label, value, kind: text | area | choice | tick, choices, hint }. `send` may fail; then it stays open.
function form(title, fields, verb, send) {
  const said = el("p", { class: "bad", role: "alert", hidden: true }), inputs = {}
  const rows = fields.filter(Boolean).map((f) => {
    let i
    if (f.kind === "choice") i = el("select", {}, f.choices.map((c) => el("option", { value: c[0], text: c[1], selected: c[0] === f.value })))
    else if (f.kind === "tick") i = el("input", { type: "checkbox", checked: f.value })
    else if (f.kind === "area") i = el("textarea", { rows: 4, value: f.value || "" })
    else i = el("input", { type: f.type || "text", value: f.value || "", autocapitalize: "off", autocorrect: "off", autocomplete: "off", spellcheck: "false", placeholder: f.place })
    inputs[f.name] = i
    return el("label", { class: f.kind === "tick" ? "tick" : "" }, el("span", { text: f.label }), i, f.hint ? el("small", { text: f.hint }) : null)
  })
  const go = el("button", { class: "go", text: verb, type: "submit" })
  const d = dialog(title, el("form", { onsubmit: async (e) => {
    e.preventDefault(); said.hidden = true; go.disabled = true
    const v = {}
    for (const k in inputs) v[k] = inputs[k].type === "checkbox" ? inputs[k].checked : inputs[k].value
    try { await send(v); d.close() } catch (x) { said.textContent = offline(x) ? "No connection to " + machine() + ". Nothing was lost; try again." : x.message; said.hidden = false } finally { go.disabled = false }
  } }, rows, said, el("div", { class: "buttons" }, el("button", { type: "button", text: "Cancel", onclick: () => d.close() }), go)), "box")
  const first = d.querySelector("input:not([type=checkbox]), textarea"); if (first) { first.focus(); if (first.select) first.select() }
  return d
}

async function copy(text, what) {
  try { await navigator.clipboard.writeText(text); toast((what || "It") + " was copied.") } catch (e) {
    // Without HTTPS the browser has no clipboard for pages: the text is there to be copied by hand.
    const area = el("textarea", { rows: 8, readonly: true, value: text }); dialog("Copy this", area); area.select()
  }
}

// Shows what a page is made of once it is there, and the reason when it isn't.
async function fill(node, work) {
  const wait = setTimeout(() => node.replaceChildren(el("p", { class: "note", text: "Loading…" })), 800)
  try { const v = await work(); clearTimeout(wait); node.replaceChildren(...[v].flat(3).filter(Boolean)) } catch (e) {
    clearTimeout(wait)
    if (!(e instanceof Unpaired)) node.replaceChildren(el("div", { class: "note" }, el("p", { class: "bad", role: "alert", text: offline(e) ? "No connection to " + machine() + "." : e.message }), el("button", { text: "Try Again", onclick: () => fill(node, work) })))
  }
}
const empty = (text, button) => el("div", { class: "note" }, el("p", { text }), button)

// Colors: those of ttb's own theme as the window last had it, or one of our own two.
const OWN = { dark: { back: "#15171c", front: "#d6dae2", accent: "#7fb4ca", ansi: "23262e e06b74 8fbf7f d9b26a 6ea3e0 b58ad6 5fb8b8 c3c8d2 5b6170 f0868e a9d698 ebc886 8dbbf0 caa5e6 7fd0d0 f1f3f7" }, light: { back: "#fbfbfa", front: "#2b2f36", accent: "#2f6f9f", ansi: "2b2f36 b3303b 3d7a35 8a6100 2f62b0 84489f 1f7a7a 6d737d 8b919b c94651 4d8d44 9c7212 4374c4 985bb3 2f8c8c 4a4f58" } }
const hex = (n) => "#" + n.toString(16).padStart(6, "0")
const bright = (c) => { const n = parseInt(c.slice(1), 16); return ((n >> 16) * 299 + (n >> 8 & 255) * 587 + (n & 255) * 114) / 255000 }
let colors = null
const dusk = matchMedia("(prefers-color-scheme: dark)")
function paint() {
  let look = null
  try { look = JSON.parse(localStorage.getItem("look")) } catch (e) { /* None yet. */ }
  const dark = kept.theme === "dark" || (kept.theme !== "light" && dusk.matches), own = dark ? OWN.dark : OWN.light
  const t = kept.theme === "ttb" && look && look.length === 19 ? { back: hex(look[0]), front: hex(look[1]), ansi: look.slice(3).map(hex) } : { ...own, ansi: own.ansi.split(" ").map((c) => "#" + c) }
  const isDark = bright(t.back) < 0.5, root = document.documentElement, set = (k, v) => root.style.setProperty(k, v)
  root.style.colorScheme = isDark ? "dark" : "light"
  // The accent of a theme isn't told. Ours are known; of others its blue, or the brighter one where that is too dark, comes closest.
  const ours = Object.values(OWN).find((o) => o.back === t.back && t.ansi.map((c) => c.slice(1)).join(" ") === o.ansi), accent = (ours && ours.accent) || (isDark && bright(t.ansi[4]) < 0.45 ? t.ansi[12] : t.ansi[4])
  set("--back", t.back); set("--text", t.front); set("--accent", accent); set("--on", bright(accent) > 0.5 ? "#101216" : "#ffffff")
  set("--bad", t.ansi[isDark ? 9 : 1]); set("--good", t.ansi[isDark ? 10 : 2]); set("--warn", t.ansi[isDark ? 11 : 3]); set("--deep", isDark ? "#000" : t.front)
  colors = t.ansi
  requestAnimationFrame(() => { const m = document.querySelector("meta[name=theme-color]"); m.content = isDark ? mixed(t.back, "#000000", 0.25) : mixed(t.back, t.front, 0.05) })
}
function mixed(a, b, part) { const x = parseInt(a.slice(1), 16), y = parseInt(b.slice(1), 16); return hex([16, 8, 0].reduce((n, s) => n * 256 + Math.round((x >> s & 255) * (1 - part) + (y >> s & 255) * part), 0)) }
dusk.addEventListener("change", paint)
function wear(look) { const s = JSON.stringify(look); if (look && look.length === 19 && s !== localStorage.getItem("look")) { localStorage.setItem("look", s); paint(); return true } return false }
