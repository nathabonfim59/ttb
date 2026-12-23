"""Stands in for a model: answers every chat over the OpenAI protocol, slowly enough to be seen.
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
        if not q.get("stream"):
            return self.send("application/json", json.dumps({**base, "object": "chat.completion", "usage": use, "choices": [{"index": 0, "message": {"role": "assistant", "content": "all good"}, "finish_reason": "stop"}]}).encode())
        out = b""
        for d, end in (({"role": "assistant", "content": "all good"}, None), ({}, "stop")):
            out += b"data: " + json.dumps({**base, "object": "chat.completion.chunk", "usage": use if end else None, "choices": [{"index": 0, "delta": d, "finish_reason": end}]}).encode() + b"\n\n"
        self.send("text/event-stream", out + b"data: [DONE]\n\n")

http.server.ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
