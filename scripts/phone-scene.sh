# A made-up computer for the checks and pictures of the web app; sourced with the program as the first argument.
# Afterwards $at is the address of `ttb phone`, $code a code for it, and $dir/shop a repository with changes.
t=$(realpath "$1"); dir=$(cd "$(mktemp -d)" && pwd -P); chmod 700 "$dir"; mkdir -p "$dir/home" "$dir/bin" "$dir/conf" "$dir/state" "$dir/shop/src"
export HOME="$dir/home" TTB_SOCKET="$dir/s.sock" TTB_CONFIG_DIR="$dir/conf" TTB_STATE_DIR="$dir/state" XDG_CACHE_HOME="$dir/home/.cache" SHELL=/bin/bash PATH="$dir/bin:$PATH" TTB_UPDATE_URL=file:///nowhere
export GIT_AUTHOR_NAME=Sam GIT_AUTHOR_EMAIL=sam@localhost GIT_COMMITTER_NAME=Sam GIT_COMMITTER_EMAIL=sam@localhost GIT_CONFIG_NOSYSTEM=1
unset TTB_PANE TTB_WS
trap 'kill ${served:-} ${held:-} 2>/dev/null; "$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
printf 'PS1="\\[\\e[34m\\]shop\\[\\e[0m\\]$ "\n' > "$HOME/.bashrc"
cat > "$dir/bin/gh" <<'G'
#!/bin/sh
case "$1 $2" in
"pr list") echo '[{"number":41,"title":"Round coupons once","author":{"login":"sam"},"updatedAt":"2027-01-01T08:00:00Z","labels":[{"name":"cart"}],"isDraft":false,"reviewDecision":"APPROVED","headRefName":"coupons","state":"OPEN"}]';;
"issue list") echo '[{"number":38,"title":"Gift cards lose their cents","author":{"login":"kim"},"updatedAt":"2026-12-30T08:00:00Z","labels":[],"comments":[],"state":"OPEN"}]';;
"pr view") printf '%s\n' '{"number":41,"title":"Round coupons once","body":"The total was **rounded twice**.\n\n- [x] tests\n- [ ] <img src=x onerror=alert(1)>","author":{"login":"sam"},"createdAt":"2027-01-01T08:00:00Z","state":"OPEN","comments":[{"author":{"login":"kim"},"createdAt":"2027-01-01T09:00:00Z","body":"Looks right."}],"url":"https://example.com/41","headRefName":"coupons","baseRefName":"main","additions":12,"deletions":3,"changedFiles":2,"statusCheckRollup":[{"name":"test","conclusion":"SUCCESS"}],"mergeable":"MERGEABLE","reviews":[],"isDraft":false}';;
"pr diff") printf 'diff --git a/a.ts b/a.ts\n--- a/a.ts\n+++ b/a.ts\n@@ -1 +1 @@\n-old\n+new\n';;
*) echo "no such thing" >&2; exit 1;;
esac
G
cat > "$dir/bin/aider" <<'A'
#!/usr/bin/env python3
import sys
print("\033]0;%s\007\033[2J\033[HShops in Japan need prices in yen.\n\nRun make migrate?\n\n❯ 1. Yes\n  2. Yes, and do not ask again\n  3. No" % sys.argv[1], flush=True)
got = input(); print("\033[2J\033[HThank you, you said " + got + "\n\n> ", flush=True); input()
A
chmod +x "$dir/bin/"*; cd "$dir/shop"; git init -q -b main
printf '# Shop\n\nA *small* shop. Run `make`.\n\n| Part | Does |\n| --- | --- |\n| cart | adds up |\n\n- one\n- two\n' > README.md
printf 'import { Cart } from "./types"\n\n// What the whole cart costs.\nexport function total(cart: Cart): number {\n  let sum = 0\n  for (const line of cart.lines) sum += line.price * line.count\n  return Math.round(sum)\n}\n' > src/total.ts
printf 'export type Cart = { lines: { price: number; count: number }[] }\n' > src/types.ts; cp "$here/../phone/web/icon-192.png" logo.png
git add -A; git commit -qm "Add up the cart"; printf 'all:\n\techo ok\n' > Makefile; git add -A; git commit -qm "Build with make"
git remote add origin "$dir/origin.git"; git init -q --bare -b main "$dir/origin.git"; git push -qu origin main 2>/dev/null
sed -i.bak 's/Math.round(sum)/sum/' src/total.ts; rm src/total.ts.bak; printf 'Yen has no cents.\n' > notes.md
json() { python3 -I -c 'import json,sys; d=json.load(sys.stdin); print(eval(sys.argv[1]))' "$1"; }
"$t" new "$dir/shop" --name shop >/dev/null; p1=$("$t" pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
p2=$("$t" tab new shop --cwd "$dir/shop" --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); p3=$("$t" tab new shop --cwd "$dir/shop" --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
"$t" send "%$p1" "clear; git log --oneline; ls" --enter; "$t" send "%$p2" "aider 'Prices in yen'" --enter; "$t" send "%$p3" "clear; for i in \$(seq 1 300); do echo line \$i; done" --enter
"$t" wait "%$p2" --until waiting --timeout 6 >/dev/null
port=$((20000 + BASHPID % 20000)); mkfifo "$dir/keys"; sleep 600 > "$dir/keys" & held=$!
"$t" phone --port $port < "$dir/keys" > "$dir/said" 2>&1 & served=$!
for _ in $(seq 60); do grep -q '^Code' "$dir/said" && break; sleep 0.1; done
at="http://127.0.0.1:$port"; code=$(grep -oE '#[A-Z0-9]{8}' "$dir/said" | tail -1 | tr -d '#')
