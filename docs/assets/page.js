// A page of the manual: keys drawn as caps, code that can be copied, and the heading one is at.
import { words as says } from "./words.js"
import { caps } from "./caps.js"
const text = document.getElementById("text")

// Ctrl-Shift-P in the text becomes three caps. The dashes stay for screen readers and for what is copied.
const KEYS = /(?<![\w-])(?:(?:(?:Ctrl|Alt|Shift|Cmd|Option|Super)-)+(?:Enter|Escape|Esc|Tab|Space|Backspace|Delete|Insert|Home|End|PageUp|PageDown|Up|Down|Left|Right|F\d+|[A-Z0-9](?![\w])|[[\],.;+\-\\/])|F\d+(?!\w))/g
const walk = document.createTreeWalker(text, NodeFilter.SHOW_TEXT, { acceptNode: n => n.parentElement.closest("pre, code, h1, h2, h3, a, .here, .turn, .groups, figcaption") ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT }), found = []
while (walk.nextNode()) if (walk.currentNode.data.search(KEYS) >= 0) found.push(walk.currentNode)
for (const n of found) {
  const out = []; let from = 0
  for (const m of n.data.matchAll(KEYS)) { out.push(n.data.slice(from, m.index), caps(m[0].match(/[^-]+|-$/g))); from = m.index + m[0].length }
  n.replaceWith(...out, n.data.slice(from))
}
// A single letter is a key in the first columns of a table, and right after other keys.
for (const c of text.querySelectorAll("code")) {
  if (!/^(\S|Space|F\d+)$/.test(c.textContent) || c.closest("pre, a")) continue
  const cell = c.closest("td"), before = c.previousSibling
  const follows = before?.nodeType == 3 && /^\s*$/.test(before.data) && before.previousSibling?.matches?.(".keys")
  if (follows || cell && cell.cellIndex < cell.parentElement.cells.length - 1 && cell.cellIndex < 2 && !/^\s*$/.test(cell.closest("table").rows[0].textContent) && [...cell.childNodes].every(x => x.nodeType == 3 ? x.data.length < 30 : x.matches("code, kbd, .keys"))) c.replaceWith(caps([c.textContent]))
}

if (navigator.clipboard) for (const pre of text.querySelectorAll("pre")) {
  const b = Object.assign(document.createElement("button"), { type: "button", className: "copy", textContent: says.copy }), box = document.createElement("div")
  box.className = "code"; pre.replaceWith(box); box.append(pre, b)
  b.onclick = () => navigator.clipboard.writeText(pre.textContent.trimEnd()).then(() => { b.textContent = says.copied; setTimeout(() => b.textContent = says.copy, 1500) }, () => b.textContent = says.by_hand)
}

const links = [...document.querySelectorAll(".here a")], heads = links.map(a => document.getElementById(decodeURIComponent(a.hash.slice(1))))
if (links.length) {
  let due = false
  const mark = () => {
    due = false
    const end = innerHeight + scrollY >= document.documentElement.scrollHeight - 4
    let at = end ? heads.length - 1 : heads.findLastIndex(h => h.getBoundingClientRect().top < innerHeight * .3)
    links.forEach((a, i) => i == at ? a.setAttribute("aria-current", "location") : a.removeAttribute("aria-current"))
  }
  addEventListener("scroll", () => { if (!due) { due = true; requestAnimationFrame(mark) } }, { passive: true }); mark()
}
// The page one is on stands in view in the menu.
const side = document.querySelector(".side"), here = side.querySelector("[aria-current]")
if (here && here.offsetTop > side.clientHeight - 60) side.scrollTop = here.offsetTop - side.clientHeight / 2
