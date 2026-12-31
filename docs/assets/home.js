// The home page: a window whose shells go on when it is closed, an agent that gives work to another one, and the pictures.
import { words as says, tag, fill } from "./words.js"
const at = id => document.getElementById(id), calm = matchMedia("(prefers-reduced-motion: reduce)").matches
const make = (tag, props = {}, ...inside) => { const e = Object.assign(document.createElement(tag), props); e.append(...inside); return e }

{
  const win = at("win"), stage = at("stage"), behind = at("behind"), big = at("big"), tabs = [...at("tabs").querySelectorAll("button")], headline = big.textContent
  // The dev server. It writes whether anything shows it or not.
  const line = (who, what, code, ms) => { const p = [make("span", { className: who == "api" ? "cyan" : "magenta" }, who.padEnd(5))]; p.push(what.padEnd(code ? 19 : 0)); if (code) p.push(make(code < 400 ? "em" : "mark", {}, String(code)), `${ms} ms`.padStart(8)); return p }
  const asked = [["GET  /cart", 200], ["POST /cart/coupon", 200], ["GET  /products", 200], ["POST /checkout", 402], ["GET  /cart", 200], ["POST /checkout", 200], ["GET  /orders/88", 200]]
  const logs = [...document.querySelectorAll("[data-log]")], lines = [["api", "ready on localhost:3000"]]; let n = 0, hook = 4121
  const next = () => { lines.push(n % 4 == 3 ? ["jobs", `webhook ${hook++} sent`] : ["api", ...asked[n % asked.length], 6 + n * 7 % 29]); n++; if (lines.length > 40) lines.shift() }
  for (let i = 0; i < 7; i++) next()
  const last = make("code")
  const paint = () => { for (const l of logs) l.replaceChildren(make("span", {}, ...lines.slice(-22).flatMap((x, i) => [i ? "\n" : "", ...line(...x)]))); last.replaceChildren(...line(...lines.at(-1))) }
  paint(); if (!calm) setInterval(() => { if (!document.hidden) { next(); paint() } }, 1300)
  const busy = at("busy"), run = busy.textContent; let dots = 0
  if (!calm) setInterval(() => busy.textContent = run + ".".repeat(dots = dots % 3 + 1), 500)

  const show = tab => { tabs.forEach(b => b.setAttribute("aria-pressed", b.dataset.tab == tab)); for (const p of at("panes").children) p.hidden = p.dataset.pane != tab; if (tab == "hooks") seen("hooks", "") }
  const waits = new Set(["yen", "hooks"])
  const seen = (tab, dot) => {
    const b = tabs.find(x => x.dataset.tab == tab); b.classList.remove("news"); b.querySelector(".dot").className = "dot " + dot; waits.delete(tab)
    at("needs").textContent = waits.size ? `${waits.size} agent${waits.size > 1 ? "s need" : " needs"} you` : ""
  }
  for (const b of tabs) b.onclick = () => show(b.dataset.tab)
  const views = [...at("rail").children]
  for (const b of views) b.onclick = () => { views.forEach(v => v.setAttribute("aria-pressed", v == b)); for (const v of at("panel").children) v.hidden = v.dataset.view != b.dataset.show }
  const answer = yes => {
    const box = win.querySelector(".answers"); box.textContent = yes ? "  > Yes\n\n" : "  > No\n\n  Then I'll leave the table as it is."; seen("yen", yes ? "blue" : "green")
    if (yes) ["  014_currency.sql  ", "applied\n", "  48,210 rows in 49 batches\n", "\n  Done. Prices can be in yen."].forEach((t, i) => setTimeout(() => { box.append(t); if (i == 3) seen("yen", "green") }, calm ? 0 : 500 + i * 700))
  }
  at("yes").onclick = () => answer(true); at("no").onclick = () => answer(false)

  // Closed: the shells as a list, with what the server prints right now.
  const flip = open => {
    stage.classList.toggle("off", !open); behind.hidden = open; win.inert = !open; big.textContent = open ? headline : says.stopped.join(/^(zh|ja)/.test(tag) ? "" : " ")
    if (!open) at("going").replaceChildren(...tabs.map(b => make("p", {}, b.querySelector(".dot")?.cloneNode() ?? make("i", { className: "dot" }), make("span", {}, [...b.childNodes].filter(x => x.nodeType == 3).map(x => x.data).join("")), b.dataset.tab == "server" ? last : make("code", {}, { steps: "bash", coupon: "claude", yen: "claude", hooks: "codex" }[b.dataset.tab]))))
    at(open ? "shut" : "open").focus({ preventScroll: true })
  }
  at("shut").onclick = () => flip(false); at("open").onclick = () => flip(true)
}

// How long it has been going on, also while nobody looked. Kept in this browser only.
{
  let from = Date.now()
  try { from = +localStorage.getItem("beating") || from; localStorage.setItem("beating", from) } catch { }
  const two = n => String(n).padStart(2, "0"), form = new Intl.PluralRules(tag), long = at("long"), short = at("since")
  const tell = () => {
    const n = Math.floor((Date.now() - from) / 1000), d = Math.floor(n / 86400), time = `${two(Math.floor(n / 3600) % 24)}:${two(Math.floor(n / 60) % 60)}:${two(n % 60)}`
    const all = d ? fill(says.days[form.select(d)] ?? says.days.other, { n: d, time }) : time
    long.textContent = fill(says.since, { time: all }); short.replaceChildren(make("i", { className: "dot green" }), all)
  }
  long.hidden = short.hidden = false; tell(); setInterval(tell, 1000)
}

{
  // An agent that gives work to another one, as `NAME skill` tells it to.
  const box = at("player"), name = box.dataset.name, { ask, task, answer, steps: did, screen } = says.play
  const steps = [
    `worktree new fix-login --agent codex --task "${task}"`,
    "wait %7 --until waiting,done",
    "capture %7 --tail 30",
    `send %7 '${answer}' --enter`,
  ].map((command, i) => [command, did[i].does, did[i].says])
  const left = make("div"), right = make("div", { className: "none" }), list = make("ol")
  box.append(make("div", { className: "two" }, left, right), list); box.hidden = false
  let run = 0
  const wait = ms => new Promise(done => setTimeout(done, calm ? 0 : ms))
  const write = (to, head, text) => to.replaceChildren(make("small", {}, head), text)
  const asks = `> ${task}\n\n${screen.asks}`
  const after = ["", `> ${task}\n\n${screen.reads}`, asks, asks, `> ${answer}\n\n${screen.done}`]
  const state = n => { write(left, "%3 claude", [`> ${ask}`, ...steps.slice(0, n).map(s => s[2])].slice(n > 2 ? -2 : 0).join("\n\n")); write(right, "%7 codex", after[n]); right.classList.toggle("none", !n) }
  const play = async from => {
    const me = ++run
    for (let n = from; n < steps.length; n++) {
      if (me != run) return
      state(n); [...list.children].forEach((li, i) => li.firstChild.classList.toggle("now", i == n)); await wait(450)
      if (n == 1) for (let i = 0; i < 5 && !calm; i++) { if (me != run) return; write(right, "%7 codex", after[1] + ".".repeat(i % 3 + 1)); await wait(320) }
      if (me != run) return
      state(n + 1); await wait(2300)
    }
  }
  steps.forEach((s, i) => list.append(make("li", {}, make("button", { type: "button", onclick: () => play(i) }, `${name} ${s[0]}`, make("i", {}, s[1])))))
  state(0)
  const once = new IntersectionObserver(e => { if (e[0].isIntersecting) { once.disconnect(); play(0) } }, { threshold: .6 }); once.observe(box)
}

// Beside each other on a wide screen: a press on a name shows its picture.
const views = [...document.querySelectorAll(".views article")]
for (const v of views) {
  const h = v.querySelector("h3"), b = make("button", { type: "button" }, ...h.childNodes); h.append(b)
  b.setAttribute("aria-pressed", v.classList.contains("now"))
  b.onclick = () => views.forEach(x => { x.classList.toggle("now", x == v); x.querySelector("h3 button").setAttribute("aria-pressed", x == v) })
}

if (navigator.clipboard) for (const pre of document.querySelectorAll("#install pre, .orders > div:first-child pre")) {
  const b = make("button", { type: "button", className: "copy" }, says.copy), box = make("div", { className: "code" }); pre.replaceWith(box); box.append(pre, b)
  b.onclick = () => navigator.clipboard.writeText(pre.textContent).then(() => { b.textContent = says.copied; setTimeout(() => b.textContent = says.copy, 1500) }, () => b.textContent = says.by_hand)
}
