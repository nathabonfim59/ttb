#!/usr/bin/env python3
"""A language server for the checks: it knows `def` and calls the word `wrong` an error. Columns are
UTF-16 units, as with most of them. Waits for input and ends with it. How it was started and the settings
it got are written into `told` beside it."""
import json, os, re, sys
docs = {}
def told(what, x): open(os.path.join(os.path.dirname(sys.argv[0]), "told"), "a").write("%s %s\n" % (what, json.dumps(x, separators=(",", ":"))))
told("args", sys.argv[1:]); print("the speaker is awake", file=sys.stderr, flush=True)
def send(m):
    b = json.dumps({"jsonrpc": "2.0", **m}).encode()
    sys.stdout.buffer.write(b"Content-Length: %d\r\n\r\n" % len(b) + b); sys.stdout.buffer.flush()
def u16(s): return len(s.encode("utf-16-le")) // 2
def at(line, col): return line.encode("utf-16-le")[:col * 2].decode("utf-16-le")
def span(row, line, a, b): return {"start": {"line": row, "character": u16(line[:a])}, "end": {"line": row, "character": u16(line[:b])}}
def word(uri, p):
    line = docs[uri].split("\n")[p["line"]]; k = len(at(line, p["character"]))
    for m in re.finditer(r"\w+", line):
        if m.start() <= k <= m.end(): return m.group()
    return ""
def uses(name): return [{"uri": u, "range": span(i, l, m.start(), m.end())} for u, t in sorted(docs.items()) for i, l in enumerate(t.split("\n")) for m in re.finditer(r"\b%s\b" % re.escape(name), l)]
def look(uri):
    out = [{"range": span(i, l, m.start(), m.end()), "severity": 1, "message": "this is wrong"} for i, l in enumerate(docs[uri].split("\n")) for m in re.finditer("wrong", l)]
    send({"method": "textDocument/publishDiagnostics", "params": {"uri": uri, "diagnostics": out}})
while True:
    size = 0
    while True:
        h = sys.stdin.buffer.readline()
        if not h: sys.exit()
        if h == b"\r\n": break
        if h.lower().startswith(b"content-length:"): size = int(h.split(b":")[1])
    m = json.loads(sys.stdin.buffer.read(size)); k = m.get("method"); p = m.get("params") or {}
    uri = (p.get("textDocument") or {}).get("uri", ""); r = None
    if k == "exit" : sys.exit()
    if k == "initialize": told("options", p.get("initializationOptions"))
    if k == "initialized": send({"id": 900, "method": "workspace/configuration", "params": {"items": [{"section": "python.analysis"}, {"section": "other"}]}})
    if k is None and m.get("id") == 900: told("asked", m.get("result"))
    if k == "initialize": r = {"capabilities": {"textDocumentSync": 1}}
    if k == "textDocument/didOpen": docs[uri] = p["textDocument"]["text"]; look(uri)
    if k == "textDocument/didChange": docs[uri] = p["contentChanges"][-1]["text"]; look(uri)
    if k == "textDocument/didClose": docs.pop(uri, None)
    if k and "id" in m:
        if "position" in p: name = word(uri, p["position"])
        if name_wanted := k.endswith("/definition"):
            r = [{"uri": u, "range": span(i, l, 4, 4 + len(name))} for u, t in docs.items() for i, l in enumerate(t.split("\n")) if l.startswith("def %s(" % name)]
        if k.endswith("/references"): r = uses(name)
        if k.endswith("/hover"): r = {"contents": {"kind": "markdown", "value": "```python\ndef %s()\n```\nSays what it is." % name}} if name else None
        if k.endswith("/completion"): r = {"isIncomplete": False, "items": [{"label": n, "detail": "function", "insertText": n} for n in ("alpha_one", "alpha_two", "beta")]}
        if k.endswith("/signatureHelp"): r = {"signatures": [{"label": "f(first, second)", "parameters": [{"label": "first"}, {"label": "second"}]}], "activeParameter": 1 if "," in at(docs[uri].split("\n")[p["position"]["line"]], p["position"]["character"]) else 0}
        if k.endswith("/rename"):
            ch = {}
            for x in uses(name): ch.setdefault(x["uri"], []).append({"range": x["range"], "newText": p["newName"]})
            r = {"changes": ch}
        if k.endswith("/formatting"): r = [{"range": span(i, l, len(l.rstrip()), len(l)), "newText": ""} for i, l in enumerate(docs[uri].split("\n")) if l != l.rstrip()]
        if k.endswith("/codeAction"): r = [{"title": "Make it right", "edit": {"changes": {uri: [{"range": d["range"], "newText": "right"} for d in p["context"]["diagnostics"]]}}}]
        if k == "workspace/symbol": r = [{"name": g.group(1), "kind": 12, "location": {"uri": u, "range": span(i, l, 4, 5)}} for u, t in docs.items() for i, l in enumerate(t.split("\n")) if (g := re.match(r"def (\w+)", l)) and p["query"] in g.group(1)]
        send({"id": m["id"], "result": r})
