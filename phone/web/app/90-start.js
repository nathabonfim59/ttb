// Where one is, what of it shows, and the beginning.
let shown = null, steps = 0, side = null
const route = () => location.hash.replace(/^#\/?/, "").split("/").map((x) => { try { return decodeURIComponent(x) } catch (e) { return x } })
async function go(to, instead) {
  if (shown && shown.guard && shown.guard() && !await sure("Leave without saving?", "What you typed is gone then.", "Leave", true)) return
  if (shown) shown.guard = null
  if (location.hash === to) { render(); return }
  if (instead) history.replaceState(null, "", to); else { history.pushState(null, "", to); steps++ }
  render()
}
function back() { if (steps > 0) { steps--; history.back() } else go((shown && shown.up) || "#/", true) }
addEventListener("popstate", () => {
  const d = document.querySelector("dialog[open]"); if (d) d.close()
  render()
})
addEventListener("hashchange", () => render())

// A page beside the terminal on a tablet, in its place on a phone.
function page(name, kids, more) {
  const o = more || {}, main = el("main", {}, kids)
  return { name, up: o.up, main, stop: o.stop || (() => {}), guard: null, node: el("section", { class: "view page", "aria-label": name }, el("header", {}, el("button", { class: "tool back", "aria-label": "Back", onclick: back }, sign("back")), el("h1", { text: name }), ...(o.actions || [])), main) }
}
const PAGES = {
  inbox: () => { const p = page("Inbox", []); p.stop = inbox(p.main); return p }, files: (d) => files(d || here()), file: (p, line) => file(p, +line || 0), changes: (d) => changes(d || here()), diff, log: (d) => log(d || here()), commit: commitPage,
  hub: (d, k, s) => hub(d || here(), k, s), item, prdiff: prDiff, trees: (d) => trees(d || here()), info: (p) => info(+p), settings, search,
}

let drawn = ""
function render() {
  if (!token) return
  const r = route(), where = r[0]
  if (where === "pane" || where === "tab") {
    if (!all) return
    const f = where === "pane" ? tabWith(+r[1]) : tabOf(+r[1])
    if (!f) { toast("That tab is gone."); history.replaceState(null, "", "#/"); render(); return }
    const pane = where === "pane" ? +r[1] : 0
    if (!current || current.id !== f.tab.id) { if (current) current.stop(); current = new Tab(f.tab.id, pane); localStorage.setItem("last", f.tab.id); call("tab.select", { tab: f.tab.id }).catch(() => {}) } else if (pane && current.pane !== pane) current.pick(pane)
    if (where === "pane") history.replaceState(null, "", "#/tab/" + f.tab.id)
    if (navigator.serviceWorker && navigator.serviceWorker.ready) navigator.serviceWorker.ready.then((s) => s.getNotifications()).then((l) => { for (const n of l) if (leaves(f.tab.root).some((id) => n.tag === "pane-" + id)) n.close() }).catch(() => {})
  }
  const same = PAGES[where] && shown && drawn === location.hash, top = same ? shown.main.scrollTop : 0
  if (shown) { shown.stop(); shown = null }
  if (PAGES[where]) { shown = PAGES[where](...r.slice(1)); if (top) requestAnimationFrame(() => { shown.main.scrollTop = top }) }
  drawn = location.hash
  shape(); awake()
}
// What shows where, for the width there is.
function shape() {
  if (!$("stage")) return
  const wide = broad.matches, where = route()[0], tab = where === "tab" || where === "pane"
  // On a tablet the last tab stays beside the list.
  if (wide && !current && !shown && all) { const last = tabOf(+localStorage.getItem("last")) || (spaces()[0] && spaces()[0].tabs.length ? { tab: spaces()[0].tabs.find((t) => t.id === spaces()[0].active_tab) || spaces()[0].tabs[0] } : null); if (last) current = new Tab(last.tab.id) }
  const app = $("app"), stage = $("stage"), pageBox = $("page")
  app.className = (wide ? "broad" : "slim") + (shown ? " has-page" : "") + (tab ? " in-tab" : "") + (kept.sidebar ? "" : " no-side")
  if (stage.firstChild !== (current && current.node)) stage.replaceChildren(...(current ? [current.node] : wide && all ? [empty("No tab is open.", spaces()[0] ? el("button", { class: "go", text: "New Tab", onclick: () => newTab(spaces()[0]) }) : el("button", { class: "go", text: "New Workspace", onclick: newSpace }))] : []))
  if (pageBox.firstChild !== (shown && shown.node)) pageBox.replaceChildren(...(shown ? [shown.node] : []))
  if (current) { const see = wide ? !(shown && innerWidth < 1100) : tab; if (current.resting === see || current.resting === undefined) current.rest(!see) }
  for (const b of document.querySelectorAll("nav.main button")) { const on = b.dataset.to === (where || "work") || (b.dataset.to === "work" && tab); if (on) b.setAttribute("aria-current", "page"); else b.removeAttribute("aria-current") }
}
const navigation = () => el("nav", { class: "main", "aria-label": "Main" }, [["work", "Work", "#/"], ["inbox", "Inbox", "#/inbox"], ["files", "Files", "#/files"], ["changes", "Changes", "#/changes"], ["settings", "Settings", "#/settings"]].map(([icon, name, to]) => el("button", { "data-to": icon, onclick: () => go(to) }, el("span", { class: "mark" }, sign(icon), icon === "inbox" ? el("i", { class: "count", "data-waiting": "", hidden: true }) : null), el("span", { text: name }))))

function start() {
  const list = el("div", { class: "list work" }), name = el("h1", { text: machine() })
  $("app").replaceChildren(el("aside", { id: "side", "aria-label": "Workspaces" }, el("header", {}, name, el("span", { class: "away-sign", text: "No connection" }), tool("search", "Search everywhere", () => go("#/search"))), list, navigation()), el("div", { id: "stage" }), el("div", { id: "page" }))
  if (side) side(); side = workList(list, () => broad.matches && current && current.id)
  listeners.delete(first); listeners.add(first)
  shape(); hear(); render()
}
// Once it is known what there is, the address that the app was opened with can be shown.
function first() { if (!all) return; listeners.delete(first); render(); shared() }

// Text that another app on the phone gave us goes where one picks.
function shared() {
  if (location.pathname !== "/share") return
  const q = new URLSearchParams(location.search), text = [q.get("title"), q.get("text"), q.get("url")].filter(Boolean).filter((x, i, a) => a.indexOf(x) === i).join(LF)
  history.replaceState(null, "", "/#/")
  const live = agents().filter((a) => a.status !== "exited")
  if (text) menu("Give this to", live.length ? live.map((a) => ({ icon: "inbox", label: (tabWith(a.pane) ? nameOf(tabWith(a.pane).tab.id) : a.agent), more: a.agent + " in " + leaf(a.cwd), go: () => { drafts.set(a.pane, text); go("#/pane/" + a.pane) } })) : [{ label: "No agent is running", off: true, go: () => {} }])
}

// The keyboard of an iPhone lies over the page instead of making it smaller.
const seen = window.visualViewport
let tallest = 0
function room() {
  const h = seen ? seen.height : innerHeight
  if (Math.abs((room.wide || 0) - innerWidth) > 1) { room.wide = innerWidth; tallest = 0 }
  tallest = Math.max(tallest, h); keyboardHigh = tallest - h > 120 ? tallest - h : 0
  document.documentElement.style.setProperty("--high", h + "px"); document.body.classList.toggle("typing-now", keyboardHigh > 0)
  if (seen && seen.offsetTop) scrollTo(0, 0)
  if (current) for (const t of current.terms.values()) if (t.view && t.followed !== false) requestAnimationFrame(() => t.toEnd())
}
if (seen) { seen.addEventListener("resize", room); seen.addEventListener("scroll", room) }
let turning = 0
addEventListener("resize", () => { room(); clearTimeout(turning); turning = setTimeout(() => { if (!keyboardHigh) { shape(); if (current) current.turned() } }, 200) })

addEventListener("keydown", (e) => {
  if (!(e.ctrlKey || e.metaKey) || e.altKey) return
  if (e.key.toLowerCase() === "p" && e.shiftKey || e.key.toLowerCase() === "k" && e.metaKey) { e.preventDefault(); go("#/search") }
})
addEventListener("online", () => { hearAgain(); lookAgain() })
if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("/worker.js").catch(() => {})
  navigator.serviceWorker.addEventListener("message", (e) => { if (e.data && e.data.go) go(e.data.go) })
}
paint(); room()
// A code in the address pairs this device, also one that was paired with a computer that has forgotten it.
if (/^#[A-Z0-9-]{8,9}$/i.test(location.hash) && !token) pairing(); else if (token) { if (/^#[A-Z0-9-]{8,9}$/i.test(location.hash)) history.replaceState(null, "", "/#/"); setToken(token); start() } else pairing()
