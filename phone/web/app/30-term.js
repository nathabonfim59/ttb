// A terminal on a small screen: what the pane shows, scrolling back, touches, and typing into it.
const WIDE = /[\u1100-\u115f\u2e80-\u303e\u3041-\ua4cf\uac00-\ud7a3\uf900-\ufaff\ufe30-\ufe6f\uff00-\uff60\uffe0-\uffe6\u{1f300}-\u{1f64f}\u{1f680}-\u{1f6ff}\u{1f900}-\u{1faff}\u{20000}-\u{3fffd}]/u
const LINK = /https?:\/\/[^\s"'<>`│]+[^\s"'<>`│.,;:!?)\]}]/g
const cellsOf = (c) => WIDE.test(c) ? 2 : 1

function hue(c, other) {
  if (!c) return other
  const n = c % 16777216
  if (c >= 33554432) return hex(n)
  if (n < 16) return colors[n]
  if (n > 231) return hex((8 + (n - 232) * 10) * 65793)
  const k = n - 16, f = (x) => x ? 55 + x * 40 : 0
  return "rgb(" + f(Math.floor(k / 36)) + "," + f(Math.floor(k / 6) % 6) + "," + f(k % 6) + ")"
}

// One row, from runs of [text, front, back, looks]. Wide letters get two cells whatever the font thinks of them.
function drawnRow(row, cursor) {
  const line = el("div", { class: "line" }); let col = 0
  const whole = row.map((r) => r[0]).join(""), links = []
  for (const m of whole.matchAll(LINK)) links.push([m.index, m.index + m[0].length, m[0]])
  let at = 0
  for (const [text, fg, bg, attr] of row) {
    let a = hue(fg, ""), b = hue(bg, "")
    if (attr & 32) { const t = a || "var(--text)"; a = b || "var(--back)"; b = t }
    let run = "", link = null
    const put = (s, kind) => {
      if (!s) return
      const e = link ? el("a", { href: link, target: "_blank", rel: "noopener noreferrer", text: s }) : el("span", { text: s }), css = e.style
      if (a) css.color = a; if (b) css.background = b
      if (attr & 1) css.fontWeight = "bold"; if (attr & 2) css.opacity = ".7"; if (attr & 4) css.fontStyle = "italic"
      if (attr & 136) css.textDecoration = (attr & 8 ? "underline " : "") + (attr & 128 ? "line-through" : ""); if (attr & 64) css.visibility = "hidden"
      if (kind) e.className = kind
      line.append(e)
    }
    // Marks that lie on the letter before them stay with it.
    for (const c of text.match(/\P{M}[\p{M}\u200d\ufe0f]*|\p{M}+/gu) || []) {
      const wide = cellsOf(c), here = cursor >= col && cursor < col + wide, l = links.find((x) => at >= x[0] && at < x[1]), to = l ? l[2] : null
      if (to !== link) { put(run); run = ""; link = to }
      if (here || wide === 2) { put(run); run = ""; put(c, (wide === 2 ? "two" : "") + (here ? " cursor" : "")) } else run += c
      col += wide; at += c.length
    }
    put(run)
  }
  if (cursor >= col) { if (cursor > col) line.append(" ".repeat(cursor - col)); line.append(el("span", { class: "cursor", text: " " })) }
  return line
}

// All panes that are on the screen are asked for together: a browser only has few connections to one place.
const watched = new Set()
let looking = null
async function lookAll() {
  while (watched.size && !document.hidden && token) {
    looking = new AbortController()
    const timer = setTimeout(() => looking && looking.abort(), 30000), all = [...watched].slice(0, 16)
    try {
      const v = await ask("/api/screens", { panes: all.map((t) => t.pane + ":" + t.back + ":" + t.mark).join(",") }, undefined, looking.signal)
      reached(true)
      for (const s of v ? v.screens : []) { const t = all[s.at]; if (t && watched.has(t)) t.take(s) }
      // Something is marked there, so it stays as it is for a while.
      if (all.some((t) => t.still())) await sleep(400)
    } catch (e) {
      if (e instanceof Unpaired) break
      if (e.name !== "AbortError") { reached(!offline(e)); await sleep(1500) }
    } finally { clearTimeout(timer) }
  }
  looking = null
}
function lookAgain() { if (looking) looking.abort(); else lookAll() }
document.addEventListener("visibilitychange", () => { if (!document.hidden) lookAgain(); else if (looking) looking.abort() })

const textSize = () => kept.size || (innerWidth >= 760 ? 13 : 12)

// So many rows above the screen are always there: without them there is nothing a finger could pull at.
const ABOVE = 60

class Term {
  // `small` shows only the last rows, as in the inbox.
  constructor(pane, options) {
    Object.assign(this, { pane, back: 0, mark: "", rows: [], lines: [], view: null, old: 0, asleep: false }, options)
    if (!this.small) this.back = ABOVE
    this.node = el("div", { class: "screen" + (this.small ? " small" : ""), tabindex: "0", role: "group", "aria-label": "Terminal" })
    this.page = el("div", { class: "page" }); this.node.append(this.page)
    this.low = el("button", { class: "low", "aria-label": "To the end", hidden: true, onclick: () => this.toEnd() }, sign("down"))
    this.box = el("div", { class: "term" }, this.node, this.low)
    this.node.style.fontSize = textSize() + "px"
    this.node.addEventListener("scroll", () => this.scrolled(), { passive: true })
    this.node.addEventListener("keydown", (e) => this.key(e))
    this.node.addEventListener("paste", (e) => { e.preventDefault(); const f = [...e.clipboardData.files]; if (f.length) this.give(f); else this.paste(e.clipboardData.getData("text")) })
    this.touches()
  }
  start() { if (!watched.has(this)) { watched.add(this); lookAgain() } }
  stop() { if (watched.delete(this)) lookAgain() }
  send(s) { this.toEnd(); return type(this.pane, s) }
  paste(s) { if (s) this.send(pasted(s, this.view && this.view.paste)) }
  // The size of a cell in pixels.
  cell() {
    if (this.sized && this.sized[2] === this.node.style.fontSize) return this.sized
    const s = el("span", { text: "0".repeat(40) }), d = el("div", { class: "line" }, s)
    this.page.append(d); const w = s.getBoundingClientRect().width / 40, h = d.getBoundingClientRect().height; d.remove()
    if (!w) return [8, 15]
    return this.sized = [w, h, this.node.style.fontSize]
  }
  atEnd() { return this.node.scrollHeight - this.node.scrollTop - this.node.clientHeight < 30 }
  toEnd() { this.node.scrollTop = this.node.scrollHeight }
  still() { const s = document.getSelection(); return s && !s.isCollapsed && this.page.contains(s.anchorNode) }
  take(s) {
    if (s.mark === "gone") { this.mark = "gone"; if (this.gone) this.gone(); return }
    if (this.still()) return
    this.mark = s.mark; this.draw(s.screen)
  }
  draw(v) {
    const was = this.view, end = !was || this.atEnd(), high = this.node.scrollHeight, top = this.node.scrollTop
    if (wear(v.look)) this.lines = []
    this.view = v
    const at = v.cursor ? v.rows.length - v.size[0] + v.cursor[0] : -1, rows = this.small ? this.lastOf(v, at) : v.rows, skip = v.rows.length - rows.length
    const more = was ? rows.length - this.lines.length : 0
    // When more of what was before came, the rows that are there move down; only rows that differ are made anew.
    if (more > 50) for (let i = 0; i < more; i++) { const d = el("div"); this.page.prepend(d); this.lines.unshift({ said: null, node: d }) }
    rows.forEach((r, i) => {
      const c = i + skip === at ? v.cursor[1] : -1, said = JSON.stringify(r) + c, had = this.lines[i]
      if (had && had.said === said) return
      const node = drawnRow(r, c)
      if (had) had.node.replaceWith(node); else this.page.append(node)
      this.lines[i] = { said, node }
    })
    while (this.lines.length > rows.length) this.lines.pop().node.remove()
    if (end) this.toEnd()
    else if (more > 50) this.node.scrollTop = top + this.node.scrollHeight - high
    // What one reads stays where it is while the program goes on printing.
    else if (was && v.old > was.old) this.node.scrollTop = top - (v.old - was.old) * this.cell()[1]
    if (this.drawn) this.drawn(v, was)
  }
  lastOf(v, at) { let n = v.rows.length; while (n > 1 && !v.rows[n - 1].length && n - 1 > at) n--; return v.rows.slice(Math.max(0, n - 14), n) }
  scrolled() {
    const end = this.atEnd()
    this.low.hidden = end || !!this.small
    if (this.small || !this.view) return
    // At the top there is more of what was before; back at the end it isn't needed.
    if (this.node.scrollTop < 200 && this.back < Math.min(5000, this.view.old) && this.view.rows.length >= this.view.size[0] + Math.min(this.back, this.view.old)) this.reach(this.back + 400)
    else if (end && this.back > 900) this.reach(ABOVE)
  }
  reach(back) { this.back = Math.min(5000, back); this.mark = ""; lookAgain() }
  // Goes to a row, counted from the end of everything.
  async show(fromEnd) {
    this.reach(Math.max(this.back, fromEnd + 20))
    for (let i = 0; i < 40 && this.lines.length < Math.min(fromEnd, this.view.old); i++) await sleep(50)
    const l = this.lines[this.lines.length - fromEnd]
    if (l) { l.node.scrollIntoView({ block: "center" }); l.node.classList.add("found"); setTimeout(() => l.node.classList.remove("found"), 2000) }
  }
  text() { return this.lines.map((l) => l.node.textContent.trimEnd()).join(LF).trim() }
  // Which cell of the pane a touch is on, from 1.
  spot(e) {
    const r = this.page.getBoundingClientRect(), [w, h] = this.cell(), v = this.view
    const col = Math.floor((e.clientX - r.left) / w) + 1, row = Math.floor((e.clientY - r.top) / h) + 1 - (this.lines.length - v.size[0])
    return row < 1 || row > v.size[0] || col < 1 || col > v.size[1] ? null : [col, row]
  }
  wheel(up, e) {
    const at = this.spot(e) || [1, 1]
    if (this.view.mouse) type(this.pane, ESC + "[<" + (up ? 64 : 65) + ";" + at[0] + ";" + at[1] + "M")
    else type(this.pane, ESC + (this.view.app_keys ? "O" : "[") + (up ? "A" : "B"))
  }
  touches() {
    const n = this.node, down = new Map(); let first = null, pinch = null, left = 0
    const own = () => this.view && !this.small && (this.view.alt || this.view.mouse) && n.scrollHeight <= n.clientHeight + 4
    n.addEventListener("pointerdown", (e) => {
      down.set(e.pointerId, e); left = 0
      first = down.size === 1 ? { x: e.clientX, y: e.clientY, at: e.timeStamp, last: e.clientY } : null
      if (down.size === 2) { const [a, b] = [...down.values()]; pinch = { far: Math.hypot(a.clientX - b.clientX, a.clientY - b.clientY), size: parseFloat(n.style.fontSize) } }
    })
    n.addEventListener("pointermove", (e) => {
      if (!down.has(e.pointerId)) return
      down.set(e.pointerId, e)
      if (pinch && down.size === 2) {
        const [a, b] = [...down.values()], size = Math.round(Math.min(28, Math.max(6, pinch.size * Math.hypot(a.clientX - b.clientX, a.clientY - b.clientY) / pinch.far)) * 2) / 2
        if (size !== parseFloat(n.style.fontSize)) { n.style.fontSize = size + "px"; keep("size", size) }
      } else if (first && own() && e.pointerType !== "mouse") {
        // A program that fills the screen scrolls by itself, so it gets what a wheel would say.
        left += e.clientY - first.last; first.last = e.clientY
        const h = this.cell()[1] * 1.5
        while (Math.abs(left) > h) { this.wheel(left > 0, e); left -= Math.sign(left) * h }
      }
    })
    const up = (e) => {
      down.delete(e.pointerId)
      if (pinch && down.size < 2) { pinch = null; first = null; if (this.resized) this.resized() }
      const f = first; first = null
      if (e.type !== "pointerup" || !f || !this.view || this.still() || e.timeStamp - f.at > 350 || Math.hypot(e.clientX - f.x, e.clientY - f.y) > 10 || e.target.closest("a")) return
      if (this.tapped) this.tapped()
      const at = this.view.mouse && !this.small ? this.spot(e) : null
      if (!at) return
      type(this.pane, ESC + "[<0;" + at.join(";") + "M" + ESC + "[<0;" + at.join(";") + "m")
      const r = n.getBoundingClientRect(), dot = el("i", { class: "tap", style: "left:" + (e.clientX - r.left) + "px;top:" + (e.clientY - r.top) + "px" })
      this.box.append(dot); setTimeout(() => dot.remove(), 450)
    }
    n.addEventListener("pointerup", up); n.addEventListener("pointercancel", up)
    n.addEventListener("touchmove", (e) => { if (e.touches.length > 1 || own()) e.preventDefault() }, { passive: false })
    n.addEventListener("wheel", (e) => { if (own() && e.deltaY) { e.preventDefault(); this.wheel(e.deltaY < 0, e) } }, { passive: false })
  }
  // A real keyboard, as on a tablet.
  key(e) {
    if (e.isComposing || e.metaKey || e.target !== this.node) return
    if (e.ctrlKey && e.shiftKey && "CV".includes(e.key.toUpperCase())) return
    if (e.ctrlKey && e.key === "c" && this.still()) return
    const s = keyText(e.key, { ctrl: e.ctrlKey, alt: e.altKey, shift: e.shiftKey }, this.view && this.view.app_keys)
    if (s) { e.preventDefault(); this.send(s) }
  }
  // The size that fills what there is of the screen without the keyboard.
  fits() {
    const [w, h] = this.cell(), high = Math.max(this.node.clientHeight, this.node.clientHeight + (keyboardHigh || 0))
    return { rows: Math.max(5, Math.floor((high - 12) / h)), cols: Math.max(20, Math.floor((this.node.clientWidth - 12) / w)) }
  }
}

// What a key says to a program. Names are those of the browser.
const MOVES = { ArrowUp: "A", ArrowDown: "B", ArrowRight: "C", ArrowLeft: "D", Home: "H", End: "F" }, FAR = { PageUp: 5, PageDown: 6, Delete: 3, Insert: 2, F5: 15, F6: 17, F7: 18, F8: 19, F9: 20, F10: 21, F11: 23, F12: 24 }, NEAR = { F1: "P", F2: "Q", F3: "R", F4: "S" }
function keyText(key, held, app) {
  const m = 1 + (held.shift ? 1 : 0) + (held.alt ? 2 : 0) + (held.ctrl ? 4 : 0)
  if (MOVES[key]) return m > 1 ? ESC + "[1;" + m + MOVES[key] : ESC + (app ? "O" : "[") + MOVES[key]
  if (FAR[key]) return ESC + "[" + FAR[key] + (m > 1 ? ";" + m : "") + "~"
  if (NEAR[key]) return m > 1 ? ESC + "[1;" + m + NEAR[key] : ESC + "O" + NEAR[key]
  const alt = held.alt ? ESC : ""
  if (key === "Enter") return held.shift ? ESC + CR : alt + CR
  if (key === "Tab") return held.shift ? ESC + "[Z" : alt + "\t"
  if (key === "Escape") return ESC
  if (key === "Backspace") return alt + (held.ctrl ? "\x17" : "\x7f")
  if ([...key].length !== 1) return ""
  if (held.ctrl) {
    const c = key.toUpperCase().charCodeAt(0)
    if (key === " ") return alt + "\0"
    if (key === "?") return alt + "\x7f"
    return c > 63 && c < 96 ? alt + String.fromCharCode(c - 64) : ""
  }
  return alt + (held.shift && key.length === 1 ? key.toUpperCase() : key)
}
