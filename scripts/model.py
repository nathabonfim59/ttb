"""Stands in for a model: answers every chat over the OpenAI protocols (chat and responses),
Anthropic's and Gemini's, slowly enough to be seen.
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
        path = self.path.split("?")[0]
        if path.endswith("/responses"): return self.respond(q)
        if path.endswith("/messages/count_tokens"): return self.send("application/json", b'{"input_tokens":5}')
        if path.endswith("/messages"): return self.message(q)
        if ":" in path: return self.generate(path.rsplit(":", 1)[1])
        if not q.get("stream"):
            return self.send("application/json", json.dumps({**base, "object": "chat.completion", "usage": use, "choices": [{"index": 0, "message": {"role": "assistant", "content": "all good"}, "finish_reason": "stop"}]}).encode())
        out = b""
        for d, end in (({"role": "assistant", "content": "all good"}, None), ({}, "stop")):
            out += b"data: " + json.dumps({**base, "object": "chat.completion.chunk", "usage": use if end else None, "choices": [{"index": 0, "delta": d, "finish_reason": end}]}).encode() + b"\n\n"
        self.send("text/event-stream", out + b"data: [DONE]\n\n")
    def message(self, q):
        whole = {"id": "msg_1", "type": "message", "role": "assistant", "model": q.get("model", "m"), "content": [{"type": "text", "text": "all good"}], "stop_reason": "end_turn", "stop_sequence": None, "usage": {"input_tokens": 5, "output_tokens": 3}}
        if not q.get("stream"): return self.send("application/json", json.dumps(whole).encode())
        out = b""
        for kind, more in (
            ("message_start", {"message": {**whole, "content": [], "stop_reason": None}}),
            ("content_block_start", {"index": 0, "content_block": {"type": "text", "text": ""}}),
            ("content_block_delta", {"index": 0, "delta": {"type": "text_delta", "text": "all good"}}),
            ("content_block_stop", {"index": 0}),
            ("message_delta", {"delta": {"stop_reason": "end_turn", "stop_sequence": None}, "usage": {"output_tokens": 3}}),
            ("message_stop", {})):
            out += f"event: {kind}\ndata: ".encode() + json.dumps({"type": kind, **more}).encode() + b"\n\n"
        self.send("text/event-stream", out)
    def generate(self, how):
        if how == "countTokens": return self.send("application/json", b'{"totalTokens":5}')
        whole = json.dumps({"candidates": [{"content": {"role": "model", "parts": [{"text": "all good"}]}, "finishReason": "STOP", "index": 0}], "usageMetadata": {"promptTokenCount": 5, "candidatesTokenCount": 3, "totalTokenCount": 8}, "modelVersion": "m"}).encode()
        if how == "streamGenerateContent": return self.send("text/event-stream", b"data: " + whole + b"\n\n")
        self.send("application/json", whole)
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

class Server(http.server.ThreadingHTTPServer):
    # Agents drop what they no longer want to hear.
    def handle_error(self, *a):
        if not isinstance(sys.exc_info()[1], ConnectionError): super().handle_error(*a)

Server(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
