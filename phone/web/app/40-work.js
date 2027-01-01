// Everything that runs on the computer, as last heard, and the lists made of it.
let all = null, allMark = "", hearing = null, reachable = true
const listeners = new Set()
const panes = () => all ? all.panes.panes : []
const agents = () => all ? all.agents.agents : []
const spaces = () => all ? all.spaces.workspaces : []
const paneOf = (id) => panes().find((p) => p.pane === id)
const agentOf = (id) => agents().find((a) => a.pane === id)
const leaves = (n) => !n ? [] : n.Leaf ? [n.Leaf.pane] : n.Split ? leaves(n.Split.a).concat(leaves(n.Split.b)) : []
const SAYS = { waiting: "needs you", working: "working", done: "done", exited: "ended" }
const waiting = () => agents().filter((a) => a.status === "waiting" && !a.handled)
function tabOf(id) { for (const w of spaces()) for (const t of w.tabs) if (t.id === id) return { space: w, tab: t, view: viewOf(id) }; return null }
function tabWith(pane) { for (const w of spaces()) for (const t of w.tabs) if (leaves(t.root).includes(pane)) return { space: w, tab: t, view: viewOf(t.id) }; return null }
function viewOf(id) { for (const v of all ? all.views : []) for (const t of v.tabs) if (t.id === id) return t; return null }
const nameOf = (id) => { const f = tabOf(id); return f ? f.tab.name || (f.view && f.view.label) || "Tab" : "Tab" }
const paneName = (p) => !p ? "Pane" : !p.title || p.title.startsWith("/") || p.title.includes("--rcfile") ? leaf(p.cwd) : p.title

function reached(yes) {
  if (yes === reachable) return
  reachable = yes; document.body.classList.toggle("away", !yes)
  if (yes) hearAgain()
}
async function hear() {
  if (hearing) return
  while (token && !document.hidden) {
    hearing = new AbortController()
    const timer = setTimeout(() => hearing && hearing.abort(), 30000)
    try { const v = await ask("/api/all", { seen: allMark }, undefined, hearing.signal); reached(true); if (v) { all = v; allMark = v.mark; heard() } } catch (e) {
      if (e instanceof Unpaired) break
      if (e.name !== "AbortError") { reached(!offline(e)); await sleep(2000) }
    } finally { clearTimeout(timer) }
  }
  hearing = null
}
function hearAgain() { if (hearing) hearing.abort(); else hear() }
document.addEventListener("visibilitychange", () => { if (!document.hidden) hearAgain(); else if (hearing) hearing.abort() })

// A list that changes under a finger would lose the tap.
let held = 0, late = 0
addEventListener("pointerdown", () => { held = Date.now() + 5000 }, true)
for (const k of ["pointerup", "pointercancel"]) addEventListener(k, () => { held = Date.now() + 350 }, true)
function heard() {
  clearTimeout(late)
  if (Date.now() < held) { late = setTimeout(heard, 150); return }
  for (const f of [...listeners]) f()
  const n = waiting().length
  document.title = (n ? "(" + n + ") " : "") + machine() + " – ttb"
  if (navigator.setAppBadge) (n ? navigator.setAppBadge(n) : navigator.clearAppBadge()).catch(() => {})
  for (const e of document.querySelectorAll("[data-waiting]")) { e.textContent = n || ""; e.hidden = !n }
}
// Asks the server to do something, and for the lists right after it.
const act = (method, params, done) => doing(async () => { const v = await call(method, params); hearAgain(); return v }, done)

// The list of workspaces: groups of one's own first, then by repository, as in the sidebar of the window.
function workList(box, chosen) {
  const draw = () => {
    if (!all) { box.replaceChildren(el("p", { class: "note", text: reachable ? "Loading…" : "No connection to " + machine() + ". It is tried again by itself." })); return }
    const out = [], need = waiting()
    if (need.length) out.push(el("button", { class: "row need", onclick: () => go("#/inbox") }, sign("inbox"), el("span", {}, el("b", { text: need.length === 1 ? need[0].agent + " needs you" : many(need.length, "agent") + " need you" }), el("small", { text: need[0].prompt || need[0].message || need[0].title || leaf(need[0].cwd) })), sign("next")))
    for (const w of spaces()) {
      const views = new Map(((all.views.find((v) => v.tabs.some((t) => w.tabs.some((x) => x.id === t.id))) || {}).tabs || []).map((t) => [t.id, t]))
      out.push(el("div", { class: "head" }, el("h2", { text: w.name }), tool("plus", "New tab in " + w.name, () => newTab(w)), tool("more", "More for " + w.name, () => spaceMenu(w))))
      const groups = (w.groups || []).map((g) => ({ key: "g" + g.id, name: g.name, color: g.color, group: g, tabs: w.tabs.filter((t) => t.group === g.id) })), rest = w.tabs.filter((t) => !w.groups || !w.groups.some((g) => g.id === t.group))
      const repos = new Map()
      for (const t of rest) { const v = views.get(t.id), r = (v && v.repo) || ""; if (!repos.has(r)) repos.set(r, []); repos.get(r).push(t) }
      const parts = groups.concat([...repos].map(([r, tabs]) => ({ key: r, name: r.startsWith("ssh:") ? r.slice(4) : r ? leaf(r) : "Elsewhere", tabs })))
      if (!w.tabs.length) out.push(empty("There is no tab here.", el("button", { text: "New Tab", onclick: () => newTab(w) })))
      for (const g of parts) {
        const shut = (w.folded || []).includes(g.key), titled = groups.length || repos.size > 1
        if (titled) out.push(el("div", { class: "group" }, el("button", { class: "fold" + (shut ? " shut" : ""), "aria-expanded": String(!shut), onclick: () => act("group.fold", { ws: String(w.id), key: g.key }) }, sign("down"), g.color ? el("i", { class: "dot", style: "background:" + groupColor(g.color) }) : null, el("span", { text: g.name }), el("small", { text: String(g.tabs.length) })), g.group ? tool("more", "More for " + g.name, () => groupMenu(w, g.group)) : null))
        if (shut && titled) continue
        for (const t of g.tabs) out.push(tabRow(w, t, views.get(t.id) || {}, chosen && chosen() === t.id))
      }
    }
    out.push(el("button", { class: "row faint", onclick: newSpace }, sign("plus"), el("span", {}, el("b", { text: "New Workspace" }))))
    const at = box.scrollTop; box.replaceChildren(...out); box.scrollTop = at
  }
  listeners.add(draw); draw()
  return () => listeners.delete(draw)
}
const groupColor = (c) => c.startsWith("#") ? c : colors[{ red: 1, green: 2, yellow: 3, blue: 4, magenta: 5, cyan: 6 }[c]] || "var(--accent)"

function tabRow(w, t, v, on) {
  const ids = leaves(t.root), a = agents().filter((x) => ids.includes(x.pane) && x.status !== "exited").sort((x, y) => "waiting working done".indexOf(x.status) - "waiting working done".indexOf(y.status))[0] || null
  const what = t.asleep ? "asleep" : a && a.status === "waiting" ? a.prompt || a.message || "needs you" : [v.branch, v.counts].filter(Boolean).join("  ") || v.cwd || ""
  return el("div", { class: "tab" + (on ? " on" : ""), oncontextmenu: (e) => { e.preventDefault(); tabMenu(t.id) } }, el("button", { class: "row", "aria-current": on ? "true" : null, onclick: () => go("#/tab/" + t.id) },
    a ? el("i", { class: "letter " + a.status, "aria-hidden": "true", text: a.agent[0].toUpperCase() }) : t.asleep ? sign("moon") : sign("work"),
    el("span", {}, el("b", { text: t.name || v.label || "Tab" }), el("small", { text: what })),
    a && SAYS[a.status] ? el("em", { class: "tag " + a.status, text: SAYS[a.status] }) : ids.length > 1 ? el("em", { class: "tag", "aria-label": many(ids.length, "pane"), text: String(ids.length) }) : null), tool("more", "More for " + (t.name || v.label || "this tab"), () => tabMenu(t.id)))
}

// A new tab is opened and shown.
async function openTab(params) {
  const v = await act("tab.new", params)
  if (v) { await act("tab.select", { tab: v.tab }); await until(() => tabOf(v.tab)); go("#/tab/" + v.tab) }
}
async function until(what) { for (let i = 0; i < 40 && !what(); i++) await sleep(50) }
const here = () => { const f = current && tabOf(current.id), p = f && paneOf(current.pane); return p ? p.cwd : panes().length ? (paneOf((spaces()[0] && spaces()[0].tabs[0] || {}).active) || panes()[0]).cwd : "~" }

let installed = null
async function newTab(w) {
  const ws = String(w.id), from = (w.tabs.find((t) => t.id === (current && current.id)) || w.tabs.find((t) => t.id === w.active_tab) || {}).active, cwd = (paneOf(from) || {}).cwd
  installed = installed || ask("/api/agents").then((v) => v.agents).catch(() => { installed = null; return [] })
  const list = await installed
  menu("New tab in " + w.name, [
    { icon: "work", label: "Shell", more: cwd ? "in " + cwd : "", go: () => openTab({ ws, from }) },
    ...list.map((a) => ({ icon: "inbox", label: a.name, more: "an agent" + (cwd ? " in " + leaf(cwd) : ""), go: () => openTab({ ws, from, type: a.start }) })),
    { icon: "trees", label: "In a Worktree…", more: "A checkout of its own for one task", go: () => newTree(cwd || "~", ws) },
    { icon: "files", label: "In Another Folder…", go: () => form("New tab in a folder", [{ name: "cwd", label: "Folder", value: cwd || "~" }], "Open", async (v) => { const r = await call("file.stat", { path: v.cwd }); if (r.kind !== "dir") throw new Error("There is no folder " + v.cwd + "."); openTab({ ws, cwd: v.cwd }) }) },
    { icon: "hub", label: "On Another Machine…", more: "with ssh", go: () => sshTab(ws) },
    { icon: "history", label: "Reopen a Closed Tab…", go: async () => { const v = await act("tab.closed", { ws }); if (v) menu("Closed tabs", v.tabs.length ? v.tabs.map((t) => ({ icon: "history", label: t.label, more: t.cwd, go: async () => { const r = await act("tab.reopen", { ws, tab: t.tab }); if (r) { await until(() => tabOf(r.tab)); go("#/tab/" + r.tab) } } })) : [{ label: "No tab was closed here", off: true, go: () => {} }]) } },
  ])
}
async function sshTab(ws) {
  const r = await doing(async () => JSON.parse(await must(["@self", "machine", "ls", "--json"])))
  if (!r) return
  // Typed at a prompt, so only what names and addresses are made of.
  const line = (to) => { const m = /^([\w.@\[\]:-]*?)(?::(\d+))?$/.exec(to); return m && m[1] && !m[1].startsWith("-") ? "ssh " + (m[2] ? "-p " + m[2] + " " : "") + m[1] : "" }
  const open = (to) => { const s = line(to); if (!s) throw new Error("That is no address such as me@host:22."); return openTab({ ws, type: s }) }
  menu("Another machine", [...r.machines.filter((m) => m.kind === "saved" || m.kind === "ssh").map((m) => ({ icon: "hub", label: m.key, more: m.host, go: () => doing(() => open(m.host || m.key)) })), { icon: "plus", label: "Another Address…", go: () => form("Connect with ssh", [{ name: "to", label: "Address", place: "me@host:22" }], "Connect", (v) => open(v.to)) }])
}
const newSpace = () => form("New workspace", [{ name: "name", label: "Name", hint: "Left empty, one is made up." }, { name: "cwd", label: "Folder", value: "~" }], "Create", async (v) => { const r = await call("ws.new", { name: v.name, cwd: v.cwd, invent: !v.name }); hearAgain(); await until(() => tabOf(r.tab)); go("#/tab/" + r.tab) })

function spaceMenu(w) {
  const ws = String(w.id)
  menu(w.name, [
    { icon: "plus", label: "New Tab…", go: () => newTab(w) },
    { icon: "files", label: "New Group…", go: () => form("New group", [{ name: "name", label: "Name" }, { name: "folder", label: "Folder", hint: "Tabs in it join by themselves. It may be empty." }], "Create", async (v) => { await call("group.new", { ws, ...v }); hearAgain() }) },
    { icon: "settings", label: "Rename…", go: () => form("Rename the workspace", [{ name: "name", label: "Name", value: w.name }], "Rename", async (v) => { await call("ws.rename", { ws, name: v.name }); hearAgain() }) },
    { icon: "moon", label: "Put to Sleep", more: "Ends its shells; they come back where they were", go: async () => { try { await call("ws.stop", { ws }); hearAgain() } catch (e) { if (await sure("Put " + w.name + " to sleep?", e.message + " It ends then.", "Put to Sleep", true)) act("ws.stop", { ws, force: true }) } } },
    { icon: "close", label: "Close Workspace…", bad: true, go: async () => { if (await sure("Close " + w.name + "?", "Its " + many(w.tabs.length, "tab") + " and all that runs in them end.", "Close Workspace", true)) { await act("ws.close", { ws }); go("#/") } } },
  ])
}
function groupMenu(w, g) {
  menu(g.name, [
    { icon: "settings", label: "Edit…", go: () => form("Edit the group", [{ name: "name", label: "Name", value: g.name }, { name: "folder", label: "Folder", value: g.folder }, { name: "color", label: "Color", kind: "choice", value: g.color || "", choices: [["", "None"], ["red", "Red"], ["yellow", "Yellow"], ["green", "Green"], ["cyan", "Cyan"], ["blue", "Blue"], ["magenta", "Magenta"]].concat(g.color && g.color.startsWith("#") ? [[g.color, g.color]] : []) }], "Save", async (v) => { await call("group.edit", { group: g.id, ...v }); hearAgain() }) },
    w.groups.length > 1 ? { icon: "down", label: "Move to the Top", go: () => act("group.move", { group: g.id, to: 0 }) } : null,
    { icon: "close", label: "Remove Group", more: "Its tabs stay", bad: true, go: () => act("group.rm", { group: g.id }) },
  ])
}

function tabMenu(id) {
  const f = tabOf(id); if (!f) return
  const { space: w, tab: t } = f, ids = leaves(t.root), a = agents().find((x) => ids.includes(x.pane) && x.session_id), at = w.tabs.findIndex((x) => x.id === id), cwd = (paneOf(t.active) || {}).cwd
  menu(nameOf(id), [
    { icon: "settings", label: "Rename…", go: () => form("Rename the tab", [{ name: "name", label: "Name", value: t.name, hint: "Left empty, it goes by what runs in it." }], "Rename", async (v) => { await call("tab.rename", { tab: id, name: v.name }); hearAgain() }) },
    a ? { icon: "branch", label: "Fork Agent Session", more: "A second one that knows the same", go: () => fork(a, w) } : null,
    w.groups.length || t.group ? { icon: "files", label: "Move to a Group…", go: () => menu("Move to a group", w.groups.map((g) => ({ label: g.name, on: g.id === t.group, go: () => act("tab.group", { tab: id, group: g.id }) })).concat({ label: "No Group", on: !t.group, go: () => act("tab.group", { tab: id, group: 0 }) })) } : null,
    at > 0 ? { icon: "back", label: "Move Up", go: () => act("tab.move", { tab: id, to: at - 1 }) } : null, at < w.tabs.length - 1 ? { icon: "next", label: "Move Down", go: () => act("tab.move", { tab: id, to: at + 1 }) } : null,
    cwd ? { icon: "files", label: "Files", go: () => go("#/files/" + encodeURIComponent(cwd)) } : null, cwd ? { icon: "changes", label: "Changes", go: () => go("#/changes/" + encodeURIComponent(cwd)) } : null,
    t.asleep ? { icon: "work", label: "Wake Up", go: () => act("tab.wake", { tab: id }) } : { icon: "moon", label: "Put to Sleep", go: async () => { try { await call("tab.sleep", { tab: id }); hearAgain() } catch (e) { if (await sure("Put this tab to sleep?", e.message + " It ends then.", "Put to Sleep", true)) act("tab.sleep", { tab: id, force: true }) } } },
    { icon: "close", label: "Close Tab", bad: true, go: () => closeTab(id) },
  ])
}
async function closeTab(id) {
  const f = tabOf(id); if (!f) return
  const busy = agents().filter((a) => leaves(f.tab.root).includes(a.pane) && a.status === "working"), ws = String(f.space.id)
  if (busy.length && !await sure("Close " + nameOf(id) + "?", busy[0].agent + " is still working in it.", "Close Tab", true)) return
  if (!await act("tab.close", { tab: id })) return
  if (current && current.id === id) go("#/", true)
  toast("The tab was closed.", "Reopen", async () => { const r = await act("tab.reopen", { ws, tab: id }); if (r) { await until(() => tabOf(r.tab)); go("#/tab/" + r.tab) } })
}
async function fork(a, w) {
  const v = await doing(() => call("agent.line", { pane: a.pane }))
  if (!v) return
  if (!v.fork) { toast(a.agent + " can't be forked."); return }
  if (a.status === "working" && !await sure("Fork it now?", a.agent + " is in the middle of a turn. The fork has only what came before that.", "Fork")) return
  openTab({ ws: String(w.id), cwd: a.cwd, type: v.fork })
}
