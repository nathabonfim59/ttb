---
layout: null
---
// The themes of the program for the site, made into colors the way gui/skin.blood does it, and the lists of the status bar.
const themes = { {% for t in site.data.themes %}{{ t.id }}: {{ t | jsonify }},
{% endfor %} }
const root = document.documentElement, box = document.getElementById("theme")
const parts = c => [1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16))
const mixed = (a, b, part) => { const y = parts(b); return "#" + parts(a).map((v, i) => Math.round(v + (y[i] - v) * part / 100).toString(16).padStart(2, "0")).join("") }
const light = c => parts(c).map(v => (v /= 255) <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4).reduce((n, v, i) => n + v * [.2126, .7152, .0722][i], 0)
const contrast = (a, b) => { const [x, y] = [light(a), light(b)].sort((m, n) => n - m); return (x + .05) / (y + .05) }
// `c`, moved towards the text until it can be read on the back.
const clear = (c, back, text, least) => { for (let i = 0; i < 100; i += 5) { const m = mixed(c, text, i); if (contrast(m, back) >= least) return m } return text }

const vars = t => {
  const [back, text, accent, red, green, yellow, blue, magenta, cyan] = t.colors
  // The accent fills the main button, with whichever reads better on it. Where neither does, white on a darker accent.
  let on = contrast(back, accent) > contrast(text, accent) ? back : text, fill = accent
  if (contrast(on, accent) < 4.5) { on = "#ffffff"; fill = clear(accent, on, "#000000", 4.5) }
  // The marked row is weaker where text on it would be hard to read.
  let held = t.marked ?? mixed(back, accent, 24)
  for (let i = 90; i > 30 && contrast(text, held) < 4.5; i -= 10) held = mixed(back, t.marked ?? mixed(back, accent, 24), i)
  const out = { back, text, accent, on, fill, held, link: clear(accent, back, text, 4.5), muted: clear(mixed(back, text, 76), mixed(back, mixed(text, accent, 45), 6), text, 4.6) }
  for (const [k, c] of Object.entries({ red, green, yellow, blue, magenta, cyan })) out[k] = clear(c, back, text, 4.5)
  if (t.frame) out.frame = t.frame
  if (t.lines) out.line = t.lines
  return Object.fromEntries(Object.entries(out).map(([k, v]) => ["--" + k, v]))
}
// Pictures come in light and dark; the one that goes with the theme is shown.
const wear = t => {
  root.removeAttribute("style"); delete root.dataset.kind
  if (t) { root.dataset.kind = t.kind; for (const [k, v] of Object.entries(vars(t))) root.style.setProperty(k, v) }
  for (const s of document.querySelectorAll("picture source")) s.media = !t ? "(prefers-color-scheme: dark)" : t.kind == "dark" ? "all" : "not all"
}
let kept = null
try { kept = JSON.parse(localStorage.getItem("theme"))?.id ?? null } catch { }
if (!themes[kept]) kept = null
const all = [...box.querySelectorAll("button")], word = box.querySelector("summary span"), plain = word.textContent
const tell = () => { all.forEach(b => b.setAttribute("aria-pressed", b.dataset.id == (kept ?? ""))); word.textContent = kept ? themes[kept].name : plain }
wear(themes[kept]); tell(); box.hidden = false
// As in the program, going through the list shows each one; Enter or a click keeps it, Esc has the old one back.
for (const b of all) {
  b.onfocus = () => { if (b.matches(":focus-visible")) wear(themes[b.dataset.id]) }
  b.onclick = () => {
    kept = b.dataset.id || null; wear(themes[kept]); tell(); box.open = false; box.firstElementChild.focus()
    try { kept ? localStorage.setItem("theme", JSON.stringify({ id: kept, kind: themes[kept].kind, vars: vars(themes[kept]) })) : localStorage.removeItem("theme") } catch { }
  }
}
box.addEventListener("toggle", () => { if (!box.open) wear(themes[kept]) })

for (const pop of document.querySelectorAll(".pop")) {
  const rows = [...pop.querySelectorAll(".box > *")]
  addEventListener("click", e => { if (!pop.contains(e.target)) pop.open = false })
  pop.addEventListener("focusout", e => { if (e.relatedTarget && !pop.contains(e.relatedTarget)) pop.open = false })
  pop.addEventListener("keydown", e => {
    if (e.key == "Escape" && pop.open) { pop.open = false; pop.firstElementChild.focus() }
    const step = { ArrowDown: 1, ArrowUp: -1 }[e.key]
    if (!step || !pop.open) return
    e.preventDefault()
    const at = rows.indexOf(document.activeElement)
    rows[at < 0 ? Math.max(0, rows.findIndex(r => r.matches("[aria-pressed=true], [aria-current]"))) : (at + step + rows.length) % rows.length].focus()
  })
}

// Once, to somebody who has read for a while and never opened the themes, a notice says that they are there. It looks as
// those of the program do and goes away by itself like them. Without storage it would come on every page, so it doesn't.
const notice = document.querySelector(".notice"), READ = 45, STAYS = 20
const read = v => { try { if (v != null) localStorage.setItem("theme-notice", v); return localStorage.getItem("theme-notice") ?? "0" } catch { return "seen" } }
const point = () => { const b = box.getBoundingClientRect(), n = notice.getBoundingClientRect(); notice.style.setProperty("--at", b.left + b.width / 2 - n.left + "px") }
const hide = () => { notice.hidden = true; removeEventListener("resize", point) }
if (kept) read("seen")
box.addEventListener("toggle", () => { if (box.open) { read("seen"); hide() } })
let left = STAYS
const ticks = setInterval(() => {
  if (document.hidden) return
  if (!notice.hidden) { if (!notice.matches(":hover, :focus-within") && !--left) { hide(); clearInterval(ticks) } return }
  const so = read()
  if (so == "seen") return clearInterval(ticks)
  if (+so < READ) return read(+so + 1)
  // Not in the middle of something else.
  if (document.querySelector("dialog[open], .pop[open]") || document.activeElement.matches("input, .win *")) return
  read("seen"); notice.hidden = false; point(); addEventListener("resize", point)
}, 1000)
const [choose, later] = notice.querySelectorAll("button")
choose.onclick = e => { e.stopPropagation(); hide(); box.open = true; (all.find(b => b.getAttribute("aria-pressed") == "true") ?? all[0]).focus() }
later.onclick = hide
