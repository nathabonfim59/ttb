// Below a terminal: a row of keys that a phone lacks, and either a box for a message or a field that passes on each letter.
const KEYS = { Esc: "Escape", Tab: "Tab", Ctrl: "", Alt: "", Shift: "", "↑": "ArrowUp", "↓": "ArrowDown", "←": "ArrowLeft", "→": "ArrowRight", Enter: "Enter", Home: "Home", End: "End", PgUp: "PageUp", PgDn: "PageDown", Del: "Delete", F1: "F1", F2: "F2", F3: "F3", F4: "F4", F5: "F5", F6: "F6", F7: "F7", F8: "F8", F9: "F9", F10: "F10", F11: "F11", F12: "F12" }
const CTRL = { "^C": "c", "^D": "d", "^Z": "z", "^L": "l", "^R": "r", "^A": "a", "^E": "e", "^W": "w", "^U": "u" }
const PLAIN = ["/", "|", "~", "-", "_", "`", "\\", "y", "n", "1", "2", "3", "4"]
const USUAL_KEYS = ["Esc", "Tab", "Ctrl", "Alt", "↑", "↓", "←", "→", "Enter", "^C", "/", "|", "~", "PgUp", "PgDn", "1", "2", "3"]
const SPOKEN = { "↑": "Up", "↓": "Down", "←": "Left", "→": "Right", "^C": "Control C", "^D": "Control D", "^Z": "Control Z", "^L": "Control L", "^R": "Control R" }
const COMMANDS = {
  claude: "agents clear compact config context cost doctor help hooks init mcp memory model permissions resume review status", codex: "compact diff init mention model new permissions resume review status",
  gemini: "chat clear compress copy help mcp memory restore stats theme tools", opencode: "compact export help init models new redo sessions share undo",
}
const OWN_COMMANDS = { claude: [[".claude/commands", ".md"], [".claude/skills", "/"]], codex: [[".codex/prompts", ".md"], [".codex/skills", "/"]], gemini: [[".gemini/commands", ".toml"]], opencode: [[".opencode/command", ".md"], [".opencode/commands", ".md"]], cursor: [[".cursor/commands", ".md"]] }

class Typing {
  constructor(term, pane, agent) {
    Object.assign(this, { term, agent, held: {}, past: [] })
    this.id = pane.pane; this.cwd = pane.cwd
    this.bar = el("div", { class: "keys", role: "toolbar", "aria-label": "Keys" })
    this.line = el("div", { class: "write" }); this.offers = el("div", { class: "offers", hidden: true, role: "listbox", "aria-label": "Suggestions" })
    this.node = el("div", { class: "typing" }, this.offers, this.bar, this.line)
    const how = kept.typing[agent ? "agent" : "shell"]
    this.direct = how ? how === "keys" : !agent
    this.keys(); this.lay()
  }
  lay() {
    const other = tool(this.direct ? "work" : "keys", this.direct ? "Write a whole message" : "Type each key", () => { this.direct = !this.direct; keep("typing", { ...kept.typing, [this.agent ? "agent" : "shell"]: this.direct ? "keys" : "line" }); this.lay(); this.focus() })
    const clip = tool("clip", "Send a picture or file", () => this.pick())
    if (this.direct) this.line.replaceChildren(other, this.field(), clip); else { this.line.replaceChildren(other, this.message(), clip, el("button", { class: "go round", "aria-label": "Send", onclick: () => this.write() }, sign("send"))); this.grow() }
  }
  focus() { this.input.focus({ preventScroll: true }) }
  // Each letter goes at once. Keyboards on phones change whole words while one types, so what goes is how the field differs
  // from before; the spaces in front are there to be deleted.
  field() {
    const START = "  "; let was = START
    const f = this.input = el("input", { class: "direct", "aria-label": "Type into the terminal", placeholder: "", autocapitalize: "off", autocorrect: "off", autocomplete: "off", spellcheck: "false", enterkeyhint: "enter", value: START })
    const anew = () => { was = START; f.value = START; f.setSelectionRange(2, 2) }
    f.addEventListener("focus", () => { anew(); this.term.toEnd() })
    f.addEventListener("input", (e) => {
      const now = f.value, a = [...was], b = [...now]; let n = 0
      while (n < a.length && n < b.length && a[n] === b[n]) n++
      const gone = a.length - n, more = b.slice(n).join("")
      if (this.modified() && more) { this.term.send([...more].map((c) => keyText(c, this.held, false) || c).join("")); this.release(); anew(); return }
      if (gone || more) this.term.send("\x7f".repeat(gone) + more.split(LF).join(CR))
      was = now
      if (!e.isComposing && (now.length > 120 || now.length < 2)) anew()
    })
    f.addEventListener("keydown", (e) => {
      if (e.isComposing || e.metaKey) return
      const held = { ctrl: e.ctrlKey || this.held.ctrl, alt: e.altKey || this.held.alt, shift: e.shiftKey || this.held.shift }
      if (e.key.length === 1 && !held.ctrl && !(e.altKey && !e.getModifierState("AltGraph")) && !this.held.alt) return
      if (e.key === "Backspace" && !held.ctrl && !held.alt) return
      if (e.key === "Unidentified" || e.key === "Process") return
      const s = keyText(e.key, held, this.term.view && this.term.view.app_keys)
      if (s) { e.preventDefault(); this.term.send(s); this.release(); anew() }
    })
    f.addEventListener("paste", (e) => { e.preventDefault(); const files = [...e.clipboardData.files]; if (files.length) this.give(files); else this.term.paste(e.clipboardData.getData("text")) })
    return f
  }
  message() {
    const t = this.input = el("textarea", { rows: 1, "aria-label": "Message", placeholder: this.agent ? "Message " + this.agent : "A line for the shell", autocapitalize: this.agent ? "sentences" : "off", autocorrect: this.agent ? "on" : "off", autocomplete: "off", spellcheck: this.agent ? "true" : "false", enterkeyhint: this.agent ? "enter" : "send", value: drafts.get(this.id) })
    t.addEventListener("input", () => { drafts.set(this.id, t.value); this.grow(); this.offer() })
    t.addEventListener("keydown", (e) => {
      if (e.isComposing) return
      if (!this.offers.hidden && (e.key === "Tab" || e.key === "Escape")) { e.preventDefault(); if (e.key === "Tab") this.offers.firstChild.click(); else this.offers.hidden = true; return }
      // A finger finds "send" beside the box, so Enter makes a new line there for an agent. A real keyboard sends with it.
      if (e.key === "Enter" && !e.shiftKey && (!this.agent || e.ctrlKey || e.metaKey || !matchMedia("(pointer: coarse)").matches)) { e.preventDefault(); this.write() }
      else if (e.key === "ArrowUp" && !t.value && this.past.length) { e.preventDefault(); t.value = this.past[this.past.length - 1]; this.grow() }
    })
    t.addEventListener("paste", (e) => { const files = [...e.clipboardData.files]; if (files.length) { e.preventDefault(); this.give(files) } })
    t.addEventListener("focus", () => this.term.toEnd())
    return t
  }
  grow() { const t = this.input; if (t.tagName !== "TEXTAREA") return; t.style.height = "auto"; t.style.height = Math.min(t.scrollHeight + 2, innerHeight * 0.3) + "px" }
  put(text) {
    if (this.direct) { this.term.paste(text); return }
    const t = this.input, at = t.selectionStart, before = t.value.slice(0, at), gap = before && !/\s$/.test(before) ? " " : ""
    t.value = before + gap + text + t.value.slice(t.selectionEnd); t.selectionStart = t.selectionEnd = at + gap.length + text.length
    drafts.set(this.id, t.value); this.grow(); this.focus()
  }
  async write() {
    const s = this.input.value, v = this.term.view
    this.offers.hidden = true
    if (s) { this.past.push(s); this.term.send(s.includes(LF) || this.agent ? pasted(s, v && v.paste) : s) }
    this.input.value = ""; drafts.set(this.id, ""); this.grow()
    // An agent takes a moment to see that what was pasted has ended.
    if (s && this.agent) await sleep(120)
    this.term.send(CR); this.focus()
  }
  modified() { return this.held.ctrl || this.held.alt || this.held.shift }
  release() { if (!this.modified()) return; this.held = {}; this.keys() }
  press(k) {
    const app = this.term.view && this.term.view.app_keys
    if (k in KEYS) this.term.send(keyText(KEYS[k], this.held, app))
    else if (CTRL[k]) this.term.send(keyText(CTRL[k], { ctrl: true }, app))
    else this.term.send(this.modified() && [...k].length === 1 ? keyText(k, this.held, app) : k.endsWith("⏎") ? k.slice(0, -1) + CR : k)
    this.release()
  }
  keys() {
    const at = this.bar.scrollLeft, off = (e) => e.preventDefault()
    this.bar.replaceChildren(...(kept.keys || USUAL_KEYS).map((k) => {
      const mod = k.toLowerCase()
      if (k === "Ctrl" || k === "Alt" || k === "Shift") return el("button", { text: k, "aria-pressed": String(!!this.held[mod]), onpointerdown: off, onclick: () => { this.held = { ...this.held, [mod]: !this.held[mod] }; this.keys(); if (this.held[mod] && !this.direct) { this.direct = true; this.lay() } this.focus() } })
      // Arrows and the like go on for as long as they are held.
      let timer = 0
      const end = () => { clearTimeout(timer); timer = 0 }
      const again = () => { this.press(k); timer = setTimeout(again, 70) }
      return el("button", { text: k, "aria-label": SPOKEN[k], onpointerdown: (e) => { e.preventDefault(); if ("↑↓←→".includes(k) || k.startsWith("Pg")) timer = setTimeout(again, 400) }, onpointerup: end, onpointercancel: end, onpointerleave: end, onclick: () => this.press(k) })
    }), el("button", { text: "Edit keys", onclick: () => go("#/settings/keys") }))
    this.bar.scrollLeft = at
  }
  pick() {
    const i = el("input", { type: "file", multiple: true, hidden: true, onchange: () => { this.give([...i.files]); i.remove() } })
    document.body.append(i); i.click()
  }
  // Files go to the computer, and their paths into the message.
  async give(files) {
    for (const f of files) {
      if (f.size > 16777216) { toast(f.name + " is larger than 16 MiB."); continue }
      toast("Sending " + f.name + "…")
      const r = await doing(async () => ask("/api/upload", { name: f.name || "picture.png" }, b64Of(new Uint8Array(await f.arrayBuffer()))))
      if (r) { this.put((/[\s()&;]/.test(r.path) ? "'" + r.path + "'" : r.path) + " "); toast(f.name + " is on " + machine() + ".") }
    }
  }
  // After an @ files of the project, after a / at the start the agent's commands.
  async offer() {
    const t = this.input, before = t.value.slice(0, t.selectionStart), m = before.match(/(^|\s)@([^\s]*)$/), c = this.agent && before.match(/^\/([^\s/]*)$/)
    if (!m && !c) { this.offers.hidden = true; return }
    const typed = (m ? m[2] : c[1]).toLowerCase(), all = await (m ? (this.files = this.files || filesIn(this.cwd)) : (this.commands = this.commands || this.named()))
    if (t.value.slice(0, t.selectionStart) !== before) return
    const found = best(all, typed).slice(0, 6)
    this.offers.hidden = !found.length
    this.offers.replaceChildren(...found.map((x) => el("button", { class: "row", role: "option", onpointerdown: (e) => e.preventDefault(), onclick: () => {
      const start = before.length - (m ? m[2].length : c[1].length)
      t.value = t.value.slice(0, start) + x + " " + t.value.slice(t.selectionStart); t.selectionStart = t.selectionEnd = start + x.length + 1
      drafts.set(this.id, t.value); this.offers.hidden = true; this.grow(); this.focus()
    } }, el("b", { text: (m ? "" : "/") + x }))))
  }
  async named() {
    const out = new Set((COMMANDS[this.agent] || "").split(" ").filter(Boolean))
    for (const [dir, end] of OWN_COMMANDS[this.agent] || []) for (const base of [this.cwd, "~"]) {
      try { const v = await call("file.list", { path: under(base, dir) }); for (const x of end === "/" ? v.dirs : v.files) if (end === "/") out.add(x); else if (x.endsWith(end)) out.add(x.slice(0, -end.length)) } catch (e) { /* Most have none. */ }
    }
    return [...out]
  }
}
async function filesIn(cwd) { const r = await run(["git", "ls-files", "-z", "-c", "-o", "--exclude-standard"], cwd).catch(() => null); return r && r.code === 0 ? [...new Set(r.out.split("\0").filter(Boolean))] : [] }

// Those that have the letters in their order, the closest together and the shortest first.
function best(all, typed) {
  if (!typed) return all
  const out = []
  for (const x of all) {
    const low = x.toLowerCase(), whole = low.lastIndexOf(typed)
    if (whole >= 0) { out.push([x, (low.length - whole - typed.length) + (whole && !/[\s/._-]/.test(low[whole - 1]) ? 40 : 0) + low.length / 100]); continue }
    let at = -1, start = -1, ok = true
    for (const c of typed) { at = low.indexOf(c, at + 1); if (at < 0) { ok = false; break } if (start < 0) start = at }
    if (ok) out.push([x, 200 + at - start + low.length / 100])
  }
  return out.sort((a, b) => a[1] - b[1]).map((x) => x[0])
}
