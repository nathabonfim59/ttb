// Draws the heart, first in cells and then as characters: red on black, or ink on paper. No WebGL gives nothing.
const LETTERS = " .-:~;+=*<>?$%&#@"
const SCENE = `
mat2 R(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
float sm(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}
float el(vec3 p,vec3 r){float a=length(p/r),b=length(p/(r*r));return a*(a-1.)/b;}
float cap(vec3 p,vec3 a,vec3 b,float r){vec3 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.))-r;}
float map(vec3 p){float b=beat*(1.+(1.-open)*.5);float k=1.+b*.07;vec3 q=p/k;q.x+=.05*b*q.y;
 vec3 v=q-vec3(.1,-.35,0.);v.xy=R(-.42)*v.xy;float d=el(v,vec3(.8,1.02,.7));
 vec3 w=q-vec3(-.36,-.12,.2);w.xy=R(-.62)*w.xy;d=sm(d,el(w,vec3(.62,.86,.56)),.16);
 d=sm(d,el(q-vec3(-.62,.5,.02),vec3(.42,.42,.4)),.12);d=sm(d,el(q-vec3(.55,.5,-.1),vec3(.38,.32,.36)),.12);
 vec3 t=q-vec3(.08,1.02,-.06);float ring=length(vec2(length(t.xy)-.4,t.z))-.185;float cut=max(ring,-t.y-.04);d=sm(d,cut,.07);
 d=sm(d,cap(q,vec3(-.32,1.02,-.06),vec3(-.18,.3,0.),.19),.09);d=sm(d,cap(q,vec3(.48,1.,-.08),vec3(.6,.2,-.45),.16),.08);
 d=sm(d,cap(q,vec3(-.02,.35,.36),vec3(.42,.95,.3),.175),.1);d=sm(d,cap(q,vec3(-.72,.6,-.1),vec3(-.68,1.5,-.12),.14),.08);
 for(int i=0;i<3;i++){float f=float(i);d=sm(d,cap(q,vec3(-.1+f*.2,1.36-abs(f-1.)*.05,-.06),vec3(-.2+f*.32,1.86,-.1),.075),.06);}
 float vein=abs(sin(q.y*5.+sin(q.x*7.)*1.3+q.z*3.));return (d-.045*smoothstep(.3,0.,vein))*k*.8;}
vec3 outside(vec2 p){float asp=size.x/size.y;p.x*=asp*.56;
 vec3 o=vec3(0.,mix(.42,.28,dive),mix(asp>1.2?4.15:6.1,-.1,dive)),r=normalize(vec3(p*1.12,-1.));if(asp>1.2)o.x-=mix(.95,1.,wide)*(1.-dive);else o.y-=.2*(1.-dive);
 float a=-.25+.55*sin(time*.35)+at.x*.7,e=at.y*.35,t=0.,d=0.,glow=0.;vec3 q;
 for(int i=0;i<72;i++){q=o+r*t;q.yz=R(e)*q.yz;q.xz=R(a)*q.xz;d=map(q);glow+=exp(-abs(d)*7.)*.018;if(abs(d)<.004||t>9.)break;t+=abs(d);}
 vec3 c=vec3(.5,.02,.05)*glow*(1.+beat*2.);
 if(t<9.){vec2 h=vec2(.012,0.);vec3 n=normalize(vec3(map(q+h.xyy)-map(q-h.xyy),map(q+h.yxy)-map(q-h.yxy),map(q+h.yyx)-map(q-h.yyx)));vec3 l=normalize(vec3(.5,.8,.7));l.xz=R(a)*l.xz;vec3 v=-r;v.xz=R(a)*v.xz;
  float di=max(dot(n,l),0.),ri=pow(1.-abs(dot(n,v)),2.5),sp=pow(max(dot(reflect(-l,n),v),0.),24.);
  c=mix(vec3(.2,.01,.03),vec3(1.25,.16,.17),di)+vec3(1.,.42,.36)*ri*.75+vec3(1.,.85,.8)*sp;c*=.75+.45*beat;c*=smoothstep(.0,.7,t+.25);}
 return c*mix(1.45,.85,open);}
float hash(float n){return fract(sin(n*127.1)*43758.5);}
vec2 path(float z){return vec2(sin(z*.35)*.7,cos(z*.27)*.5);}
float wall(vec3 p){vec2 q=p.xy-path(p.z);float a=atan(q.y,q.x);return 1.5+.2*pow(abs(sin(p.z*1.15+.35*sin(a*2.))),.6)+.13*sin(a*4.+p.z*.8)+.06*sin(a*9.-p.z*2.3)-.22*beat*sin(p.z*.9-time)-length(q);}
float cells(vec3 p){float z=p.z-time*.9*alive,id=floor(z/.85);vec3 q=vec3(p.xy-path(p.z),(fract(z/.85)-.5)*.85);float h=hash(id)*6.28,rr=.55+.4*hash(id+7.);q.xy-=vec2(cos(h),sin(h))*rr;
 q.xy=R(time*.5+h)*q.xy;q.yz=R(time*.7+h*2.)*q.yz;return el(q,vec3(.27,.27,.12));}
float both(vec3 p){return min(wall(p),cells(p));}
vec3 within(vec2 p){p.x*=size.x/size.y*.56;float z=-fly;vec3 o=vec3(path(z),z),r=normalize(vec3(p*1.7+at*.12,-1.));r.xy+=(path(z-1.5)-path(z))*.5;r=normalize(r);
 float t=.15,d;vec3 q;for(int i=0;i<70;i++){q=o+r*t;d=both(q);if(d<.006||t>14.)break;t+=d*.6;}
 vec2 h=vec2(.02,0.);vec3 n=normalize(vec3(both(q+h.xyy)-both(q-h.xyy),both(q+h.yxy)-both(q-h.yxy),both(q+h.yyx)-both(q-h.yyx)));
 float cell=step(cells(q),wall(q)),li=max(dot(n,normalize(o+vec3(.3,.5,.4)-q)),0.),ri=pow(1.-abs(dot(n,r)),2.);
 vec3 c=mix(mix(vec3(.16,.0,.02),vec3(1.15,.09,.12),li),mix(vec3(.6,.04,.06),vec3(2.1,.55,.48),li),cell)+vec3(.7,.2,.18)*ri*.5;
 c*=exp(-t*.15)*(.75+.6*beat);c+=vec3(1.,.16,.14)*exp(-abs(t-mod(time*3.,16.))*1.2)*.55*alive;return c*(.12+.88*alive);}
void main(){vec2 p=gl_FragCoord.xy/size-.5;vec3 c=vec3(0.);if(inside<1.)c+=outside(p)*(1.-inside);if(inside>0.)c+=within(p)*inside;gl_FragColor=vec4(c,1.);}`
const NAMES = ["time", "open", "dive", "inside", "fly", "beat", "alive", "wide", "light"]
export function heart(canvas, cell = 12) {
  const gl = canvas.getContext("webgl", { antialias: false }); if (!gl) return null
  const make = body => {
    const p = gl.createProgram()
    for (const [kind, text] of [[gl.VERTEX_SHADER, "attribute vec2 p;void main(){gl_Position=vec4(p,0,1);}"], [gl.FRAGMENT_SHADER, `precision highp float;uniform vec2 size,at,grid;uniform float ${NAMES};uniform sampler2D low,ink;${body}`]]) {
      const s = gl.createShader(kind); gl.shaderSource(s, text); gl.compileShader(s); if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) console.error(gl.getShaderInfoLog(s)); gl.attachShader(p, s)
    }
    gl.bindAttribLocation(p, 0, "p"); gl.linkProgram(p); if (!gl.getProgramParameter(p, gl.LINK_STATUS)) return null
    const u = {}; for (const n of ["size", "at", "grid", "low", "ink", ...NAMES]) u[n] = gl.getUniformLocation(p, n); return { p, u }
  }
  const one = make(SCENE), two = make(`void main(){vec2 g=gl_FragCoord.xy/size*grid,id=floor(g),f=fract(g);vec3 c=texture2D(low,(id+.5)/grid).rgb;float l=clamp(max(c.r,max(c.g,c.b)),0.,1.);l=mix(l,pow(smoothstep(.14,1.12,max(c.r,max(c.g,c.b))),1.35),light);
    float n=floor(pow(l,.8)*${LETTERS.length - 1}.+.5);float a=texture2D(ink,vec2((n+f.x)/${LETTERS.length}.,f.y)).r;
    vec3 night=c*c*.16+c*a*1.25+vec3(.043,.012,.02);
    vec3 paper=vec3(.988,.984,.98);vec3 day=mix(mix(paper,vec3(.97,.83,.82),l*.6),mix(vec3(.85,.2,.24),vec3(.5,.0,.06),l),a);
    gl_FragColor=vec4(mix(night,day,light),1.);}`)
  if (!one || !two) return null
  const texture = (unit, src, filter) => { const t = gl.createTexture(); gl.activeTexture(gl.TEXTURE0 + unit); gl.bindTexture(gl.TEXTURE_2D, t); gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true); for (const k of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, k, gl.CLAMP_TO_EDGE); for (const k of [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER]) gl.texParameteri(gl.TEXTURE_2D, k, filter); if (src) gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, src); return t }
  const sheet = document.createElement("canvas"); sheet.width = LETTERS.length * 40; sheet.height = 72
  const d = sheet.getContext("2d"); d.fillStyle = "#000"; d.fillRect(0, 0, sheet.width, 72); d.fillStyle = "#fff"; d.font = "700 62px Teletype, monospace"; d.textAlign = "center"; d.textBaseline = "middle"; [...LETTERS].forEach((l, i) => d.fillText(l, i * 40 + 20, 40))
  texture(1, sheet, gl.LINEAR)
  const low = texture(0, null, gl.NEAREST), buffer = gl.createFramebuffer()
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0)
  const dark = matchMedia("(prefers-color-scheme: dark)"); let was = "", grid = [1, 1]
  const draw = ({ p, u }, s, w, h) => { gl.useProgram(p); gl.viewport(0, 0, w, h); gl.uniform2f(u.size, w, h); gl.uniform2f(u.grid, ...grid); gl.uniform2f(u.at, s.x, s.y); gl.uniform1i(u.low, 0); gl.uniform1i(u.ink, 1); for (const n of NAMES) gl.uniform1f(u[n], n == "light" ? !dark.matches : s[n] ?? (n == "alive" ? 1 : 0)); gl.drawArrays(gl.TRIANGLES, 0, 3) }
  return s => {
    const k = Math.min(devicePixelRatio, 2), W = canvas.clientWidth, H = canvas.clientHeight, w = Math.round(W * k), h = Math.round(H * k)
    if (!w || !h) return
    gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, low)
    if (was != w + "x" + h) { was = w + "x" + h; canvas.width = w; canvas.height = h; const c = W < 700 ? cell * .75 : cell; grid = [Math.round(W / (c * .56)), Math.round(H / c)]; gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, ...grid, 0, gl.RGBA, gl.UNSIGNED_BYTE, null); gl.bindFramebuffer(gl.FRAMEBUFFER, buffer); gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, low, 0) }
    gl.bindTexture(gl.TEXTURE_2D, null); gl.bindFramebuffer(gl.FRAMEBUFFER, buffer); draw(one, s, ...grid)
    gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.bindTexture(gl.TEXTURE_2D, low); draw(two, s, w, h)
  }
}
