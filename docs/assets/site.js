// The home page: one heart in characters behind everything. Scrolling goes into it, closing the window doesn't stop it.
import { heart } from "./heart.js"
const root = document.documentElement, at = id => document.getElementById(id), calm = matchMedia("(prefers-reduced-motion: reduce)").matches
const clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)), step = (a, b, v) => { const t = clamp((v - a) / (b - a)); return t * t * (3 - 2 * t) }

const pin = at("pin"), trip = at("trip"), last = at("last"), hero = at("hero"), facts = [...at("facts").children], pulse = at("pulse")
await document.fonts.load("700 40px Teletype").catch(() => {})
const view = heart(at("blood"))
if (!view) root.classList.remove("live")
const live = view && !calm

// The headline is the button that closes the window.
const big = document.createElement("button"); big.type = "button"
const words = (a, b) => { big.textContent = ""; for (const w of [a, b]) { const s = document.createElement("span"); s.textContent = w; big.append(s, " ") } }
words("Close the", "window."); at("big").replaceChildren(big)
let open = true
const flip = () => { open = !open; pin.classList.toggle("off", !open); open ? words("Close the", "window.") : words("It never", "stopped."); if (!live) still() }
big.onclick = at("win").onclick = flip

const s = { x: 0, y: 0, open: 1, dive: 0, inside: 0, fly: 0, beat: 0, wide: 1 }
const still = () => { if (!view) return; s.open = open ? 1 : 0; s.beat = .5; view(s) }

// The programs that flow by.
const flow = live ? ["zsh", "npm run dev", "claude", "ssh devbox", "vim", "make test", "codex", "htop", "git log"].map((name, i, all) => { const e = document.createElement("b"); e.textContent = name; at("cells").append(e); return { e, name, z: i / all.length, a: i * 2.4 } }) : []

let px = 0, py = 0, scroll = 0, phase = 0, line = "", tick = 0, then = 0, alive = 1
addEventListener("pointermove", e => { px = e.clientX / innerWidth * 2 - 1; py = 1 - e.clientY / innerHeight * 2 })
const spans = [[.36, .52], [.54, .68], [.7, .82], [.85, 2]]
const go = now => {
  requestAnimationFrame(go)
  const dt = Math.min(.05, (now - then) / 1000); then = now
  const r = trip.getBoundingClientRect(), onTrip = r.bottom > 0, onLast = last.getBoundingClientRect().top < innerHeight
  if (!onTrip && !onLast || document.hidden) return
  scroll += (clamp(-r.top / (r.height - innerHeight)) - scroll) * (1 - Math.exp(-dt * 9))
  const p = onTrip ? scroll : 0
  // The heart stops where the plug is pulled, and starts again after it.
  const dead = step(.715, .74, p) * (1 - step(.835, .85, p)); alive += ((1 - dead) - alive) * .15
  phase += dt * 1.05 * (alive > .3 ? 1 : 0)
  const t = phase % 1; s.beat = (Math.exp(-(((t - .12) * 13) ** 2)) + .55 * Math.exp(-(((t - .36) * 13) ** 2))) * alive
  s.x += (px - s.x) * .08; s.y += (py - s.y) * .08
  s.open += ((onTrip && open && p < .12 ? 1 : 0) - s.open) * .07
  s.dive = step(.05, .34, p); s.inside = step(.29, .36, p); s.alive = alive; s.fly += dt * (.5 + s.beat * 2.2) * alive; s.time = (s.time || 0) + dt * (alive * .85 + .15); s.wide = onTrip ? 1 : 0
  view(s)
  if (onTrip) {
    const gone = step(.05, .13, p); hero.style.opacity = 1 - gone; hero.style.visibility = gone > .98 ? "hidden" : ""; hero.style.transform = `scale(${1 + gone * .35})`
    facts.forEach((f, i) => { const v = step(spans[i][0], spans[i][0] + .02, p) * (1 - step(spans[i][1] - .015, spans[i][1], p)); f.style.opacity = v; f.style.transform = `translateY(${(1 - v) * 40}px)` })
    const back = p > .84
    flow.forEach((c, i) => {
      c.z -= dt * (.05 + s.beat * .3) * alive; if (c.z < .06) c.z += 1
      const k = .16 / c.z, R = Math.min(innerWidth * .5, innerHeight * .75)
      c.e.style.transform = `translate(-50%, -50%) translate(${Math.cos(c.a) * R * k * 1.4}px, ${(Math.sin(c.a) * .8 - .25) * R * k}px) scale(${k * 1.1})`
      c.e.style.opacity = s.inside * step(1, .75, c.z) * step(.06, .12, c.z) * (back ? (i % 3 ? 0 : 1) : alive)
      if (back && i % 3 == 0) c.e.textContent = "zsh"; else c.e.textContent = c.name
    })
  }
  tick += dt; if (tick > .035) { tick = 0; line = (line + "_.-~=/|"[Math.min(6, Math.floor(s.beat * 7))]).slice(-Math.ceil(innerWidth / 10.5)); pulse.textContent = line }
}
if (live) requestAnimationFrame(go); else if (view) { still(); addEventListener("resize", still); matchMedia("(prefers-color-scheme: dark)").addEventListener("change", still) }

// How long it has been going on, also while nobody looked. Kept in this browser only.
{
  let from = Date.now()
  try { from = +localStorage.getItem("beating") || from; localStorage.setItem("beating", from) } catch { }
  const since = at("since"), two = n => String(n).padStart(2, "0")
  const tell = () => { const n = Math.floor((Date.now() - from) / 1000), d = Math.floor(n / 86400); since.textContent = `For ${d ? `${d} ${d == 1 ? "day" : "days"} and ` : ""}${two(Math.floor(n / 3600) % 24)}:${two(Math.floor(n / 60) % 60)}:${two(n % 60)}, since you first came here. Close the tab and come back: it goes on.` }
  since.hidden = false; tell(); setInterval(tell, 1000)
}

{
  // An agent that gives work to another one, as `NAME skill` tells it to.
  const box = at("player"), name = box.dataset.name
  const steps = [
    [`worktree new fix-login --agent codex --task "Fix the login redirect"`, "gives it away", "The login redirect is a task\nof its own. Codex gets it."],
    ["wait %7 --until waiting,done", "sleeps until it matters", "I'll go on with the cart\nuntil it needs me."],
    ["capture %7 --tail 30", "reads its screen", "It asks which page to go to."],
    ["send %7 'Back to where they came from' --enter", "answers", "They should land where they\nwere. I told it so."],
  ]
  const two = document.createElement("div"); two.className = "two"; const left = document.createElement("div"), right = document.createElement("div"); right.className = "none"; two.append(left, right)
  const list = document.createElement("ol"); box.append(two, list); box.hidden = false
  let run = 0
  const wait = ms => new Promise(done => setTimeout(done, calm ? 0 : ms))
  const write = (to, head, text) => { to.textContent = ""; const s = document.createElement("small"); s.textContent = head; to.append(s, text) }
  const asks = "> Fix the login redirect\n\nAfter signing in, go to the\nstart page or back to where\nthey came from?"
  const after = ["", "> Fix the login redirect\n\nReading src/login.ts", asks, asks, "> Back to where they came from\n\nEdited src/login.ts  +4 -1\n12 tests passed. Done."]
  const state = n => { write(left, "%3 claude", ["> Fix the login, then the cart", ...steps.slice(0, n).map(s => s[2])].slice(n > 2 ? -2 : 0).join("\n\n")); write(right, "%7 codex", after[n]); right.classList.toggle("none", !n) }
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
  steps.forEach((s, i) => { const li = document.createElement("li"), b = document.createElement("button"), w = document.createElement("i"); b.type = "button"; w.textContent = s[1]; b.append(`${name} ${s[0]}`, w); b.onclick = () => play(i); li.append(b); list.append(li) })
  state(0)
  const once = new IntersectionObserver(e => { if (e[0].isIntersecting) { once.disconnect(); play(0) } }, { threshold: .6 }); once.observe(box)

  for (const pre of document.querySelectorAll("#install pre")) {
    if (!navigator.clipboard) break
    const b = document.createElement("button"); b.type = "button"; b.className = "copy"; b.textContent = "Copy"; pre.before(b)
    b.onclick = () => navigator.clipboard.writeText(pre.textContent).then(() => { b.textContent = "Copied"; setTimeout(() => b.textContent = "Copy", 1500) }, () => b.textContent = "Select it by hand")
  }
}
