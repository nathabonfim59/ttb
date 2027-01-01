"use strict"
// Keeps the app itself, so that it opens without a connection, and shows notifications. What is in the terminals is never kept.
const NAME = "ttb-VERSION", FILES = ["/", "/app.js", "/app.css", "/app.webmanifest", "/icon-192.png", "/icon-512.png", "/icon-apple.png", "/badge.png"]

addEventListener("install", (e) => e.waitUntil(caches.open(NAME).then((c) => c.addAll(FILES)).then(() => skipWaiting())))
addEventListener("activate", (e) => e.waitUntil((async () => {
  for (const k of await caches.keys()) if (k !== NAME) await caches.delete(k)
  await clients.claim()
})()))

addEventListener("fetch", (e) => {
  const at = new URL(e.request.url)
  if (e.request.method !== "GET" || at.origin !== location.origin) return
  const path = at.pathname === "/share" ? "/" : at.pathname
  if (!FILES.includes(path)) return
  // The computer's own is newest; what was kept is for when it can't be reached or takes long.
  e.respondWith((async () => {
    const kept = await caches.match(path)
    const fresh = fetch(path, { cache: "no-store" }).then((r) => { if (r.ok) { const c = r.clone(); caches.open(NAME).then((x) => x.put(path, c)) } return r })
    if (!kept) return fresh
    return Promise.race([fresh.then((r) => r.ok ? r : kept).catch(() => kept), new Promise((r) => setTimeout(r, 2500, kept))])
  })())
})

function token() {
  return new Promise((done) => {
    const r = indexedDB.open("ttb", 1)
    r.onupgradeneeded = () => r.result.createObjectStore("kept")
    r.onerror = () => done("")
    r.onsuccess = () => { const q = r.result.transaction("kept").objectStore("kept").get("token"); q.onsuccess = () => done(q.result || ""); q.onerror = () => done("") }
  })
}

// The message itself is empty: what happened is asked of the computer, so nobody in between learns it.
addEventListener("push", (e) => e.waitUntil((async () => {
  let shown = 0
  try {
    const stop = new AbortController(), timer = setTimeout(() => stop.abort(), 8000)
    const r = await fetch("/api/all", { headers: { Authorization: "Bearer " + await token() }, signal: stop.signal })
    clearTimeout(timer)
    if (r.ok) {
      const all = (await r.json()).agents.agents.filter((a) => !a.handled)
      const waits = all.filter((a) => a.status === "waiting"), news = waits.length ? waits : all.filter((a) => a.status === "done").sort((a, b) => b.since - a.since).slice(0, 1)
      if (self.navigator.setAppBadge) waits.length ? navigator.setAppBadge(waits.length) : navigator.clearAppBadge()
      for (const a of news.slice(0, 4)) {
        const where = a.cwd.split(/[\\/]/).pop()
        await registration.showNotification(a.agent + (a.status === "waiting" ? " needs you" : " is done") + (where ? " in " + where : ""), { body: (a.prompt || a.message || a.title || "").slice(0, 300), tag: "pane-" + a.pane, renotify: true, icon: "/icon-192.png", badge: "/badge.png", data: "#/pane/" + a.pane })
        shown++
      }
    }
  } catch (x) { /* The computer is out of reach. */ }
  if (!shown) await registration.showNotification("An agent has news for you", { body: "Open ttb to see what it is.", tag: "news", icon: "/icon-192.png", badge: "/badge.png", data: "#/inbox" })
})()))

addEventListener("notificationclick", (e) => {
  e.notification.close()
  e.waitUntil((async () => {
    for (const c of await clients.matchAll({ type: "window", includeUncontrolled: true })) { await c.focus(); c.postMessage({ go: e.notification.data }); return }
    await clients.openWindow("/" + e.notification.data)
  })())
})
