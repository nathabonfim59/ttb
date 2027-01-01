#!/usr/bin/env bash
# What wakes up a phone that has the app closed, sent to a stand-in for the service of a browser that checks who signed
# it, and the page over HTTPS with a stand-in for Tailscale. Usage: scripts/phone-push.sh bin/ttb
set -uo pipefail
for n in openssl curl python3; do command -v $n >/dev/null || { echo "skip messages to phones: no $n"; exit 0; }; done
t=$(realpath "$1"); dir=$(cd "$(mktemp -d)" && pwd -P); chmod 700 "$dir"; mkdir "$dir/conf" "$dir/state" "$dir/bin" "$dir/work"
export TTB_SOCKET="$dir/s.sock" TTB_CONFIG_DIR="$dir/conf" TTB_STATE_DIR="$dir/state" SHELL=/bin/sh PATH="$dir/bin:$PATH"; unset TTB_PANE TTB_WS
served= held= sink=; trap 'kill $served $held $sink 2>/dev/null; "$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
port=$((20000 + $$ % 20000)); far=$((port + 1)); at="http://127.0.0.1:$port"
openssl req -x509 -newkey rsa:2048 -nodes -keyout "$dir/tls.key" -out "$dir/tls.pem" -days 2 -subj /CN=localhost -addext subjectAltName=DNS:localhost >/dev/null 2>&1; export CURL_CA_BUNDLE="$dir/tls.pem"
cat > "$dir/sink.py" <<'P'
import base64, http.server, json, os, ssl, subprocess, sys, time
d, port = sys.argv[1], int(sys.argv[2])
raw = lambda s: base64.urlsafe_b64decode(s + "=" * (-len(s) % 4))
def number(b): b = b.lstrip(b"\0") or b"\0"; b = (b"\0" if b[0] > 127 else b"") + b; return b"\x02" + bytes([len(b)]) + b
def signed(auth):
    t, k = [x.split("=", 1)[1] for x in auth.removeprefix("vapid ").split(", ")]; head, body, sig = t.split("."); s, key = raw(sig), raw(k)
    der = number(s[:32]) + number(s[32:]); open(d + "/sig", "wb").write(b"\x30" + bytes([len(der)]) + der); open(d + "/said", "w").write(head + "." + body)
    # A point on P-256 as openssl wants it.
    open(d + "/pub", "wb").write(bytes.fromhex("3059301306072a8648ce3d020106082a8648ce3d030107034200") + key)
    ok = subprocess.run(["openssl", "dgst", "-sha256", "-keyform", "DER", "-verify", d + "/pub", "-signature", d + "/sig", d + "/said"], capture_output=True, text=True).stdout
    c = json.loads(raw(body)); return f"{'signed' if 'Verified OK' in ok else 'WRONG'} aud={c['aud']} {'soon' if 0 < c['exp'] - time.time() < 86400 else 'BAD TIME'} key={k}"
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        n = int(self.headers.get("Content-Length") or 0); self.rfile.read(n)
        try: who = signed(self.headers["Authorization"])
        except Exception as e: who = f"BROKEN {e!r}"
        open(d + "/got", "a").write(f"{self.path} bytes={n} ttl={self.headers['TTL']} {who}\n"); self.send_response(410 if "gone" in self.path else 201); self.end_headers()
    def log_message(self, *a): pass
s = http.server.HTTPServer(("127.0.0.1", port), H); c = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); c.load_cert_chain(d + "/tls.pem", d + "/tls.key"); s.socket = c.wrap_socket(s.socket, server_side=True); s.serve_forever()
P
python3 -I "$dir/sink.py" "$dir" $far & sink=$!
mkfifo "$dir/keys"; sleep 110 > "$dir/keys" & held=$!
begin() { : > "$dir/said"; "$t" phone --port $port "$@" < "$dir/keys" > "$dir/said" 2>"$dir/wrong" & served=$!; for _ in $(seq 100); do grep -q '^Code' "$dir/said" && break; sleep 0.1; done; code=$(grep -oE '#[A-Z0-9]{8}' "$dir/said" | tail -1 | tr -d '#'); }
pair() { curl -s -X POST "$at/pair?code=$code&name=$1" | grep -oE '"token":"[^"]*' | cut -d'"' -f4; }
get() { curl -s -m 9 -H "Authorization: Bearer $1" "$at$2" "${@:3}"; }
"$t" new "$dir/work" --name desk >/dev/null; p=$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); "$t" send "%$p" "sleep 100" --enter
says() { TTB_PANE=$p "$t" hook claude <<<"{\"session_id\":\"q\",$1}"; }
begin; a=$(pair One); get "$a" /api/push -d "{\"endpoint\":\"https://localhost:$far/one\",\"done\":false}" >/dev/null; key=$(get "$a" /api/push | grep -oE '"key":"[^"]*' | cut -d'"' -f4)
get "$a" /api/push/try -d '' >/dev/null; for _ in $(seq 30); do [ -s "$dir/got" ] && break; sleep 0.1; done
check "one to try goes out" "$(cat "$dir/got" 2>/dev/null)" "/one bytes=0 ttl=3600 signed aud=https://localhost:$far soon key=$key"
new=$(get "$a" /api/code -d '' | grep -oE '"code":"[^"]*' | cut -d'"' -f4); code=$new; b=$(pair Two); get "$b" /api/push -d "{\"endpoint\":\"https://localhost:$far/gone\",\"done\":true}" >/dev/null
# Started anew, nobody has the page open.
kill $served; wait $served 2>/dev/null; rm "$dir/got"; begin
says '"hook_event_name":"UserPromptSubmit"'; says '"hook_event_name":"PermissionRequest","tool_name":"Bash","tool_input":{"command":"make secret"}'; sleep 3
says '"hook_event_name":"PostToolUse"'; sleep 7; check "a question that was answered soon wakes nobody" "[$(cat "$dir/got" 2>/dev/null)]" "[]"
says '"hook_event_name":"PermissionRequest","tool_name":"Bash","tool_input":{"command":"make secret"}'; for _ in $(seq 130); do [ "$(grep -c . "$dir/got" 2>/dev/null)" = 2 ] && break; sleep 0.1; done
check "one that waits does" "$(cat "$dir/got")" "/one bytes=0"; check "on every device" "$(cat "$dir/got")" "/gone bytes=0"; sleep 1
check "a browser that wants none any more is left alone" "$(cat "$dir/state/phones.json" | grep -c /gone) $(grep -c /one "$dir/state/phones.json")" "0 1"
get "$a" /api/all >/dev/null; rm "$dir/got"; says '"hook_event_name":"PostToolUse"'; says '"hook_event_name":"PermissionRequest","tool_name":"Bash","tool_input":{"command":"make secret"}'; sleep 10
check "who has the app open sees it there" "[$(cat "$dir/got" 2>/dev/null)]" "[]"
kill $served; wait $served 2>/dev/null
# Tailscale, as it answers where HTTPS is on.
cat > "$dir/bin/tailscale" <<J
#!/bin/sh
case "\$1" in
version) echo 1.90;;
status) echo '{"BackendState":"Running","CertDomains":["desk.tail1.ts.net"],"Self":{"TailscaleIPs":["127.0.0.1"]},"Peer":{}}';;
serve) echo "\$*" >> "$dir/serve"; [ -e "$dir/refuse" ] && { echo "Serve is not enabled on your tailnet." >&2; exit 1; }
  printf 'Available within your tailnet:\n\nhttps://desk.tail1.ts.net:$port/\n|-- proxy http://127.0.0.1:$port\n\nPress Ctrl+C to exit.\n'; echo \$\$ > "$dir/pid"; exec sleep 100;;
esac
J
chmod +x "$dir/bin/tailscale"; begin --tailscale
check "the address has HTTPS" "$(cat "$dir/said")" "https://desk.tail1.ts.net:$port/#$code"; check "Tailscale passes it on to this computer alone" "$(cat "$dir/serve")" "serve --https=$port http://127.0.0.1:$port"; check "where it is served" "$(curl -s -o /dev/null -w '%{http_code}' "$at/")" 200
n=$(cat "$dir/pid"); kill -9 $served; wait $served 2>/dev/null; for _ in $(seq 30); do kill -0 "$n" 2>/dev/null || break; sleep 0.1; done; check "Tailscale stops with it, however it ends" "$(kill -0 "$n" 2>/dev/null && echo there || echo gone)" gone
touch "$dir/refuse"; begin --tailscale; check "without HTTPS it goes on as before" "$(cat "$dir/said")" "http://127.0.0.1:$port/#$code"; check "and says why" "$(cat "$dir/wrong")" "Serve is not enabled"
exit $bad
