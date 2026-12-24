// A shader over the whole screen, first in cells and then as characters. `scene` gives a color for each cell.
const LETTERS = " .-:~;+=*<>?$%&#@"
export function start({ scene, glyphs = true, cell = 13, image, mask, tick }) {
  const c = document.querySelector("canvas"), gl = c.getContext("webgl"), calm = matchMedia("(prefers-reduced-motion: reduce)").matches
  const state = { open: 1, want: 1, x: 0, y: 0, px: 0, py: 0, scroll: 0, kick: 0, time: 0 }
  if (!gl) return state
  const prog = f => { const p = gl.createProgram(); for (const [k, t] of [[gl.VERTEX_SHADER, "attribute vec2 p;void main(){gl_Position=vec4(p,0,1);}"], [gl.FRAGMENT_SHADER, f]]) { const s = gl.createShader(k); gl.shaderSource(s, t); gl.compileShader(s); if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) console.error(gl.getShaderInfoLog(s)); gl.attachShader(p, s) } gl.bindAttribLocation(p, 0, "p"); gl.linkProgram(p); return p }
  const HEAD = "precision highp float;uniform vec2 size,at,put;uniform float time,open,scroll,kick,cellw;uniform sampler2D pic,ink;"
  const one = prog(HEAD + scene), two = prog(HEAD + `uniform vec2 grid;uniform sampler2D low;
    void main(){vec2 g=gl_FragCoord.xy/size*grid;vec2 id=floor(g),f=fract(g);vec3 c=texture2D(low,(id+.5)/grid).rgb;float l=clamp(max(c.r,max(c.g,c.b)),0.,1.);
    float n=floor(pow(l,.8)*${LETTERS.length - 1}.+.5);float a=texture2D(ink,vec2((n+f.x)/${LETTERS.length}.,f.y)).r;vec3 back=c*c*.16;gl_FragColor=vec4(back+c*a*1.25+vec3(.043,.012,.02),1.);}`)
  const tex = (unit, src, filter = gl.LINEAR) => { const t = gl.createTexture(); gl.activeTexture(gl.TEXTURE0 + unit); gl.bindTexture(gl.TEXTURE_2D, t); gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true); for (const k of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, k, gl.CLAMP_TO_EDGE); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, filter); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, filter); if (src) gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, src); return t }
  const sheet = document.createElement("canvas"); sheet.width = LETTERS.length * 40; sheet.height = 72; const d = sheet.getContext("2d"); d.fillStyle = "#000"; d.fillRect(0, 0, sheet.width, 72); d.fillStyle = "#fff"; d.font = "700 62px Teletype, monospace"; d.textAlign = "center"; d.textBaseline = "middle"; [...LETTERS].forEach((l, i) => d.fillText(l, i * 40 + 20, 40))
  tex(1, sheet); if (image) tex(2, image); if (mask) tex(2, mask)
  const low = tex(0, null, gl.NEAREST), buf = gl.createFramebuffer(); gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0)
  let was = "", grid = [1, 1]
  const draw = (p, w, h) => { gl.useProgram(p); const u = n => gl.getUniformLocation(p, n); gl.viewport(0, 0, w, h); gl.uniform2f(u("size"), w, h); gl.uniform2f(u("at"), state.x, state.y); gl.uniform1f(u("time"), state.time); gl.uniform1f(u("open"), state.open); gl.uniform1f(u("scroll"), state.scroll); gl.uniform1f(u("kick"), state.kick); gl.uniform1i(u("low"), 0); gl.uniform1i(u("ink"), 1); gl.uniform1i(u("pic"), 2); gl.uniform2f(u("grid"), ...grid); gl.drawArrays(gl.TRIANGLES, 0, 3) }
  addEventListener("pointermove", e => { state.px = e.clientX / innerWidth * 2 - 1; state.py = 1 - e.clientY / innerHeight * 2 })
  let last = 0
  const go = now => {
    const dt = Math.min(.05, (now - last) / 1000); last = now; if (!calm) state.time += dt
    state.open += (state.want - state.open) * .07; state.x += (state.px - state.x) * .08; state.y += (state.py - state.y) * .08; state.kick *= .955
    const r = document.querySelector(".long").getBoundingClientRect(); state.scroll += (Math.max(0, Math.min(1, -r.top / (r.height - innerHeight))) - state.scroll) * .12
    const k = Math.min(devicePixelRatio, 2), w = Math.round(c.clientWidth * k), h = Math.round(c.clientHeight * k)
    if (was != w + "x" + h) { was = w + "x" + h; c.width = w; c.height = h; const s = c.clientWidth < 700 ? cell * .75 : cell; grid = [Math.round(c.clientWidth / (s * .56)), Math.round(c.clientHeight / s)]; gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, low); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, ...grid, 0, gl.RGBA, gl.UNSIGNED_BYTE, null) }
    if (glyphs) { gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, null); gl.bindFramebuffer(gl.FRAMEBUFFER, buf); gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, low, 0); draw(one, ...grid); gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.bindTexture(gl.TEXTURE_2D, low); draw(two, w, h) } else draw(one, w, h)
    tick && tick(state, dt); requestAnimationFrame(go)
  }
  requestAnimationFrame(go); return state
}
