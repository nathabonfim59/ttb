// What everything else here is made of: small helpers, what is remembered, signs, and the talk with the computer.
const ESC = "\x1b", CR = "\r", LF = "\n"
const $ = (id) => document.getElementById(id)
const sleep = (ms) => new Promise((r) => setTimeout(r, ms))
const leaf = (path) => path.split(/[\\/]/).filter(Boolean).pop() || path || "/"
const above = (path) => { const at = path.replace(/[\\/]+$/, "").search(/[\\/][^\\/]*$/); return at < 0 ? path : at === 0 ? "/" : path.slice(0, at) }
const under = (dir, name) => dir.replace(/\/$/, "") + "/" + name
const many = (n, word) => n + " " + word + (n === 1 ? "" : "s")

function el(kind, props, ...kids) {
  const e = document.createElement(kind)
  for (const k in props || {}) {
    const v = props[k]
    if (v === undefined || v === null || v === false) continue
    if (k.startsWith("on")) e.addEventListener(k.slice(2), v)
    else if (k === "text") e.textContent = v
    else if (k === "class") e.className = v
    else if (k === "value" || k === "checked" || k === "disabled" || k === "hidden") e[k] = v
    else e.setAttribute(k, v === true ? "" : v)
  }
  e.append(...kids.flat().filter((k) => k !== null && k !== undefined && k !== false && k !== ""))
  return e
}

// Signs of our own, drawn on a field of 24.
const SIGNS = {
  back: "M15 5l-7 7 7 7", next: "M9 5l7 7-7 7", down: "M5 9l7 7 7-7", close: "M6 6l12 12M18 6L6 18", plus: "M12 5v14M5 12h14", more: "M5 12h.01M12 12h.01M19 12h.01",
  work: "M3 5h18v14H3zM7 9l3 3-3 3M13 15h4", inbox: "M3 13l3-8h12l3 8v6H3zM3 13h5l1.5 3h5L16 13h5", files: "M3 6h6l2 2h10v11H3z", changes: "M7 4v10M7 20v-2M17 20V10M17 4v2M7 16m-2 0a2 2 0 104 0 2 2 0 10-4 0M17 8m-2 0a2 2 0 104 0 2 2 0 10-4 0",
  search: "M10.5 4a6.5 6.5 0 110 13 6.5 6.5 0 010-13M15.5 15.5L20 20", settings: "M4 7h9M17 7h3M4 17h3M11 17h9M15 4.800v4.400M9 14.800v4.400", send: "M12 19V5M6 11l6-6 6 6", clip: "M19 11l-7.500 7.500a4 4 0 01-5.700-5.700L13 5.600a2.700 2.700 0 013.800 3.800L9.700 16.500a1.300 1.300 0 01-1.900-1.900L14 8.400",
  edit: "M4 20l1-4L16 5l3 3L8 19zM14 7l3 3", keys: "M3 7h18v10H3zM7 10.500h.01M11 10.500h.01M15 10.500h.01M8 14h8", fit: "M4 9V5h4M20 9V5h-4M4 15v4h4M20 15v4h-4", file: "M6 3h8l4 4v14H6zM14 3v4h4", check: "M5 12l5 5 9-10", branch: "M7 5v14M7 14c0-4 10-2 10-7M7 5m-2 0a2 2 0 104 0 2 2 0 10-4 0M7 19m-2 0a2 2 0 104 0 2 2 0 10-4 0M17 6m-2 0a2 2 0 104 0 2 2 0 10-4 0",
  hub: "M12 3a9 9 0 110 18 9 9 0 010-18M12 8v5M12 16h.01", split: "M3 5h18v14H3zM12 5v14", info: "M4 19V9M10 19V5M16 19v-7M21 19H3", trees: "M12 21v-7M12 14l-6-4V5M12 14l6-4V5M6 5h.01M18 5h.01", sidebar: "M3 5h18v14H3zM9 5v14", moon: "M19 14A8 8 0 1110 5a6.500 6.500 0 009 9", pull: "M12 4v12M6 11l6 6 6-6M5 20h14", history: "M12 7v5l3 2M4 12a8 8 0 108-8 8 8 0 00-7 4M4 4v4h4",
}
function sign(name) {
  const s = document.createElementNS("http://www.w3.org/2000/svg", "svg"), p = document.createElementNS("http://www.w3.org/2000/svg", "path")
  s.setAttribute("viewBox", "0 0 24 24"); s.setAttribute("aria-hidden", "true"); s.setAttribute("class", "sign"); p.setAttribute("d", SIGNS[name]); s.append(p)
  return s
}
const tool = (name, label, onclick, more) => el("button", { class: "tool", "aria-label": label, title: label, onclick, ...more }, sign(name))

// What this device remembers. Nothing of it is about what is in the terminals but messages that weren't sent yet.
const USUAL = { theme: "ttb", size: 0, fit: "free", keys: null, own: [], awake: false, done: false, typing: {}, sidebar: true }
const kept = { ...USUAL }
try { Object.assign(kept, JSON.parse(localStorage.getItem("kept") || "{}")) } catch (e) { /* As new. */ }
function keep(k, v) { kept[k] = v; localStorage.setItem("kept", JSON.stringify(kept)) }
const drafts = { get: (p) => sessionStorage.getItem("draft-" + p) || "", set: (p, s) => s ? sessionStorage.setItem("draft-" + p, s) : sessionStorage.removeItem("draft-" + p) }

let token = localStorage.getItem("token") || ""
function setToken(t) {
  token = t
  if (t) localStorage.setItem("token", t); else localStorage.removeItem("token")
  // The worker that shows notifications can't read the other place.
  try {
    const r = indexedDB.open("ttb", 1)
    r.onupgradeneeded = () => r.result.createObjectStore("kept")
    r.onsuccess = () => { const s = r.result.transaction("kept", "readwrite").objectStore("kept"); if (t) s.put(t, "token"); else s.delete("token") }
  } catch (e) { /* Private windows have none. */ }
}
const machine = () => localStorage.getItem("machine") || "ttb"

class Unpaired extends Error {}
const offline = (e) => e instanceof TypeError || e.name === "AbortError" || e.name === "TimeoutError" || e.gateway

async function ask(path, query, body, signal) {
  const r = await fetch(path + (query ? "?" + new URLSearchParams(query) : ""), { method: body === undefined ? "GET" : "POST", body, signal, headers: { Authorization: "Bearer " + token } })
  if (r.status === 204) return null
  let v
  try { v = await r.json() } catch (x) { if (x.name === "AbortError") throw x; const e = new Error("The computer doesn't answer."); e.gateway = true; throw e }
  if (r.status === 401) { if (token) { setToken(""); pairing(v.error) } throw new Unpaired(v.error) }
  if (!r.ok) throw new Error(v.error || "That didn't work.")
  return v
}
const call = (method, params) => ask("/api/call", { method }, JSON.stringify(params || {}))

// A program on the computer: what it printed, or why it failed.
async function run(argv, cwd, limit) { return call("exec", { argv, cwd: cwd || "~", limit: limit || 15000 }) }
async function must(argv, cwd, limit) {
  const r = await run(argv, cwd, limit)
  if (r.code === 124) throw new Error(argv[0] + " took too long and was ended.")
  if (r.code) throw new Error((r.err || r.out).trim() || argv[0] + " failed with code " + r.code + ".")
  return r.out
}
const unix = (path) => path.startsWith("/") || path.startsWith("~")

function bytesOf(b64) { const s = atob(b64), a = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) a[i] = s.charCodeAt(i); return a }
function b64Of(bytes) { let s = ""; for (let i = 0; i < bytes.length; i += 32768) s += String.fromCharCode.apply(null, bytes.subarray(i, i + 32768)); return btoa(s) }
const b64Text = (s) => b64Of(new TextEncoder().encode(s))

// Keys have to arrive in the order in which they were typed, so each pane has one request on its way at most.
const typing = new Map()
function type(pane, text) {
  let q = typing.get(pane)
  if (!q) typing.set(pane, q = { text: "", busy: null })
  q.text += text
  if (!q.busy) q.busy = (async () => {
    try { while (q.text) { const now = q.text; q.text = ""; await call("pane.send", { pane, data: b64Text(now) }) } } catch (e) { q.text = ""; failed(e) } finally { q.busy = null }
  })()
  return q.busy
}
const pasted = (text, bracketed) => bracketed ? ESC + "[200~" + text.split(ESC).join("").split(LF).join(CR) + ESC + "[201~" : text.split(LF).join(CR)

function ago(secs) {
  const d = Math.max(0, Date.now() / 1000 - secs)
  return d < 60 ? "now" : d < 3600 ? Math.floor(d / 60) + " min" : d < 86400 ? Math.floor(d / 3600) + " h" : d < 86400 * 30 ? many(Math.floor(d / 86400), "day") : new Date(secs * 1000).toLocaleDateString()
}
