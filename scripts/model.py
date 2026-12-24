"""Stands in for a model: answers every chat over the OpenAI protocols (chat and responses), slowly enough to be seen.
Usage: model.py PORT"""
import http.server, json, sys, time

class H(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, *a): pass
    def send(self, kind, body):
        self.send_response(200); self.send_header("content-type", kind); self.send_header("content-length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_GET(self): self.send("application/json", b'{"object":"list","data":[{"id":"m","object":"model"}]}')
    def do_POST(self):
        q = json.loads(self.rfile.read(int(self.headers.get("content-length", 0))) or b"{}")
        base = {"id": "c1", "created": 1, "model": "m"}
        use = {"prompt_tokens": 5, "completion_tokens": 3, "total_tokens": 8}
        time.sleep(1.5)
        if self.path.endswith("/responses"): return self.respond(q)
        if not q.get("stream"):
            return self.send("application/json", json.dumps({**base, "object": "chat.completion", "usage": use, "choices": [{"index": 0, "message": {"role": "assistant", "content": "all good"}, "finish_reason": "stop"}]}).encode())
        out = b""
        for d, end in (({"role": "assistant", "content": "all good"}, None), ({}, "stop")):
            out += b"data: " + json.dumps({**base, "object": "chat.completion.chunk", "usage": use if end else None, "choices": [{"index": 0, "delta": d, "finish_reason": end}]}).encode() + b"\n\n"
        self.send("text/event-stream", out + b"data: [DONE]\n\n")
    def respond(self, q):
        part = {"type": "output_text", "text": "all good", "annotations": []}
        item = {"id": "i1", "type": "message", "role": "assistant", "status": "completed", "content": [part]}
        use = {"input_tokens": 5, "output_tokens": 3, "total_tokens": 8, "input_tokens_details": {"cached_tokens": 0}, "output_tokens_details": {"reasoning_tokens": 0}}
        whole = {"id": "r1", "object": "response", "created_at": 1, "model": q.get("model", "m"), "status": "completed", "output": [item], "usage": use}
        if not q.get("stream"): return self.send("application/json", json.dumps(whole).encode())
        at = {"item_id": "i1", "output_index": 0, "content_index": 0}
        out = b""
        for n, (kind, more) in enumerate([
            ("response.created", {"response": {**whole, "status": "in_progress", "output": [], "usage": None}}),
            ("response.output_item.added", {"output_index": 0, "item": {**item, "status": "in_progress", "content": []}}),
            ("response.content_part.added", {**at, "part": {**part, "text": ""}}),
            ("response.output_text.delta", {**at, "delta": "all good"}),
            ("response.output_text.done", {**at, "text": "all good"}),
            ("response.content_part.done", {**at, "part": part}),
            ("response.output_item.done", {"output_index": 0, "item": item}),
            ("response.completed", {"response": whole})]):
            out += f"event: {kind}\ndata: ".encode() + json.dumps({"type": kind, "sequence_number": n, **more}).encode() + b"\n\n"
        self.send("text/event-stream", out)

http.server.ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
