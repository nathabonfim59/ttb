// Keys as caps, one for each.
export const caps = keys => {
  const out = document.createElement("span"); out.className = "keys"
  keys.forEach((k, i) => { if (i) { const dash = document.createElement("i"); dash.textContent = "-"; out.append(dash) } const cap = document.createElement("kbd"); cap.textContent = k; out.append(cap) })
  return out
}
