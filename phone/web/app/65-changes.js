// What has changed in a repository: staging, throwing away, committing, pushing, branches and the history.
const WHAT = { M: "changed", A: "added", D: "deleted", R: "renamed", C: "copied", U: "conflict", "?": "new", T: "other kind" }
const git = (top, args, limit) => must(["git", "-c", "core.quotePath=false", "--literal-pathspecs", ...args], top, limit)
const topOf = async (cwd) => { const r = await run(["git", "rev-parse", "--show-toplevel"], cwd); return r.code ? "" : r.out.trim() }
const noRepo = (cwd) => empty("There is no repository in " + leaf(cwd) + ".", el("button", { text: "Make One Here", onclick: () => doing(async () => { await must(["git", "init"], cwd); render() }) }))

async function statusOf(top) {
  const parts = (await git(top, ["status", "--porcelain=v1", "--branch", "--untracked-files=all", "-z"])).split("\0").filter(Boolean), out = { branch: "", up: "", ahead: 0, behind: 0, files: [] }
  const h = parts.length && parts[0].startsWith("## ") ? parts.shift().slice(3) : "", m = /^(?:No commits yet on )?(.+?)(?:\.\.\.(\S+))?(?: \[(.*)\])?$/.exec(h)
  if (m) { out.branch = m[1]; out.up = m[2] || ""; const n = (w) => +((new RegExp(w + " (\\d+)").exec(m[3] || "") || [])[1] || 0); out.ahead = n("ahead"); out.behind = n("behind") }
  for (let i = 0; i < parts.length; i++) { const f = { x: parts[i][0], y: parts[i][1], path: parts[i].slice(3) }; if (f.x === "R" || f.x === "C" || f.y === "R") f.from = parts[++i]; out.files.push(f) }
  return out
}

function changes(cwd) {
  const box = el("div", { class: "list pad" }); let top = "", s = null, busy = ""
  const key = "commit-" + cwd, words = el("textarea", { rows: 2, "aria-label": "Message of the commit", placeholder: "Message", value: drafts.get(key), oninput: () => { drafts.set(key, words.value); words.style.height = "auto"; words.style.height = Math.min(words.scrollHeight + 2, 240) + "px" } })
  const work = async (what, f, done) => { if (busy) return; busy = what; draw(); await doing(f, done); busy = ""; await again() }
  const again = async () => { try { s = await statusOf(top); draw() } catch (e) { failed(e) } }
  const commit = (push) => work("Committing…", async () => {
    if (!words.value.trim()) throw new Error("A commit needs a message.")
    // With nothing staged, all of it is meant.
    if (!s.files.some((f) => f.x !== " " && f.x !== "?")) await git(top, ["add", "-A"])
    await git(top, ["commit", "-m", words.value], 60000); words.value = ""; drafts.set(key, "")
    if (push) { busy = "Pushing…"; draw(); await pushIt() }
  }, push ? "It was committed and pushed." : "It was committed.")
  const pushIt = () => git(top, s.up ? ["push"] : ["push", "-u", "origin", s.branch], 60000)
  const row = (f, staged) => {
    const k = staged ? f.x : f.y === " " ? f.x : f.y
    return el("div", { class: "tab" }, el("button", { class: "box" + (staged ? " on" : ""), role: "checkbox", "aria-checked": String(staged), "aria-label": (staged ? "Unstage " : "Stage ") + f.path, onclick: () => work("", () => staged ? git(top, ["reset", "-q", "--", f.path, ...(f.from ? [f.from] : [])]) : git(top, ["add", "-A", "--", f.path])) }, staged ? sign("check") : null),
      el("button", { class: "row", onclick: () => go("#/diff/" + [top, f.path, k === "?" ? "new" : staged ? "staged" : "work"].map(encodeURIComponent).join("/")) }, el("span", {}, el("b", { text: leaf(f.path) }), f.path.includes("/") ? el("small", { text: above(f.path) }) : null), el("em", { class: "tag " + ({ A: "done", "?": "done", D: "bad", U: "bad" }[k] || ""), text: WHAT[k] || k })),
      tool("more", "More for " + leaf(f.path), () => menu(leaf(f.path), [
        k !== "D" && { icon: "file", label: "Open File", go: () => go(fileAt(under(top, f.path))) }, { icon: "file", label: "Copy Its Path", go: () => copy(under(top, f.path), "The path") },
        !staged && { icon: "close", label: "Discard Changes…", bad: true, go: async () => { if (await sure("Discard the changes to " + leaf(f.path) + "?", k === "?" ? "The file is new, so it is deleted." : "The file goes back to how it was staged or committed.", "Discard", true)) work("", () => git(top, k === "?" ? ["clean", "-f", "-q", "--", f.path] : ["restore", "--", f.path])) } },
      ])))
  }
  const draw = () => {
    const staged = s.files.filter((f) => f.x !== " " && f.x !== "?" && f.x !== "U"), rest = s.files.filter((f) => f.y !== " " || f.x === "U"), off = !!busy
    const sync = s.behind ? el("button", { disabled: off, text: "Pull " + s.behind, onclick: () => work("Pulling…", () => git(top, ["pull", "--ff-only"], 60000), "Pulled.") }) : null, out = s.ahead || (!s.up && s.branch) ? el("button", { disabled: off, text: s.up ? "Push " + s.ahead : "Publish Branch", onclick: () => work("Pushing…", pushIt, "Pushed.") }) : null
    box.replaceChildren(...[el("div", { class: "branch" }, el("button", { onclick: () => branches(top, again) }, sign("branch"), el("span", { text: s.branch || "no branch" })), sync, out, busy ? el("span", { class: "faint", role: "status", text: busy }) : null),
      s.files.length ? el("div", { class: "commit" }, words, el("div", { class: "buttons" }, el("button", { disabled: off, text: "Commit & Push", onclick: () => commit(true) }), el("button", { class: "go", disabled: off, text: staged.length ? "Commit " + staged.length : "Commit All", onclick: () => commit(false) }))) : empty("Nothing has changed."),
      staged.length ? el("div", { class: "head" }, el("h2", { text: "Staged" }), el("button", { class: "quiet", text: "Unstage All", onclick: () => work("", () => git(top, ["reset", "-q"])) })) : null, ...staged.map((f) => row(f, true)),
      rest.length ? el("div", { class: "head" }, el("h2", { text: "Changes" }), el("button", { class: "quiet", text: "Stage All", onclick: () => work("", () => git(top, ["add", "-A"])) })) : null, ...rest.map((f) => row(f, false))].filter(Boolean))
  }
  fill(box, async () => { top = await topOf(cwd); if (!top) return noRepo(cwd); s = await statusOf(top); setTimeout(draw); return [] })
  return page("Changes", [box], { actions: [tool("history", "History", () => go("#/log/" + encodeURIComponent(top || cwd))), tool("more", "More", () => menu("Repository", [
    { icon: "pull", label: "Fetch", go: () => work("Fetching…", () => git(top, ["fetch", "--prune"], 60000), "Fetched.") }, { icon: "pull", label: "Pull", go: () => work("Pulling…", () => git(top, ["pull", "--ff-only"], 60000), "Pulled.") },
    { icon: "file", label: "All Changes as One", go: () => go("#/diff/" + [top, "", "all"].map(encodeURIComponent).join("/")) },
    { icon: "moon", label: "Stash", more: "Puts the changes aside", go: () => work("", () => git(top, ["stash", "push", "-u"]), "The changes were put aside.") }, { icon: "moon", label: "Bring Back the Last Stash", go: () => work("", () => git(top, ["stash", "pop"]), "They are back.") },
    { icon: "hub", label: "GitHub", go: () => go("#/hub/" + encodeURIComponent(top)) }, { icon: "trees", label: "Worktrees", go: () => go("#/trees/" + encodeURIComponent(top)) },
  ]))] })
}
function branches(top, after) {
  const list = el("div", { class: "list" }), d = dialog("Branches", el("div", {}, el("button", { class: "row", onclick: () => { d.close(); form("New branch", [{ name: "name", label: "Name", hint: "It starts at the commit you are on, and your changes come along." }], "Create", async (v) => { await git(top, ["checkout", "-b", v.name.trim()]); after() }) } }, sign("plus"), el("span", {}, el("b", { text: "New Branch…" }))), list))
  fill(list, async () => (await must(["git", "for-each-ref", "--sort=-committerdate", "--format=%(HEAD)%09%(refname:short)%09%(committerdate:unix)%09%(worktreepath)", "refs/heads"], top)).split(LF).filter(Boolean).map((l) => { const [on, name, at, tree] = l.split("\t"); return el("button", { class: "row", disabled: !!tree && on !== "*", onclick: () => { d.close(); if (on !== "*") doing(async () => { await must(["git", "checkout", name, "--"], top, 30000); after() }, "On " + name + " now.") } }, el("span", {}, el("b", { text: name }), el("small", { text: tree && on !== "*" ? "in the worktree " + leaf(tree) : ago(+at) })), on === "*" ? sign("check") : null) }))
}

// A diff as rows; each hunk knows its line, and a name opens the file.
function diffRows(text, top, whole) {
  const out = el("div", { class: "code diff", tabindex: "0" }); let n = 0, name = "", body = false
  const lines = text.replace(/\n$/, "").split(LF)
  for (const l of lines.slice(0, 20000)) {
    if (l.startsWith("diff --git")) { body = false; name = ""; continue }
    if (!body && l.startsWith("+++ ")) { const to = l.slice(4).replace(/^b\//, "").replace(/\t$/, ""); if (to !== "/dev/null") name = to; if (whole) { const at = name; out.append(top ? el("button", { class: "file", text: at, onclick: () => go(fileAt(under(top, at))) }) : el("div", { class: "file", text: at })) } continue }
    if (!body && l.startsWith("--- ")) { name = l.slice(4).replace(/^a\//, ""); continue }
    const h = /^@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@(.*)/.exec(l)
    if (h) { body = true; n = +h[1]; const at = n, f = name; out.append(el("div", { class: "at", text: "Line " + n + h[2] })); if (top && f) out.lastChild.addEventListener("click", () => go(fileAt(under(top, f), at))); continue }
    if (!body) { if (/^(Binary|rename|new file|deleted file|similarity)/.test(l) && !l.startsWith("similarity")) out.append(el("div", { class: "at", text: l })); continue }
    const k = l[0]; out.append(el("div", { class: k === "+" ? "add" : k === "-" ? "del" : k === "\\" ? "at" : "", "data-n": k === "-" || k === "\\" ? "" : n, text: l.slice(1) || " " })); if (k !== "-" && k !== "\\") n++
  }
  if (lines.length > 20000) out.append(el("div", { class: "at", text: "… and " + (lines.length - 20000) + " more lines" }))
  return out
}
function diff(top, path, how) {
  const box = el("div", { class: "reader" })
  fill(box, async () => {
    const r = await run(["git", "-c", "core.quotePath=false", "--literal-pathspecs", "diff", "--no-ext-diff", "--no-color", "-M", ...(how === "new" ? ["--no-index", "--", "/dev/null", path] : how === "staged" ? ["--cached", "--", path] : how === "all" ? ["HEAD"] : ["--", path])], top)
    if (r.code > 1) throw new Error(r.err.trim())
    return r.out ? diffRows(r.out, top, how === "all") : empty("There is nothing to show for it.")
  })
  return page(path ? leaf(path) : "All changes", [box], { up: "#/changes/" + encodeURIComponent(top), actions: path ? [tool("file", "Open file", () => go(fileAt(under(top, path))))] : [] })
}
function log(cwd) {
  const box = el("div", { class: "list" }); let n = 0
  const load = async () => {
    const out = (await must(["git", "log", "--no-show-signature", "--decorate=short", "-n", "60", "--skip", String(n), "--format=%H%x1f%h%x1f%aN%x1f%ct%x1f%D%x1f%s"], cwd)).split(LF).filter(Boolean).map((l) => l.split("\x1f")); n += out.length
    const rows = out.map(([sha, short, who, at, refs, words]) => el("button", { class: "row", onclick: () => go("#/commit/" + encodeURIComponent(cwd) + "/" + sha) }, el("span", {}, el("b", { text: words }), el("small", { text: [who, ago(+at), short].join("  ·  ") })), refs ? el("em", { class: "ref", text: refs.split(", ")[0].replace("HEAD -> ", "") }) : null))
    if (out.length === 60) rows.push(el("button", { class: "row faint", onclick: async (e) => { const b = e.currentTarget, r = await doing(load); if (r) b.replaceWith(...r) } }, el("span", {}, el("b", { text: "Show More" }))))
    return rows.length ? rows : empty("There is no commit yet.")
  }
  fill(box, load); return page("History", [box], { up: "#/changes/" + encodeURIComponent(cwd) })
}
function commitPage(cwd, sha) {
  const box = el("div", { class: "reader" })
  fill(box, async () => {
    if (!/^[0-9a-f]{7,64}$/.test(sha)) throw new Error("That is no commit.")
    const [words, rest] = await Promise.all([must(["git", "log", "-1", "--format=%aN%x1f%ct%x1f%B", sha], cwd), must(["git", "show", "--no-show-signature", "--first-parent", "-m", "-M", "--no-ext-diff", "--no-color", "--format=", sha], cwd)]), [who, at, body] = words.split("\x1f"), line = body.trim().split(LF)
    return [el("div", { class: "prose pad" }, el("h2", { text: line[0] }), el("p", { class: "faint", text: [who, new Date(at * 1000).toLocaleString(), sha.slice(0, 9)].join("  ·  ") }), line.slice(1).join(LF).trim() ? el("p", { class: "pre", text: line.slice(1).join(LF).trim() }) : null), diffRows(rest, "", true)]
  })
  return page(sha.slice(0, 9), [box], { up: "#/log/" + encodeURIComponent(cwd), actions: [tool("more", "More", () => menu("Commit", [{ icon: "file", label: "Copy Its Number", go: () => copy(sha, "The number") }, { icon: "history", label: "Revert…", go: async () => { if (await sure("Revert this commit?", "A new commit takes back what it did.", "Revert")) doing(() => must(["git", "revert", "--no-edit", sha], cwd, 30000), "It was reverted.") } }]))] })
}
