// The agents: who needs you, who is done, and the rest. A question can be answered right there.
function inbox(box) {
  let open = 0, term = null, board = false
  const shut = () => { if (term) { term.stop(); term = null } }
  const show = (a) => { shut(); open = open === a.pane ? 0 : a.pane; if (open) { term = new Term(open, { small: true }); term.node.style.fontSize = "11px" } draw(true) }
  const card = (a) => {
    const on = open === a.pane, f = tabWith(a.pane), key = (label, s, name) => el("button", { text: label, "aria-label": name, onclick: () => type(a.pane, s) })
    const app = () => term && term.view && term.view.app_keys
    return el("article", { class: "card " + a.status + (on ? " open" : "") }, el("button", { class: "top", "aria-expanded": String(on), onclick: () => show(a) }, el("i", { class: "letter " + a.status, "aria-hidden": "true", text: a.agent[0].toUpperCase() }), el("span", {}, el("b", { text: f ? nameOf(f.tab.id) : a.title || a.agent }), el("small", { text: [a.agent, leaf(a.cwd), a.since ? ago(a.since) : ""].filter(Boolean).join("  ·  ") })), el("em", { class: "tag " + a.status, text: SAYS[a.status] || a.status })),
      a.prompt || a.message ? el("p", { class: "said", text: a.prompt || a.message }) : null,
      on ? term.box : null,
      on ? el("div", { class: "answers", role: "group", "aria-label": "Answer" }, key("1", "1"), key("2", "2"), key("3", "3"), el("button", { text: "↑", "aria-label": "Up", onclick: () => type(a.pane, keyText("ArrowUp", {}, app())) }), el("button", { text: "↓", "aria-label": "Down", onclick: () => type(a.pane, keyText("ArrowDown", {}, app())) }), key("Enter", CR), key("Esc", ESC)) : null,
      on ? reply(a, () => term) : null,
      el("div", { class: "buttons" }, a.status === "waiting" || a.status === "done" ? el("button", { class: "quiet", text: "Dealt With", onclick: () => act("agent.handled", { pane: a.pane }) }) : null, el("button", { class: on ? "" : "quiet", text: "Open", onclick: () => go("#/pane/" + a.pane) })))
  }
  const draw = (now) => {
    // While something is typed there, the list waits.
    if (!now && box.contains(document.activeElement) && /TEXTAREA|INPUT/.test(document.activeElement.tagName)) return
    if (!all) { box.replaceChildren(el("p", { class: "note", text: "Loading…" })); return }
    const live = agents(), by = (f) => live.filter(f).sort((a, b) => a.since - b.since), at = box.scrollTop
    const needs = by((a) => a.status === "waiting" && !a.handled), done = by((a) => a.status === "done" && !a.handled).reverse(), works = by((a) => a.status === "working"), rest = live.filter((a) => ![...needs, ...done, ...works].includes(a))
    if (open && !live.some((a) => a.pane === open)) { shut(); open = 0 }
    const parts = [["Needs you", needs], ["Done", done], ["Working", works], [board ? "Idle" : "Other agents", rest]].filter((p) => board || p[1].length)
    const top = el("div", { class: "choice", role: "group", "aria-label": "View" }, ["Inbox", "Board"].map((n, i) => el("button", { text: n, "aria-pressed": String(board === !!i), onclick: () => { board = !!i; draw(true) } })))
    box.replaceChildren(live.length ? top : empty("No agent is running. Start one with a new tab.", spaces()[0] ? el("button", { text: "New Tab", onclick: () => newTab(spaces()[0]) }) : null), el("div", { class: board ? "board" : "cards" }, parts.map(([name, list]) => el("section", {}, el("h2", { text: name + (board ? "  " + list.length : "") }), list.map(card)))))
    if (!board && live.length && !needs.length && !done.length) top.after(el("p", { class: "note", text: "Nobody needs you." }))
    box.scrollTop = at
    if (term) { term.start(); term.toEnd() }
  }
  listeners.add(draw); draw()
  return () => { listeners.delete(draw); shut() }
}
function reply(a, term) {
  const t = el("textarea", { rows: 1, "aria-label": "Answer " + a.agent, placeholder: "Answer " + a.agent, value: drafts.get(a.pane), oninput: () => { drafts.set(a.pane, t.value); t.style.height = "auto"; t.style.height = t.scrollHeight + 2 + "px" } })
  return el("div", { class: "write" }, t, el("button", { class: "go round", "aria-label": "Send", onclick: async () => {
    const s = t.value; if (!s) return
    t.value = ""; drafts.set(a.pane, ""); type(a.pane, pasted(s, term() && term().view && term().view.paste)); await sleep(120); type(a.pane, CR); t.blur()
  } }, sign("send")))
}
