// One tab: all its panes side by side on a tablet, one at a time on a phone.
let current = null, keyboardHigh = 0
const broad = matchMedia("(min-width: 760px)")

class Tab {
  constructor(id, pane) {
    const f = tabOf(id)
    Object.assign(this, { id, pane: pane || (f ? f.tab.active : 0), terms: new Map(), shape: "", kept: new Map(), zoomed: false })
    this.title = el("h1", {}); this.sub = el("small", {})
    this.dots = el("div", { class: "dots", role: "tablist", "aria-label": "Panes" }); this.area = el("div", { class: "panes" }); this.foot = el("div", { class: "foot" })
    this.fitter = tool("fit", "Fit to this screen", () => this.fit())
    this.node = el("section", { class: "view tabview", "aria-label": "Tab" }, el("header", {}, el("button", { class: "tool back", "aria-label": "Back", onclick: back }, sign("back")), tool("sidebar", "Show or hide the sidebar", () => { keep("sidebar", !kept.sidebar); shape() }, { class: "tool wide" }),
      el("button", { class: "titles", "aria-label": "Tabs", onclick: () => this.others() }, this.title, this.sub), this.fitter, tool("changes", "Changes", () => go("#/changes/" + encodeURIComponent(here()))), tool("more", "More", () => this.more())), this.dots, this.area, this.foot)
    this.swipe(); this.draw = this.draw.bind(this); listeners.add(this.draw); this.draw()
  }
  stop() { listeners.delete(this.draw); for (const t of this.terms.values()) t.stop(); this.giveBack() }
  draw() {
    const f = tabOf(this.id)
    if (!f) { if (all) { this.stop(); current = null; if (location.hash === "#/tab/" + this.id) go("#/", true); else shape() } return }
    const ids = leaves(f.tab.root), v = f.view || {}
    if (!ids.includes(this.pane)) this.pane = ids.includes(f.tab.active) ? f.tab.active : ids[0]
    const a = agentOf(this.pane)
    this.title.textContent = nameOf(this.id)
    this.sub.textContent = [a && SAYS[a.status] ? a.agent + " " + SAYS[a.status] : "", v.branch, v.counts].filter(Boolean).join("  ·  ") || (paneOf(this.pane) || {}).cwd || ""
    const shape = JSON.stringify([f.tab.root, f.tab.asleep, broad.matches, this.zoomed, broad.matches && !this.zoomed ? 0 : this.pane])
    if (shape !== this.shape) { this.shape = shape; this.lay(f, ids) }
    for (const [id, t] of this.terms) t.box.classList.toggle("on", id === this.pane && this.terms.size > 1)
    this.dots.hidden = ids.length < 2 || (broad.matches && !this.zoomed)
    this.dots.replaceChildren(...ids.map((id) => { const x = agentOf(id); return el("button", { role: "tab", "aria-selected": String(id === this.pane), class: x ? x.status : "", onclick: () => this.pick(id), text: x ? x.agent : paneName(paneOf(id)) }) }))
  }
  lay(f, ids) {
    const shown = f.tab.asleep ? [] : broad.matches && !this.zoomed ? ids : [this.pane]
    for (const [id, t] of this.terms) if (!shown.includes(id)) { t.stop(); this.terms.delete(id) }
    for (const id of shown) if (!this.terms.has(id)) {
      const t = new Term(id, { tapped: () => { if (this.pane !== id) this.pick(id); else if (this.input.direct) this.input.focus() }, drawn: (v, was) => { if (!was) this.auto(id) }, gone: () => hearAgain(), give: (files) => this.input.give(files), resized: () => { if (this.kept.has(id)) this.size(id) } })
      t.node.addEventListener("focus", () => { if (this.pane !== id) this.pick(id) })
      this.terms.set(id, t)
    }
    if (f.tab.asleep) { this.area.replaceChildren(empty("This tab is asleep. Its shells start again where they were.", el("button", { class: "go", text: "Wake Up", onclick: () => act("tab.wake", { tab: this.id }) }))); this.foot.replaceChildren(); this.input = null; return }
    const build = (n, path) => {
      if (n.Leaf) return this.terms.get(n.Leaf.pane).box
      const s = n.Split, down = s.axis === "Vertical", a = build(s.a, path + "a"), b = build(s.b, path + "b"), box = el("div", { class: "split" + (down ? " down" : "") })
      const cell = (x, part) => el("div", { class: "half", style: "flex:" + part + " 1 0" }, x), one = cell(a, s.ratio), two = cell(b, 1 - s.ratio), bar = el("div", { class: "bar", role: "separator", "aria-orientation": down ? "horizontal" : "vertical" })
      bar.addEventListener("pointerdown", (e) => {
        bar.setPointerCapture(e.pointerId); const r = box.getBoundingClientRect(); let to = s.ratio
        const move = (m) => { to = Math.min(0.95, Math.max(0.05, down ? (m.clientY - r.top) / r.height : (m.clientX - r.left) / r.width)); one.style.flex = to + " 1 0"; two.style.flex = 1 - to + " 1 0" }
        bar.onpointermove = move; bar.onpointerup = bar.onpointercancel = () => { bar.onpointermove = bar.onpointerup = null; if (to !== s.ratio) act("pane.ratio", { tab: this.id, path, ratio: to }) }
      })
      box.append(one, bar, two); return box
    }
    this.area.replaceChildren(shown.length > 1 ? build(f.tab.root, "") : this.terms.get(shown[0]).box)
    this.rest(this.resting)
    this.type()
  }
  // Behind another page it isn't asked for.
  rest(yes) { this.resting = yes; for (const t of this.terms.values()) if (yes) t.stop(); else { t.start(); t.toEnd() } }
  type() {
    const a = agentOf(this.pane), name = a && a.status !== "exited" ? a.agent : ""
    if (this.input && this.input.id === this.pane && this.input.agent === name) return
    this.input = new Typing(this.terms.get(this.pane), paneOf(this.pane) || { pane: this.pane, cwd: "~" }, name)
    this.foot.replaceChildren(this.input.node)
  }
  pick(id) { this.pane = id; this.draw(); if (this.terms.has(id)) this.type(); call("pane.focus", { pane: id }).catch(() => {}) }
  // A swipe along the header or the names of the panes goes to the next one.
  swipe() {
    let from = null
    for (const n of [this.node.firstChild, this.dots]) {
      n.addEventListener("pointerdown", (e) => { from = [e.clientX, e.clientY] })
      n.addEventListener("pointerup", (e) => {
        if (!from) return
        const x = e.clientX - from[0], far = Math.abs(x) > 60 && Math.abs(x) > 2 * Math.abs(e.clientY - from[1]); from = null
        const f = tabOf(this.id); if (!far || !f) return
        const ids = leaves(f.tab.root), at = ids.indexOf(this.pane) + (x < 0 ? 1 : -1)
        if (this.dots.hidden || at < 0 || at >= ids.length) { const i = f.space.tabs.findIndex((t) => t.id === this.id) + (x < 0 ? 1 : -1); if (f.space.tabs[i]) go("#/tab/" + f.space.tabs[i].id, true) } else this.pick(ids[at])
      })
    }
  }
  // Nobody else looks at it, so it may have the size of this screen without being asked.
  auto(id) {
    const f = tabOf(this.id); if (!f) return
    if (kept.fit === "always" || (kept.fit === "free" && !f.space.clients.length)) this.size(id)
  }
  size(id) {
    const t = this.terms.get(id); if (!t || !t.view || !t.node.clientWidth) return
    const to = t.fits(), [rows, cols] = t.view.size
    if (!this.kept.has(id)) this.kept.set(id, { rows, cols })
    if (to.rows !== rows || to.cols !== cols) call("pane.resize", { pane: id, ...to }).catch(failed)
    this.fitter.setAttribute("aria-pressed", "true")
  }
  fit() {
    if (this.kept.size) { this.giveBack(true); toast("It has its former size again."); return }
    for (const id of this.terms.keys()) this.size(id)
    toast("It has the size of this screen until you leave it.")
  }
  // A window that shows it gets its size back; where there is none the next one to come sets its own.
  giveBack(asked) {
    const f = tabOf(this.id)
    if (asked || (f && f.space.clients.length)) for (const [id, s] of this.kept) call("pane.resize", { pane: id, ...s }).catch(() => {})
    this.kept.clear(); this.fitter.removeAttribute("aria-pressed")
  }
  turned() { this.draw(); requestAnimationFrame(() => { for (const [id, t] of this.terms) { if (this.kept.has(id)) this.size(id); t.toEnd() } }) }
  others() {
    const f = tabOf(this.id); if (!f) return
    menu(f.space.name, f.space.tabs.map((t) => { const a = agents().find((x) => leaves(t.root).includes(x.pane)); return { icon: a ? "inbox" : "work", label: nameOf(t.id), more: a && SAYS[a.status] ? a.agent + " " + SAYS[a.status] : "", on: t.id === this.id, go: () => go("#/tab/" + t.id, true) } }).concat({ icon: "plus", label: "New Tab…", go: () => newTab(f.space) }))
  }
  more() {
    const f = tabOf(this.id), t = this.terms.get(this.pane), p = paneOf(this.pane); if (!f) return
    const ids = leaves(f.tab.root), cwd = p ? p.cwd : "~", at = encodeURIComponent(cwd), a = agentOf(this.pane)
    const split = async (down) => { const r = await act("pane.split", { pane: this.pane, down }); if (r) { await until(() => paneOf(r.pane)); this.pane = r.pane; this.draw() } }
    menu(nameOf(this.id), [
      { head: "Here" },
      { icon: "files", label: "Files", go: () => go("#/files/" + at) }, { icon: "hub", label: "GitHub", go: () => go("#/hub/" + at) }, { icon: "trees", label: "Worktrees", go: () => go("#/trees/" + at) }, { icon: "info", label: "Processes and Ports", go: () => go("#/info/" + this.pane) },
      { head: "Terminal" },
      t && { icon: "search", label: "Find in the Scrollback…", go: () => this.find() },
      t && { icon: "file", label: "Copy What Is Shown", go: () => copy(t.text(), "The text") },
      t && { icon: "clip", label: "Paste", go: () => doing(async () => { if (!navigator.clipboard || !navigator.clipboard.readText) throw new Error("This browser lets no page read the clipboard. Hold a finger on the line below and choose Paste."); t.paste(await navigator.clipboard.readText()) }) },
      !a && { icon: "history", label: "Recent Commands…", go: () => this.recent(cwd) },
      a && { icon: "changes", label: "Have It Review the Changes", go: () => this.review(cwd) },
      a && a.session_id ? { icon: "branch", label: "Fork Agent Session", go: () => fork(a, f.space) } : null,
      t && { icon: "close", label: "Clear the Scrollback", go: () => act("pane.clear", { pane: this.pane }) },
      { head: "Panes" },
      { icon: "split", label: "Split to the Right", go: () => split(false) }, { icon: "split", label: "Split Below", go: () => split(true) },
      ids.length > 1 && broad.matches ? { icon: "fit", label: this.zoomed ? "Show All Panes" : "Show Only This Pane", go: () => { this.zoomed = !this.zoomed; this.draw() } } : null,
      ids.length > 1 ? { icon: "next", label: "Swap With the Next", go: () => act("pane.swap", { pane: this.pane, with: ids[(ids.indexOf(this.pane) + 1) % ids.length] }) } : null,
      ids.length > 1 ? { icon: "work", label: "Give It a Tab of Its Own", go: async () => { const r = await act("pane.move", { pane: this.pane }); if (r) { await until(() => tabOf(r.tab)); go("#/tab/" + r.tab) } } } : null,
      ids.length > 1 ? { icon: "close", label: "Close Pane", bad: true, go: async () => { if (await sure("Close this pane?", "What runs in it ends.", "Close Pane", true)) act("pane.close", { pane: this.pane }) } } : null,
      { head: "Tab" },
      { icon: "more", label: "Rename, Group, Sleep…", go: () => tabMenu(this.id) }, { icon: "close", label: "Close Tab", bad: true, go: () => closeTab(this.id) },
    ])
  }
  find() {
    const list = el("div", { class: "list" }), input = el("input", { type: "search", "aria-label": "Find", placeholder: "Find in the scrollback", autocapitalize: "off", autocorrect: "off", spellcheck: "false" }), t = this.terms.get(this.pane); let text = null
    const d = dialog("Find", el("div", {}, input, list))
    const look = async () => {
      const q = input.value.toLowerCase()
      text = text || call("pane.capture", { pane: this.pane, scrollback: true }).then((v) => v.text.replace(/\n$/, "").split(LF))
      const lines = await text, out = []
      if (q) for (let i = lines.length - 1; i >= 0 && out.length < 100; i--) if (lines[i].toLowerCase().includes(q)) out.push(i)
      list.replaceChildren(...(q && !out.length ? [empty("Nothing has “" + input.value + "” in it.")] : out.map((i) => el("button", { class: "row", onclick: () => { d.close(); t.show(lines.length - i) } }, el("span", {}, el("b", { class: "mono", text: lines[i].trim() }))))))
    }
    input.addEventListener("input", () => look().catch(failed)); input.focus()
  }
  async recent(cwd) {
    const v = await doing(() => call("ran.list", { cwd })); if (!v) return
    const rows = v.ran.sort((a, b) => b.here - a.here || b.at - a.at).slice(0, 80)
    menu("Recent commands", rows.length ? rows.map((r) => ({ icon: r.code ? "close" : "check", label: r.cmd, more: ago(Date.now() / 1000 - (v.now - r.at)) + (r.here ? ", here" : ""), go: () => this.input.put(r.cmd) })) : [{ label: "No command ran here yet", off: true, go: () => {} }])
  }
  async review(cwd) {
    const d = await doing(() => must(["git", "diff", "--no-ext-diff", "--no-color", "HEAD"], cwd)); if (d === undefined) return
    if (d === true || !d.trim()) { toast("Nothing has changed."); return }
    if (d.length > 200000) { toast("The changes are too large to paste. Ask the agent to run git diff itself."); return }
    this.input.direct = false; this.input.lay(); this.input.put("Please review these changes:" + LF + LF + d)
  }
}
