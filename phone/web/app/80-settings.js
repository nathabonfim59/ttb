// Search Everywhere, pairing, and the settings of this device.
function search() {
  const list = el("div", { class: "list" }), input = el("input", { type: "search", "aria-label": "Search everywhere", placeholder: "Tabs, actions, sessions, files", autocapitalize: "off", autocorrect: "off", spellcheck: "false" }); let past = [], found = []
  const cwd = here(), at = encodeURIComponent(cwd), ws = () => String(((current && tabOf(current.id)) || { space: spaces()[0] || {} }).space.id)
  const things = () => [
    ...spaces().flatMap((w) => w.tabs.map((t) => { const a = agents().find((x) => leaves(t.root).includes(x.pane)); return { part: "Tabs", icon: a ? "inbox" : "work", label: nameOf(t.id), more: [w.name, a && a.agent, a && SAYS[a.status]].filter(Boolean).join("  ·  "), go: () => go("#/tab/" + t.id) } })),
    ...[["New Tab…", "plus", () => spaces()[0] && newTab((current && tabOf(current.id) || { space: spaces()[0] }).space)], ["New Workspace…", "plus", newSpace], ["New Worktree…", "trees", () => newTree(cwd, ws())], ["Inbox", "inbox", () => go("#/inbox")], ["Files", "files", () => go("#/files/" + at)], ["Changes", "changes", () => go("#/changes/" + at)], ["History", "history", () => go("#/log/" + at)], ["GitHub", "hub", () => go("#/hub/" + at)], ["Worktrees", "trees", () => go("#/trees/" + at)], ["Find in Files…", "search", () => findText(cwd)], ["On Another Machine…", "hub", () => sshTab(ws())], ["Settings", "settings", () => go("#/settings")]].map(([label, icon, f]) => ({ part: "Actions", icon, label, go: f })),
    ...past, ...found.map((f) => ({ part: "Files", icon: "file", label: leaf(f), more: f, go: () => go(fileAt(under(cwd, f))) })),
  ]
  const draw = () => {
    const q = input.value.trim().toLowerCase(), everything = things(), names = new Map(everything.map((x, i) => [x.label + "\0" + (x.more || "") + "\0" + i, x])), rows = q ? best([...names.keys()], q).slice(0, 60).map((k) => names.get(k)) : everything.filter((x) => x.part === "Tabs" || x.part === "Actions").concat(past.slice(0, 12)); let last = ""
    const by = q ? ["Tabs", "Actions", "Past sessions", "Files"].flatMap((p) => rows.filter((x) => x.part === p).slice(0, 15)) : rows
    list.replaceChildren(...(by.length ? by.flatMap((x) => { const h = x.part !== last ? el("h3", { text: x.part }) : null; last = x.part; return [h, el("button", { class: "row", onclick: x.go }, sign(x.icon), el("span", {}, el("b", { text: x.label }), x.more ? el("small", { text: x.more }) : null))].filter(Boolean) }) : [empty("Nothing is called that.")]))
  }
  input.addEventListener("input", draw); input.addEventListener("keydown", (e) => { if (e.key === "Enter") { const b = list.querySelector("button"); if (b) b.click() } })
  run(["@self", "past", cwd], cwd, 30000).then((r) => { past = JSON.parse(r.out).sessions.map((s) => ({ part: "Past sessions", icon: "history", label: s.label, more: s.detail, go: () => menu(s.label, [["Go On With It", ""], ["Fork It", "1"]].map(([label, fork]) => ({ icon: fork ? "branch" : "work", label, go: () => doing(async () => { const v = await ask("/api/resume", { arg: s.arg, fork }); if (!v.line) throw new Error("That agent can't do this."); await openTab({ ws: ws(), cwd: s.arg.split("\t")[1], type: v.line }) }) }))) })); draw() }).catch(() => {})
  filesIn(cwd).then((f) => { found = f; if (input.value) draw() })
  listeners.add(draw); draw(); setTimeout(() => input.focus(), 50)
  return page("Search everywhere", [input, list], { stop: () => listeners.delete(draw) })
}

function pairing(why) {
  for (const d of document.querySelectorAll("dialog")) d.close()
  if (current) { current.stop(); current = null } if (shown) { shown.stop(); shown = null }
  const from = /^#[A-Z0-9-]{8,9}$/i.test(location.hash) ? location.hash.slice(1) : "", apple = /iPhone|iPad/.test(navigator.userAgent) || (/Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1)
  const code = el("input", { name: "code", autocomplete: "off", autocapitalize: "characters", autocorrect: "off", spellcheck: "false", required: true, placeholder: "ABCD-EFGH", value: from })
  const name = el("input", { name: "name", maxlength: "40", autocomplete: "off", value: /iPad/.test(navigator.userAgent) || (apple && !/iPhone/.test(navigator.userAgent)) ? "iPad" : /iPhone/.test(navigator.userAgent) ? "iPhone" : /Android/.test(navigator.userAgent) ? (/Mobile/.test(navigator.userAgent) ? "Android phone" : "Android tablet") : "Browser" })
  const said = el("p", { class: why ? "bad" : "faint", role: "status", text: why || "Run ttb phone on the computer. It shows a code that works once." })
  // An app that an iPhone puts on its Home Screen starts with nothing of what Safari knows, so it gets a code of its own.
  const first = apple && !installedApp() && isSecureContext ? el("p", { class: "hint", text: "To have it as an app, add this page to the Home Screen first (Share, then Add to Home Screen), open it there and type the code " + (from ? from + " " : "") + "in the app." }) : null
  $("app").className = "alone"
  $("app").replaceChildren(el("main", { class: "pair" }, el("img", { src: "/icon-192.png", alt: "", width: "72", height: "72" }), el("h1", { text: "Pair this device" }), el("form", { onsubmit: async (e) => {
    e.preventDefault()
    try {
      const r = await fetch("/pair?" + new URLSearchParams({ code: code.value, name: name.value }), { method: "POST" }), v = await r.json()
      if (!r.ok) throw new Error(v.error)
      setToken(v.token); localStorage.setItem("machine", v.machine || ""); history.replaceState(null, "", "/#/"); start()
    } catch (x) { said.className = "bad"; said.textContent = offline(x) ? "The computer doesn't answer. Is ttb phone still running?" : x.message }
  } }, said, el("label", {}, el("span", { text: "Code" }), code), el("label", {}, el("span", { text: "Name of this device" }), name), el("button", { class: "go", text: "Pair" })), first))
}
const installedApp = () => matchMedia("(display-mode: standalone)").matches || navigator.standalone === true
let offered = null
addEventListener("beforeinstallprompt", (e) => { e.preventDefault(); offered = e })

const choice = (label, value, all, set) => el("div", { class: "set" }, el("b", { text: label }), el("div", { class: "choice", role: "group", "aria-label": label }, all.map(([v, t]) => el("button", { text: t, "aria-pressed": String(v === value), onclick: () => { set(v); render() } }))))
const flip = (label, more, on, set, off) => el("button", { class: "row", role: "switch", "aria-checked": String(!!on), disabled: off, onclick: set }, el("span", {}, el("b", { text: label }), more ? el("small", { text: more }) : null), el("i", { class: "switch" + (on ? " on" : "") }))

function settings(part) {
  if (part === "keys") return keySettings()
  const box = el("div", { class: "list pad" }), group = (name, ...rows) => [el("h2", { text: name }), el("div", { class: "sheetcard" }, ...rows)]
  fill(box, async () => {
    const v = await ask("/api/devices"), me = v.devices.find((d) => d.this) || {}, secure = isSecureContext, can = secure && "PushManager" in window && "serviceWorker" in navigator
    const apple = /iPhone|iPad/.test(navigator.userAgent) || (/Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1)
    const why = !secure ? "This address isn't encrypted, so the browser allows neither this nor installing. See “On the phone” in the manual" : !can ? (apple ? "Add ttb to the Home Screen first and open it there" : "This browser has none for pages") : Notification.permission === "denied" ? "They are blocked in the settings of the browser" : "Also while ttb is closed"
    const install = installedApp() ? null : el("button", { class: "row", disabled: !secure, onclick: () => { if (offered) { offered.prompt(); offered = null } else dialog("Install ttb", el("div", { class: "ask" }, el("p", { text: apple ? "Press Share in Safari and choose Add to Home Screen. Open ttb from there, then pair it with a code from Add a Device: an app on the Home Screen starts with nothing of what Safari knows." : "Open the menu of the browser and choose Install app or Add to Home screen." }))) } }, sign("pull"), el("span", {}, el("b", { text: "Install as an App…" }), el("small", { text: secure ? "With its own sign, without the bars of the browser" : "Needs an address with HTTPS" })))
    return [
      install ? group("App", install) : null,
      group("Notifications", flip("When an agent needs you", why, me.push, () => doing(() => me.push ? unsubscribe() : subscribe(kept.done)).then(render), !can || Notification.permission === "denied"), flip("Also when a turn is done", "", me.push && me.done_too, () => doing(async () => { keep("done", !me.done_too); await subscribe(!me.done_too) }).then(render), !me.push), me.push ? el("button", { class: "row", onclick: () => doing(() => ask("/api/push/try", null, ""), "One is on its way.") }, el("span", {}, el("b", { text: "Send One to Try" }))) : null),
      group("Look", choice("Colors", kept.theme, [["ttb", "As in ttb"], ["dark", "Dark"], ["light", "Light"]], (x) => { keep("theme", x); paint() }), choice("Text of terminals", String(textSize()), ["9", "11", "12", "13", "15", "18"].map((x) => [x, x]), (x) => keep("size", +x))),
      group("Terminals", choice("Size of this screen", kept.fit, [["free", "If no window has it"], ["always", "Always"], ["ask", "If I ask"]], (x) => keep("fit", x)), el("button", { class: "row", onclick: () => go("#/settings/keys") }, el("span", {}, el("b", { text: "Keys" }), el("small", { text: "The row below a terminal" })), sign("next")), "wakeLock" in navigator ? flip("Keep the screen on", "While a tab is open", kept.awake, () => { keep("awake", !kept.awake); awake(); render() }) : null),
      group("Paired devices", ...v.devices.map((d) => el("div", { class: "tab" }, el("div", { class: "row" }, el("span", {}, el("b", { text: d.name }), el("small", { text: d.this ? "this one" : ago(d.seen) }))), el("button", { class: "quiet loss", text: "Forget", onclick: async () => { if (await sure("Forget " + d.name + "?", d.this ? "This device is out at once and needs a new code." : "It is out at once and needs a new code.", "Forget", true)) { await doing(() => ask("/api/forget", { name: d.name }, "")); if (d.this) { setToken(""); pairing() } else render() } } }))), el("button", { class: "row", onclick: addDevice }, sign("plus"), el("span", {}, el("b", { text: "Add a Device…" }), el("small", { text: "Shows a code that works once" })))),
      el("p", { class: "note", text: "ttb " + v.version + " on " + machine() }),
    ]
  })
  return page("Settings", [box], { up: "#/" })
}
const addDevice = () => doing(async () => {
  const v = await ask("/api/code", null, ""), n = v.qr.length, s = document.createElementNS("http://www.w3.org/2000/svg", "svg"), p = document.createElementNS("http://www.w3.org/2000/svg", "path")
  s.setAttribute("viewBox", "-3 -3 " + (n + 6) + " " + (n + 6)); s.setAttribute("class", "qr"); s.setAttribute("role", "img"); s.setAttribute("aria-label", "QR code")
  p.setAttribute("d", v.qr.flatMap((r, y) => [...r].map((b, x) => b === "1" ? "M" + x + " " + y + "h1v1h-1z" : "")).join("")); s.append(p)
  dialog("Add a device", el("div", { class: "ask center" }, s, el("p", { class: "code-big", text: v.code.slice(0, 4) + "-" + v.code.slice(4) }), el("p", { text: "Point the camera of the other device at it, or open " + v.url + " there and type the code. It is for one device and good for ten minutes." })))
})

async function subscribe(done) {
  // Asked for first: iPhones only allow it right after a press.
  if (await Notification.requestPermission() !== "granted") throw new Error("The browser wasn't allowed to show notifications.")
  const r = await navigator.serviceWorker.ready, { key } = await ask("/api/push"), raw = bytesOf(key.replace(/-/g, "+").replace(/_/g, "/") + "=".repeat((4 - key.length % 4) % 4))
  let s = await r.pushManager.getSubscription()
  // One made for another computer's key is of no use here.
  if (s && s.options.applicationServerKey && b64Of(new Uint8Array(s.options.applicationServerKey)) !== b64Of(raw)) { await s.unsubscribe(); s = null }
  s = s || await r.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: raw })
  await ask("/api/push", null, JSON.stringify({ endpoint: s.endpoint, done: !!done }))
}
async function unsubscribe() { await ask("/api/push", null, JSON.stringify({ endpoint: "" })); const s = await (await navigator.serviceWorker.ready).pushManager.getSubscription(); if (s) await s.unsubscribe() }

function keySettings() {
  const on = (kept.keys || USUAL_KEYS).slice(), mine = kept.own || [], box = el("div", { class: "keyset" }), row = el("div", { class: "keyset", role: "group", "aria-label": "Your row" })
  const save = () => { keep("keys", on); draw() }
  const draw = () => {
    row.replaceChildren(...on.map((k, i) => el("button", { text: k, "aria-label": (SPOKEN[k] || k) + ", change", onclick: () => menu(k, [i ? { icon: "back", label: "Further Left", go: () => { on.splice(i - 1, 0, on.splice(i, 1)[0]); save() } } : null, i < on.length - 1 ? { icon: "next", label: "Further Right", go: () => { on.splice(i + 1, 0, on.splice(i, 1)[0]); save() } } : null, { icon: "close", label: "Take Out", go: () => { on.splice(i, 1); save() } }]) })))
    box.replaceChildren(...[...Object.keys(KEYS), ...Object.keys(CTRL), ...PLAIN, ...mine].filter((k) => !on.includes(k)).map((k) => el("button", { text: k, "aria-label": SPOKEN[k], onclick: () => { on.push(k); save() } })))
  }
  draw()
  return page("Keys", [el("h2", { text: "Your row" }), row, el("h2", { text: "Press one to add it" }), box, el("div", { class: "buttons pad" }, el("button", { text: "The Usual Ones", onclick: () => { keep("keys", null); render() } }), el("button", { text: "Text of Your Own…", onclick: () => form("Text of your own", [{ name: "text", label: "Text", place: "git status" }, { name: "enter", label: "Press Enter after it", kind: "tick", value: true }], "Add", async (v) => { if (!v.text) throw new Error("There is no text yet."); const k = v.text + (v.enter ? "⏎" : ""); if (!mine.includes(k)) keep("own", mine.concat(k)); if (!on.includes(k)) on.push(k); keep("keys", on); render() }) }))], { up: "#/settings" })
}
let lock = null
async function awake() { try { if (kept.awake && current && !document.hidden) lock = lock && !lock.released ? lock : await navigator.wakeLock.request("screen"); else if (lock) { await lock.release(); lock = null } } catch (e) { /* The battery is low. */ } }
document.addEventListener("visibilitychange", () => awake())
