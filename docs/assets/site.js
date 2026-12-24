// The home page. One state goes on by itself; what is open only shows it, as in the program.
{
  const at = id => document.getElementById(id), live = at("live"), stage = live.querySelector(".stage")
  const calm = matchMedia("(prefers-reduced-motion: reduce)").matches
  // Text with marks: "g:200" is green. Texts are put in as text, never as markup.
  const line = (to, parts, kind = "") => {
    const p = document.createElement("p"); p.className = kind
    for (const part of [].concat(parts)) {
      const m = /^([gybvtd]):([\s\S]*)$/.exec(part), s = document.createElement("span")
      if (m) s.className = m[1]
      s.textContent = m ? m[2] : part; p.append(s)
    }
    to.append(p); return p
  }

  // The paper: a ring of printed lines, on a strip that bends as it comes up.
  const LINES = 32, HIGH = 64, WIDE = 1024
  const roll = (() => {
    const canvas = at("roll"), gl = canvas.getContext("webgl", { antialias: true, alpha: true, premultipliedAlpha: false })
    if (!gl) return { print() {}, frame() {} }
    const sheet = document.createElement("canvas"); sheet.width = WIDE; sheet.height = LINES * HIGH
    const ink = sheet.getContext("2d"), fill = (y, h) => { ink.fillStyle = "#f4eee2"; ink.fillRect(0, y, WIDE, h) }
    fill(0, sheet.height)
    const shader = (kind, text) => { const s = gl.createShader(kind); gl.shaderSource(s, text); gl.compileShader(s); return s }
    const prog = gl.createProgram()
    gl.attachShader(prog, shader(gl.VERTEX_SHADER, `attribute vec3 p; attribute vec3 q; uniform vec2 size; uniform vec4 put; varying vec2 uv; varying float lit; varying float deep;
      void main() { uv = q.xy; lit = q.z; vec3 a = p; float c = cos(put.w), s = sin(put.w); a.xy = vec2(c * a.x - s * a.y, s * a.x + c * a.y); a.xy += put.xy; float d = 4.0 + a.z; deep = a.z;
      gl_Position = vec4(a.x * 4.0 * size.y / size.x, a.y * 4.0, (a.z + 1.0) * .1 * d, d); }`))
    gl.attachShader(prog, shader(gl.FRAGMENT_SHADER, `precision highp float; uniform sampler2D ink; uniform float shade; varying vec2 uv; varying float lit; varying float deep;
      void main() { float row = fract(uv.y * ${LINES}.0) - .5; vec2 hole = vec2((min(uv.x, 1.0 - uv.x) - .035) * ${(WIDE / HIGH).toFixed(1)}, row); float h = length(hole); if (h < .2) discard;
      float edge = smoothstep(0.0, .16, uv.x) * smoothstep(0.0, .16, 1.0 - uv.x);
      if (shade > 0.0) { gl_FragColor = vec4(.12, 0.0, .02, shade * edge); return; }
      vec3 c = texture2D(ink, uv).rgb; float band = mod(floor(uv.y * ${LINES}.0), 2.0) * .035; c *= 1.0 - band;
      if (!gl_FrontFacing) c = vec3(.86, .8, .74); c *= mix(vec3(.6, .42, .4), vec3(1.05, 1.03, 1.0), clamp(lit, 0.0, 1.0)); gl_FragColor = vec4(c, 1.0); }`))
    gl.linkProgram(prog)
    if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) { console.error(gl.getProgramInfoLog(prog)); return { print() {}, frame() {} } }
    gl.useProgram(prog)
    const PARTS = 120, mesh = new Float32Array((PARTS + 1) * 12); gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer())
    for (const [n, from] of [["p", 0], ["q", 12]]) { const a = gl.getAttribLocation(prog, n); gl.enableVertexAttribArray(a); gl.vertexAttribPointer(a, 3, gl.FLOAT, false, 24, from) }
    const u = Object.fromEntries(["size", "put", "shade"].map(n => [n, gl.getUniformLocation(prog, n)]))
    gl.bindTexture(gl.TEXTURE_2D, gl.createTexture()); gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, false)
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, sheet); gl.generateMipmap(gl.TEXTURE_2D)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR_MIPMAP_LINEAR)
    const ext = gl.getExtension("EXT_texture_filter_anisotropic"); if (ext) gl.texParameterf(gl.TEXTURE_2D, ext.TEXTURE_MAX_ANISOTROPY_EXT, 8)
    gl.enable(gl.BLEND); gl.blendFuncSeparate(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA, gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.enable(gl.DEPTH_TEST); gl.depthFunc(gl.LEQUAL)
    let head = 0, moved = 0, fresh = true, bend = 0
    return {
      // Prints on the next line. `red` is for what happens to the window.
      print(text, red) {
        const y = head % LINES * HIGH; fill(y, HIGH); ink.font = `700 ${red ? 46 : 38}px "Teletype", "Courier New", monospace`; ink.textBaseline = "middle"
        // Struck by hand: some letters harder than others.
        let x = 88; for (const c of text) { ink.fillStyle = red ? "#a3182a" : `rgba(48,14,20,${.78 + Math.random() * .22})`; ink.fillText(c, x, y + HIGH / 2 + 3 + (Math.random() - .5) * 2.4); x += red ? 28 : 23 }
        head++; fresh = true
      },
      frame(time, open) {
        const high = canvas.clientHeight, wide = canvas.clientWidth, dense = Math.min(devicePixelRatio, 2)
        if (canvas.width != Math.round(wide * dense) || canvas.height != Math.round(high * dense)) { canvas.width = Math.round(wide * dense); canvas.height = Math.round(high * dense) }
        gl.viewport(0, 0, canvas.width, canvas.height); gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT)
        if (fresh) { gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, sheet); gl.generateMipmap(gl.TEXTURE_2D); fresh = false }
        moved += (head - moved) * (calm ? 1 : .09); bend += ((open ? 1 : 0) - bend) * (calm ? 1 : .06)
        const small = wide < 860, half = small ? .6 : .78, long = small ? 3.5 : 5.2, step = long / PARTS
        let y = -1.55, z = .35 - bend * .1
        for (let i = 0; i <= PARTS; i++) {
          const s = i / PARTS, k = Math.max(0, s - .5) / .5
          const a = .12 + .34 * Math.sin(s * 5.2 - time * .55) * (.5 + s) - k * k * (small ? 7 : 4.6) + scrollY / high * .5
          const n = .78 + Math.sin(a) * .7, t = (moved - 2.2 - s * long / (half * 2) * WIDE / HIGH) / LINES
          mesh.set([-half, y, z, 0, t, n, half, y, z, 1, t, n], i * 12)
          y += Math.cos(a) * step; z += Math.sin(a) * step
        }
        gl.bufferData(gl.ARRAY_BUFFER, mesh, gl.DYNAMIC_DRAW); gl.uniform2f(u.size, wide, high)
        const x = small ? .06 : (wide / high) * .5, turn = small ? -.1 : -.16
        gl.depthMask(false); gl.uniform1f(u.shade, .5); gl.uniform4f(u.put, x + .07, -.09, 0, turn); gl.drawArrays(gl.TRIANGLE_STRIP, 0, (PARTS + 1) * 2)
        gl.depthMask(true); gl.uniform1f(u.shade, 0); gl.uniform4f(u.put, x, 0, 0, turn); gl.drawArrays(gl.TRIANGLE_STRIP, 0, (PARTS + 1) * 2)
      },
    }
  })()

  // What runs.
  const calls = [["GET  /cart         ", "g:200", 8], ["POST /cart/coupon  ", "g:200", 14], ["GET  /products     ", "g:200", 11], ["POST /checkout     ", "y:402", 31], ["GET  /cart         ", "g:200", 6], ["POST /checkout     ", "g:200", 42]]
  const asked = [["d:> Shops in Japan need prices in yen."], [""], ["It can be done. The migration adds a column and fills it in batches, so nothing is locked for long."], [""], ["Edited  014_currency.sql  ", "g:+18"], ["Edited  store.ts          ", "g:+6 ", "y:-2"], [""]]
  let open = true, held = calm, ticks = 0, missed = 0, agent = "asks", since = 0, webhook = 4121
  const log = at("log")
  const say = parts => { line(log, parts, "new"); roll.print(parts.map(p => p.replace(/^[gybvtd]:/, "")).join("")); if (!open) missed++; while (log.children.length > 24) log.firstChild.remove() }
  const call = () => {
    if (ticks % 5 == 4) return say(["v:jobs  ", `webhook ${webhook++} sent`])
    const c = calls[ticks % calls.length]; say(["t:api   ", c[0], c[1], `  ${String(c[2]).padStart(3)} ms`])
  }
  const paint = () => {
    const a = at("agent"); a.textContent = ""; asked.forEach((l, i) => line(a, l, i == 1 || i > 2 ? "long" : ""))
    if (agent == "asks") {
      line(a, "Allow this command?  make migrate")
      for (const text of ["> 1. Yes", "  2. No"]) {
        const b = document.createElement("button"); b.type = "button"; b.textContent = text; a.append(b)
        if (text.includes("Yes")) b.onclick = () => { agent = "works"; since = ticks; tell("CLAUDE MAY RUN IT"); paint() }
      }
    } else {
      line(a, "d:> Yes"); line(a, ["b:● ", `make migrate  ${Math.min((ticks - since) * 1000, 6000)} of 6000 rows`])
      if (agent == "done") line(a, ["g:✓ ", "Done. Every price has a currency."])
    }
    const dot = { asks: "var(--amber)", works: "var(--blue)", done: "var(--green)" }[agent], t = at("tabs"); t.textContent = ""
    for (const [name, kind, color] of [["storefront", "b"], ["Checkout steps", "span"], ["Prices in yen", "span", dot], ["Dev server", "span"], ["payments-api", "b"], ["Webhook retries", "span", "var(--green)"]]) {
      const e = document.createElement(kind); e.textContent = name; if (color) e.style.setProperty("--dot", color); if (name == "Prices in yen") e.className = "on"; t.append(e)
    }
    at("needs").textContent = agent == "asks" ? "1 agent needs you" : agent == "works" ? "1 agent works" : "1 agent is done"
  }
  const tell = text => { roll.print(text, true); at("heard").textContent = text.toLowerCase() }

  // The headline is the switch.
  const head = at("head"), whole = document.createElement("button"); whole.type = "button"
  const strike = (text, first) => {
    whole.textContent = ""; whole.setAttribute("aria-label", text + (open ? "" : " Open it again.")); let i = 0
    for (const w of text.split(" ")) {
      const word = document.createElement("span"); word.className = "word"; word.ariaHidden = "true"
      for (const c of w) { const k = document.createElement("span"); k.className = "key"; k.textContent = c; k.style.setProperty("--i", i++ + (first ? 4 : 0)); k.style.setProperty("--r", (Math.random() * 2 - 1).toFixed(2)); word.append(k) }
      whole.append(word, " ")
    }
  }
  const shut = () => {
    if (!open) return
    open = false; missed = 0; live.classList.add("gone"); at("again").hidden = false
    tell("WINDOW CLOSED"); strike("The shells keep running.")
  }
  const show_as = as => {
    stage.dataset.as = as; at("title").textContent = as == "terminal" ? "Terminal" : "shop"
    if (missed) { const p = document.createElement("p"); p.className = "away"; p.textContent = `-- ${missed} lines while it was closed --`; const own = [...log.children].slice(-Math.min(missed, 3))[0]; own ? own.before(p) : log.append(p) }
    tell(`BACK ${as == "phone" ? "ON A PHONE" : "IN A " + as.toUpperCase()}`); open = true; missed = 0; live.classList.remove("gone"); at("again").hidden = true
    strike({ window: "Close the window.", terminal: "Close the terminal.", phone: "Drop the phone." }[as]); at("cross").setAttribute("aria-label", whole.getAttribute("aria-label"))
  }
  whole.onclick = () => open ? shut() : show_as("window")
  at("cross").onclick = () => { shut(); at("again").querySelector("button").focus({ preventScroll: true }) }
  at("again").querySelectorAll("button").forEach(b => b.onclick = () => { show_as(b.dataset.as); at("cross").focus({ preventScroll: true }) })
  head.textContent = ""; head.append(whole); strike("Close the window.", true)

  const hold = at("hold"), mark = () => { hold.textContent = held ? "Play" : "Pause"; at("fold").classList.toggle("still-now", held && !calm) }
  hold.onclick = () => { held = !held; mark() }
  stage.hidden = hold.hidden = false; mark(); paint()
  if (!calm) at("fold").addEventListener("pointermove", e => { if (e.pointerType == "mouse") { stage.style.setProperty("--x", e.clientX / innerWidth * 2 - 1); stage.style.setProperty("--y", e.clientY / innerHeight * 2 - 1) } })

  let seen = true, last = 0, clock = 0; new IntersectionObserver(e => seen = e[0].isIntersecting).observe(at("fold"))
  const go = now => {
    const gone = Math.min(now - last, 60); last = now
    if (seen && !document.hidden) { if (!held) clock += gone / 1000; roll.frame(clock, open) }
    requestAnimationFrame(go)
  }
  document.fonts.load('700 40px "Teletype"').catch(() => {}).then(() => {
    tell("SERVER STARTED"); for (; ticks < 24; ticks++) call(); while (log.children.length > 9) log.firstChild.remove(); requestAnimationFrame(go)
  })
  setInterval(() => {
    if (held || document.hidden || !seen) return
    ticks++; call(); if (agent == "works" && ticks - since > 6) { agent = "done"; tell("CLAUDE IS DONE") }
    if (agent != "asks") paint()
  }, 900)

  // Commands and what they do. The answers are those of the program.
  const box = at("player"), name = document.querySelector("header .name").textContent
  const steps = [
    ["split %3 --h", "%7", "a second pane"],
    ["send %7 'make test' --enter", "", "types into it"],
    ["wait %7 --until free", "", "until it is done"],
    ["capture %7 --tail 2", "35 passed, 1 skipped\nshop $", "reads the end"],
  ]
  const two = document.createElement("div"); two.className = "two"; const left = document.createElement("div"), right = document.createElement("div"); right.className = "none"; two.append(left, right)
  const list = document.createElement("ol"); box.append(two, list); box.hidden = false
  let run = 0, told = ["shop $ ./check.sh"]
  const wait = ms => new Promise(done => setTimeout(done, calm ? 0 : ms))
  const write = (to, head, text) => { to.textContent = ""; const s = document.createElement("small"); s.textContent = head; to.append(s, text) }
  const after = [["", false], ["shop $ ", true], ["shop $ make test", true], ["shop $ make test\n35 passed, 1 skipped\nshop $ ", true], ["shop $ make test\n35 passed, 1 skipped\nshop $ ", true]]
  const state = n => { write(left, "%3, the script", steps.slice(0, n).map(s => s[1]).filter(Boolean).join("\n")); write(right, "%7", after[n][0]); right.classList.toggle("none", !after[n][1]) }
  const play = async from => {
    const me = ++run
    for (let n = from; n < steps.length; n++) {
      if (me != run) return
      state(n); [...list.children].forEach((li, i) => li.firstChild.classList.toggle("now", i == n)); await wait(450)
      if (n == 1 && !calm) for (let i = 1; i <= 9; i++) { if (me != run) return; write(right, "%7", "shop $ " + "make test".slice(0, i)); await wait(55) }
      if (n == 2) for (let i = 0; i < 4 && !calm; i++) { if (me != run) return; write(right, "%7", "shop $ make test\n" + ".".repeat(i % 3 + 1)); await wait(300) }
      if (me != run) return
      state(n + 1); await wait(1500)
    }
  }
  steps.forEach((s, i) => { const li = document.createElement("li"), b = document.createElement("button"), w = document.createElement("i"); b.type = "button"; w.textContent = s[2]; b.append(`${name} ${s[0]}`, w); b.onclick = () => play(i); li.append(b); list.append(li) })
  state(0)
  const once = new IntersectionObserver(e => { if (e[0].isIntersecting) { once.disconnect(); play(0) } }, { threshold: .6 }); once.observe(box)

  for (const pre of document.querySelectorAll("#install pre")) {
    if (!navigator.clipboard) break
    const b = document.createElement("button"); b.type = "button"; b.className = "copy"; b.textContent = "Copy"; pre.before(b)
    b.onclick = () => navigator.clipboard.writeText(pre.textContent).then(() => { b.textContent = "Copied"; setTimeout(() => b.textContent = "Copy", 1500) }, () => b.textContent = "Select it by hand")
  }
}
