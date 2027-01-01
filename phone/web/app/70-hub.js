// GitHub, worktrees, and what runs in a pane.
const gh = async (cwd, args) => { const r = await run(["gh", ...args], cwd, 40000); if (r.code === 127) throw new Error("This needs gh, the command line of GitHub, on " + machine() + "."); if (r.code) throw new Error(/auth login/.test(r.err) ? "gh isn't signed in on " + machine() + ". Run gh auth login there." : r.err.trim().split(LF)[0] || "gh failed."); return r.out }
function hub(cwd, kind, state) {
  kind = kind || "pr"; state = state || "open"
  const box = el("div", { class: "list" }), to = (k, s) => () => go("#/hub/" + [cwd, k, s].map(encodeURIComponent).join("/"), true)
  fill(box, async () => {
    const all = JSON.parse(await gh(cwd, [kind, "list", "--state", state, "--limit", "60", "--json", "number,title,author,updatedAt,labels" + (kind === "pr" ? ",isDraft,reviewDecision,headRefName,state" : ",comments,state")]))
    return all.length ? all.map((x) => el("button", { class: "row", onclick: () => go("#/item/" + [cwd, kind, x.number].map(encodeURIComponent).join("/")) }, el("span", {}, el("b", { text: x.title }), el("small", { text: ["#" + x.number, x.author && x.author.login, ago(Date.parse(x.updatedAt) / 1000), ...x.labels.slice(0, 2).map((l) => l.name)].filter(Boolean).join("  ·  ") })), x.isDraft ? el("em", { class: "tag", text: "draft" }) : x.reviewDecision === "APPROVED" ? el("em", { class: "tag done", text: "approved" }) : x.reviewDecision === "CHANGES_REQUESTED" ? el("em", { class: "tag waiting", text: "changes asked" }) : null)) : empty("There are no " + (state === "open" ? "open " : "") + (kind === "pr" ? "pull requests." : "issues."))
  })
  return page("GitHub", [el("div", { class: "choice" }, el("button", { text: "Pull requests", "aria-pressed": String(kind === "pr"), onclick: to("pr", state) }), el("button", { text: "Issues", "aria-pressed": String(kind === "issue"), onclick: to("issue", state) })), box], { actions: [tool("settings", "Which ones", () => menu("Show", ["open", "closed", "all"].map((s) => ({ label: s[0].toUpperCase() + s.slice(1), on: s === state, go: to(kind, s) })))), kind === "issue" ? tool("plus", "New issue", () => form("New issue", [{ name: "title", label: "Title" }, { name: "body", label: "Text", kind: "area" }], "Create", async (v) => { if (!v.title.trim()) throw new Error("It needs a title."); await gh(cwd, ["issue", "create", "--title", v.title, "--body", v.body]); render() })) : null] })
}
function item(cwd, kind, number) {
  const box = el("div", { class: "reader" }); let x = null
  const said = (who, at, text) => el("article", { class: "card" }, el("p", { class: "faint", text: who + "  ·  " + ago(Date.parse(at) / 1000) }), el("div", { class: "prose" }, text && text.trim() ? prose(text) : el("p", { class: "faint", text: "No text." })))
  fill(box, async () => {
    x = JSON.parse(await gh(cwd, [kind, "view", number, "--json", "number,title,body,author,createdAt,state,comments,url" + (kind === "pr" ? ",headRefName,baseRefName,additions,deletions,changedFiles,statusCheckRollup,mergeable,reviews,isDraft" : "")]))
    const checks = x.statusCheckRollup || [], bad = checks.filter((c) => /FAIL|ERROR|CANCEL|TIMED/.test(c.conclusion || c.state || "")), open = checks.filter((c) => !(c.conclusion || /SUCCESS|FAIL|ERROR/.test(c.state || "")))
    const words = el("textarea", { rows: 3, "aria-label": "Comment", placeholder: "Comment", value: drafts.get("hub-" + number), oninput: () => drafts.set("hub-" + number, words.value) })
    return [el("div", { class: "prose pad" }, el("h2", { text: x.title }), el("p", { class: "faint", text: [x.state.toLowerCase() + (x.isDraft ? ", draft" : ""), x.headRefName ? x.headRefName + " into " + x.baseRefName : "", x.changedFiles ? many(x.changedFiles, "file") + "  +" + x.additions + " −" + x.deletions : ""].filter(Boolean).join("  ·  ") }), checks.length ? el("p", { class: bad.length ? "bad" : open.length ? "faint" : "done", text: bad.length ? many(bad.length, "check") + " failed: " + bad.map((c) => c.name || c.context).slice(0, 4).join(", ") : open.length ? many(open.length, "check") + " still running" : many(checks.length, "check") + " passed" }) : null),
      kind === "pr" ? el("div", { class: "buttons pad" }, el("button", { text: "Check Out", onclick: () => doing(async () => { await gh(cwd, ["pr", "checkout", number]) }, "On " + x.headRefName + " now.") }), el("button", { class: "go", text: "Show Changes", onclick: () => go("#/prdiff/" + [cwd, number].map(encodeURIComponent).join("/")) })) : null,
      el("div", { class: "cards" }, said(x.author.login, x.createdAt, x.body), (x.reviews || []).filter((r) => r.body).map((r) => said(r.author.login + " (" + r.state.toLowerCase().replace("_", " ") + ")", r.submittedAt, r.body)), x.comments.map((c) => said(c.author.login, c.createdAt, c.body))),
      el("div", { class: "commit pad" }, words, el("div", { class: "buttons" }, el("button", { class: "go", text: "Comment", onclick: () => doing(async () => { if (!words.value.trim()) throw new Error("There is nothing to send yet."); await gh(cwd, [kind, "comment", number, "--body", words.value]); drafts.set("hub-" + number, ""); render() }) })))]
  })
  return page("#" + number, [box], { up: "#/hub/" + encodeURIComponent(cwd) + "/" + kind, actions: [tool("more", "More", () => x && menu("#" + number, [
    { icon: "hub", label: "Open on GitHub", go: () => window.open(x.url, "_blank", "noopener") }, { icon: "file", label: "Copy Its Address", go: () => copy(x.url, "The address") },
    { icon: "trees", label: "Give to an Agent…", more: "In a worktree of its own", go: () => newTree(cwd, current ? String((tabOf(current.id) || { space: spaces()[0] }).space.id) : "", (kind === "pr" ? "pr-" : "issue-") + number, x.title + LF + LF + x.url) },
    /^OPEN$/i.test(x.state) ? { icon: "close", label: kind === "pr" ? "Close Pull Request…" : "Close Issue…", bad: true, go: async () => { if (await sure("Close #" + number + "?", x.title, "Close", true) && await doing(() => gh(cwd, [kind, "close", number]))) render() } } : { icon: "history", label: "Reopen", go: async () => { if (await doing(() => gh(cwd, [kind, "reopen", number]))) render() } },
  ]))] })
}
function prDiff(cwd, number) { const box = el("div", { class: "reader" }); fill(box, async () => diffRows(await gh(cwd, ["pr", "diff", number]), "", true)); return page("Changes of #" + number, [box], { up: "#/item/" + [cwd, "pr", number].map(encodeURIComponent).join("/") }) }

function trees(cwd) {
  const box = el("div", { class: "list" })
  fill(box, async () => {
    const r = await run(["@self", "worktree", "ls", "--json"], cwd, 60000); if (r.code) throw new Error(r.err.trim().replace(/^ttb: /, "") || "The worktrees couldn't be listed.")
    return JSON.parse(r.out).worktrees.map((t) => { const tab = t.panes && t.panes.length ? tabWith(t.panes[0]) : null; return el("div", { class: "tab" }, el("button", { class: "row", onclick: () => tab ? go("#/tab/" + tab.tab.id) : openTab({ ws: String(((current && tabOf(current.id)) || { space: spaces()[0] }).space.id), cwd: t.path }) }, sign(t.main ? "files" : "trees"), el("span", {}, el("b", { text: t.branch || leaf(t.path) }), el("small", { text: t.main ? "the repository itself" : t.state || t.path })), tab ? el("em", { class: "tag working", text: "open" }) : null),
      tool("more", "More for " + (t.branch || leaf(t.path)), () => menu(t.branch || leaf(t.path), [{ icon: "history", label: "History", go: () => go("#/log/" + encodeURIComponent(t.path)) }, { icon: "changes", label: "Changes", go: () => go("#/changes/" + encodeURIComponent(t.path)) }, { icon: "files", label: "Files", go: () => go(filesAt(t.path)) },
        t.main ? null : { icon: "close", label: "Remove…", bad: true, go: async () => { if (!await sure("Remove this worktree?", "Its folder goes, and its tabs close. ttb doesn't remove what is only there.", "Remove", true)) return; const x = await doing(() => run(["@self", "worktree", "rm", t.path, "--close-panes"], cwd, 60000)); if (x) { if (x.code) toast(x.err.trim().replace(/^ttb: /, "")); else toast("It was removed.", "Restore", () => doing(async () => { await must(["@self", "worktree", "restore", leaf(t.path)], cwd, 60000); render() })); render() } } }]))) })
  })
  return page("Worktrees", [box], { actions: [tool("plus", "New worktree", () => newTree(cwd, ""))] })
}
async function newTree(cwd, ws, name, task) {
  const list = (await (installed = installed || ask("/api/agents").then((v) => v.agents).catch(() => []))) || []
  form("New worktree", [{ name: "name", label: "Name", value: name || "", hint: "Of the folder and its branch." }, { name: "agent", label: "Agent", kind: "choice", value: list[0] ? list[0].name : "", choices: [["", "None, only a shell"], ...list.map((a) => [a.name, a.name])] }, { name: "task", label: "Task", kind: "area", value: task || "", hint: "The agent begins with it." }], "Create", async (v) => {
    const args = ["@self", "worktree", "new"]; if (v.name.trim()) { if (v.name.trim().startsWith("-")) throw new Error("A name can't start with a dash."); args.push(v.name.trim()) }
    if (v.agent) args.push("--agent", v.agent); if (v.agent && v.task.trim()) args.push("--task", v.task.trim())
    if (ws) args.push("--ws", ws)
    const r = await run([...args, "--json"], cwd, 60000); if (r.code) throw new Error(r.err.trim().replace(/^ttb: /, "")); hearAgain()
    let made = {}; try { made = JSON.parse(r.out.trim().split(LF).pop()) } catch (e) { /* It is in the list. */ }
    if (made.pane) { await until(() => tabWith(made.pane)); go("#/pane/" + made.pane) } else render()
  })
}

function info(pane) {
  const box = el("div", { class: "list" }); let timer = 0
  const load = async () => {
    const [v, s] = await Promise.all([call("pane.procs", { pane }), call("pane.state", { pane })]), p = paneOf(pane) || {}
    const pair = (k, x) => x ? el("div", { class: "pair" }, el("span", { text: k }), el("b", { text: x })) : null
    return [pair("Folder", p.cwd), pair("Size", s.cols + " × " + s.rows), pair("Last exit code", s.last_exit === null ? "" : String(s.last_exit)), pair("On", v.context && v.context.remote ? v.context.remote.target : ""),
      el("h2", { text: "Processes" }), v.procs.map((x) => el("div", { class: "tab" }, el("div", { class: "row", style: "padding-left:" + (16 + x.depth * 14) + "px" }, el("span", {}, el("b", { text: x.name }), el("small", { text: [x.pid, x.rss_kb ? size(x.rss_kb * 1024) : ""].filter(Boolean).join("  ·  ") })), x.foreground ? el("em", { class: "tag working", text: "in front" }) : null), unix(p.cwd || "/") ? tool("close", "End " + x.name, async () => { if (await sure("End " + x.name + "?", "Process " + x.pid + " is asked to stop.", "End", true) && await doing(() => must(["kill", String(x.pid)]))) { await sleep(400); again() } }) : null)),
      el("h2", { text: "Ports" }), v.ports.length ? v.ports.map((x) => el("div", { class: "row" }, el("span", {}, el("b", { text: String(x.port) }), el("small", { text: x.name + " at " + x.addr })))) : empty("Nothing here listens on a port.")]
  }
  const again = () => fill(box, load); again()
  timer = setInterval(async () => { if (document.hidden || document.querySelector("dialog")) return; try { const v = await load(); box.replaceChildren(...v.flat(3).filter(Boolean)) } catch (e) { /* It shows again when it can. */ } }, 4000)
  return page("Processes and ports", [box], { stop: () => clearInterval(timer), up: "#/pane/" + pane })
}
