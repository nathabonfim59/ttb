#!/usr/bin/env bash
# The web app's side on the computer: pairing, who is let in, what it is told and may ask for. Reads the QR code when zbarimg is
# there. Usage: scripts/phone.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); mkdir "$dir/conf" "$dir/work"; port=$((20000 + $$ % 20000)); at=http://127.0.0.1:$port
export TTB_SOCKET="$dir/s.sock" TTB_CONFIG_DIR="$dir/conf" SHELL=/bin/sh
served= other=; trap 'kill $served $other 2>/dev/null; "$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
cd "$dir/work"; git init -q -b main; git -c user.name=x -c user.email=x@example.com commit -q --allow-empty -m one; echo 'new line' > fresh.txt; mkdir sub; echo inside > sub/deep.txt
"$t" new "$dir/work" --name desk >/dev/null
# Enter comes through a pipe that stays open.
mkfifo "$dir/keys"; sleep 60 > "$dir/keys" & other=$!
"$t" phone --port $port < "$dir/keys" > "$dir/said" 2>&1 & served=$!
for _ in $(seq 40); do grep -q '^Code' "$dir/said" && break; sleep 0.1; done
code=$(grep -oE '#[A-Z0-9]{8}' "$dir/said" | tail -1 | tr -d '#'); check "it shows a code" "$(tail -2 "$dir/said")" "$at/#$code"
if command -v zbarimg >/dev/null; then
    python3 -I - "$dir/said" "$dir/qr.pgm" <<'PYEND'
import sys
rows = []
for line in open(sys.argv[1], encoding="utf-8"):
    if not line.startswith("\x1b[30;107m"): continue
    s = line.strip().removeprefix("\x1b[30;107m").removesuffix("\x1b[0m")
    for up in (True, False): rows.append([0 if ch == "█" or ch == ("▀" if up else "▄") else 255 for ch in s])
k = 8; w = len(rows[0]) * k
open(sys.argv[2], "wb").write(b"P5 %d %d 255\n" % (w, len(rows) * k) + b"".join(bytes(v for v in r for _ in range(k)) * k for r in rows))
PYEND
    check "a camera reads it" "$(zbarimg -q --raw "$dir/qr.pgm" 2>&1)" "$at/#$code"
fi
get() { curl -s -m 25 -H "Authorization: Bearer $token" "$at$1" "${@:2}"; }
token=; check "nobody gets in without a token" "$(get /api/all -w ' %{http_code}')" "401"; token=ABCDEFG; check "nor with a wrong one" "$(get /api/all -w ' %{http_code}')" "401"
check "nor to a pane" "$(get '/api/call?method=pane.send' -d '{"pane":1,"data":"dG91Y2ggbm8N"}' -w ' %{http_code}'; ls)" "401"; check "a wrong code" "$(curl -s -X POST "$at/pair?code=WRONG&name=x")" "isn't the code"
check "asking for a page is no pairing" "$(curl -s "$at/pair?code=$code" -w ' %{http_code}')" 404
token=$(curl -s -X POST "$at/pair?code=${code:0:4}-${code:4}&name=My%20Phone" | grep -oE '"token":"[^"]*' | cut -d'"' -f4); check "the right one pairs" "${#token}" 43
check "it works once" "$(curl -s -X POST "$at/pair?code=$code&name=y")" "expired"; check "the computer says who came" "$(tail -1 "$dir/said")" "Paired with My Phone."
check "the token isn't kept" "$(grep -c "$token" "$dir/state/phones.json"; stat -c %a "$dir/state/phones.json" 2>/dev/null || stat -f %Lp "$dir/state/phones.json")" $'0\n600'
all=$(get /api/all); check "workspaces" "$all" '"name":"desk"'; pane=$("$t" pane ls --all --json | grep -oE '"pane":[0-9]+' | head -1 | cut -d: -f2)
call() { get "/api/call?method=$1" -d "$2" "${@:3}"; }
call pane.send "{\"pane\":$pane,\"data\":\"$(printf 'printf "\\033[31mred\\033[0m %%s\\n" $((40+2))\r' | base64 | tr -d '\n')\"}" >/dev/null; sleep 0.6
one=$(get "/api/screens?panes=$pane:0:"); check "what it types runs, in its colors" "$one" '["red",16777217,0,0],[" 42"'
# In milliseconds; the bash of macOS has no clock that fine.
now() { python3 -I -c 'import time; print(int(time.time() * 1000))'; }
mark_of() { grep -oE '"mark":"[0-9a-f.]+' | head -1 | cut -d'"' -f4; }; mark=$(mark_of <<<"$one"); was=$(now); (sleep 1; "$t" send "%$pane" 'echo later-$((1+1))' --enter) & 
two=$(get "/api/screens?panes=$pane:0:$mark,999:0:gone"); took=$(($(now) - was)); check "a screen that stays the same is waited for" "$([ $took -gt 700 ] && [ $took -lt 6000 ] && echo waited || echo "$took ms")" waited; check "and comes when it changes" "$two" later
call pane.resize "{\"pane\":$pane,\"rows\":20,\"cols\":44}" >/dev/null; check "it can have the size of the phone" "$("$t" pane ls --all --json)" '"cols":44'
check "files" "$(call file.list "{\"path\":\"$dir/work\"}")" '"fresh.txt"'; check "one of them" "$(call file.part "{\"path\":\"$dir/work/fresh.txt\",\"at\":0,\"len\":99}")" "$(base64 < fresh.txt)"
check "a program" "$(call exec "{\"cwd\":\"$dir/work\",\"argv\":[\"git\",\"status\",\"--porcelain\"]}")" '?? fresh.txt'
# One that takes long keeps nobody waiting.
was=$(now); call exec '{"cwd":"/","argv":["sleep","2"]}' > "$dir/slow" & slow=$!; sleep 0.2; get /api/devices >/dev/null; call file.stat '{"path":"/"}' >/dev/null; took=$(($(now) - was)); check "a slow one holds up no other" "$([ $took -lt 1500 ] && echo quick || echo "$took ms")" quick; wait $slow; check "and is answered too" "$(cat "$dir/slow")" '"code":0'
for m in stop renew run attach nothing; do check "it can't ask for $m" "$(call $m '{}' -w ' %{http_code}')" "can't ask for that\"} 400"; done
check "nor for two things in one" "$(call sessions $'{}\n{"id":9,"method":"stop","params":{}}')" "no JSON"
head -c 2500000 /dev/urandom > "$dir/big"; up=$(base64 < "$dir/big" | tr -d '\n' | get '/api/upload?name=../a%20b%27.png' --data-binary @-); kept=$(grep -oE '"path":"[^"]*' <<<"$up" | cut -d'"' -f4)
check "a picture comes whole" "$(cmp "$dir/big" "$kept" && echo same)" same; check "under a tame name" "$kept" "/a b.png"; check "for the user alone" "$(stat -c %a "$(dirname "$kept")" 2>/dev/null || stat -f %Lp "$(dirname "$kept")")" 700; rm -rf "$(dirname "$kept")"
check "too much from a stranger isn't even read" "$(base64 < "$dir/big" | curl -s -m 9 -H 'Authorization: Bearer X' --data-binary @- "$at/api/upload?name=x")" "no request"
check "a tab" "$(call tab.new '{"ws":"desk"}'; "$t" pane ls --all --json | grep -o "\"pane\":" | wc -l | tr -d " ")" "}2"; check "what isn't there" "$(get /api/exec -w ' %{http_code}')" 404
for f in "/ text/html" "/share?text=x text/html" "/app.js javascript" "/app.css text/css" "/worker.js javascript" "/app.webmanifest manifest" "/icon-512.png image/png" "/icon-apple.png image/png"; do check "it has ${f% *}" "$(curl -si "$at${f% *}" | tr -d '\0' | head -3)" "${f#* }"; done
check "a browser knows who sends" "$(get /api/push)" '"key":"B'; check "the key is the user's alone" "$(stat -c %a "$dir/state/push.key" 2>/dev/null || stat -f %Lp "$dir/state/push.key")" 600
check "an address that is none" "$(get /api/push -d '{"endpoint":"http://127.0.0.1/x"}')" "no address"; check "a good one is kept" "$(get /api/push -d '{"endpoint":"https://push.invalid/abc"}'; cat "$dir/state/phones.json")" 'push.invalid/abc'
check "and can be taken back" "$(get /api/push -d '{"endpoint":""}'; grep -c push "$dir/state/phones.json")" 0
new=$(get /api/code -d ''); check "a code for one more" "$new" '"qr":["1111111'; c2=$(grep -oE '"code":"[^"]*' <<<"$new" | cut -d'"' -f4); check "which pairs" "$(curl -s -X POST "$at/pair?code=$c2&name=Tablet")" token; check "both are listed" "$(get /api/devices)" '"name":"Tablet"'; get '/api/forget?name=Tablet' -d '' >/dev/null; check "and one can be forgotten" "$("$t" phone ls | grep -c Tablet)" 0
check "the page loads nothing from elsewhere" "$(curl -si "$at/")" "default-src 'none'"
check "it listens here alone" "$(ss -ltnH 2>/dev/null | grep ":$port " || echo "127.0.0.1:$port")" "127.0.0.1:$port"
printf 'GET / HTTP/1.1\r\nContent-Length: 99999999999\r\n\r\n' | timeout 3 bash -c "exec 3<>/dev/tcp/127.0.0.1/$port; cat >&3; cat <&3" | head -1 > "$dir/odd"; check "too much is refused" "$(cat "$dir/odd")" 400
check "who is paired" "$("$t" phone ls)" "My Phone"; mark=$(get "/api/screens?panes=$pane:0:" | mark_of)
(sleep 1; "$t" phone rm "My Phone"; "$t" send "%$pane" 'echo secret-$((1+1))' --enter) & check "nor what it was still waiting for" "$(get "/api/screens?panes=$pane:0:$mark" -w ' %{http_code}')" 401; check "sent away it gets nothing" "$(get /api/all -w ' %{http_code}')" 401
check "an address that is none" "$("$t" phone --listen 1.2.3 2>&1)" "is no address"
exit $bad
