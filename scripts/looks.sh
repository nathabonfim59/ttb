#!/usr/bin/env bash
# Pictures of every part of the painted window with made-up projects, to compare its looks before and after a change.
# Needs what scripts/x11.sh needs. Usage: scripts/looks.sh bin/ttb PICTURES-FOLDER [dark|light] [WIDTHxHEIGHT]
# With Z=2 for a screen of twice the density, whose size is given in its own pixels, and with SCENE=scripts/site-pictures.sh
# for the pictures of the website instead, SCENE=scripts/modal-pictures.sh for questions and forms,
# SCENE=scripts/drag-pictures.sh for what is dragged, SCENE=scripts/linger-pictures.sh for tabs that open under it, or
# SCENE=scripts/lost-pictures.sh for a machine that can't be reached any more.
set -uo pipefail
t=$(realpath "$1"); theme=${3:-dark}; mkdir -p "$2"; pics=$(realpath "$2"); here=$(realpath "$(dirname "$0")"); size=${4:-1280x800}
dir=$(mktemp -d); chmod 700 "$dir"; mkdir -p "$dir/conf" "$dir/hub/bin" "$dir/work"
unset WAYLAND_DISPLAY TTB_PANE TTB_WS DISPLAY GH_TOKEN GITHUB_TOKEN
export XDG_RUNTIME_DIR="$dir" TTB_SOCKET="$dir/s.sock" SHELL=/bin/bash TTB_CONFIG_DIR="$dir/conf" HOME="$dir/work" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
export GIT_AUTHOR_NAME=Sam GIT_AUTHOR_EMAIL=sam@example.com GIT_COMMITTER_NAME=Sam GIT_COMMITTER_EMAIL=sam@example.com
x= wm= win=; trap '"$t" server stop >/dev/null 2>&1; kill $win $wm $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
# The stand-ins for curl and gh are those of hub.sh, with titles as people write them.
sed -n '/^cat > "$fake\/bin\/curl"/,/^chmod/p' "$here/hub.sh" > "$dir/hub.sh"; fake="$dir/hub"; . "$dir/hub.sh"
python3 -I - "$fake/bin/curl" <<'P'
import sys
s = open(sys.argv[1]).read()
s = s.replace('[item(100 + i, "Filler") for i in range(49)]', '[item(212 - i, x, labels=[{"name": l}] if l else []) for i, (x, l) in enumerate([("Cart total is wrong after removing a coupon", "bug"), ("Show delivery dates on the product page", "feature"), ("Search returns nothing for words with accents", "bug"), ("Document the webhook retry schedule", "docs"), ("Checkout button is hidden behind the keyboard on small phones", "bug"), ("Let shop owners export orders as CSV", "feature"), ("Upgrade the image service", "")])]')
s = s.replace("Broken thing", "Payment form loses focus after an error").replace('"Lower"', '"Split the checkout into steps"').replace('"Upper"', '"Remember the last delivery address"').replace("them/thing", "acme/storefront").replace("them:", "acme:")
# People, times and a talk, so that a page has something to read.
s = s.replace("import json, os, re, sys, urllib.parse", """import json, os, re, sys, time, urllib.parse
def past(h): return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(time.time() - h * 3600))
WHO = ["noor", "sam", "kim", "leo"]""", 1)
s = s.replace('"updated_at": "2026-01-01T00:00:00Z", "user": {"login": "someone"}', '"created_at": past(50 + n % 9), "updated_at": past(2 + (212 - n if n > 99 else n % 3) * 7), "user": {"login": WHO[n % 4]}')
s = s.replace('comments=1, labels=[{"name": "bug"}]', 'comments=2, labels=[{"name": "bug"}]')
i = s.index('body="- step **one**'); j = s.index('after it"', i) + len('after it"')
s = s[:i] + 'comments=2, labels=[{"name": "bug"}], body="After a payment is refused, the cursor is gone from the form. One has to click into it again to correct the number.\\n\\n1. Pay with a card that is refused\\n2. Close the message\\n3. Type: nothing happens\\n\\nSeen in `src/checkout/payment.ts` since the new steps."' + s[j:]
s = s.replace('[{"user": {"login": "other"}, "created_at": "2026-01-02T00:00:00Z", "body": "I see it *too*"}]', '[{"user": {"login": "kim"}, "created_at": past(20), "body": "Same in Firefox. The message takes the focus and **never gives it back**."}, {"user": {"login": "leo"}, "created_at": past(3), "body": "It should go to the first field with an error. See #211 for the same thing on the product page."}]')
open(sys.argv[1], "w").write(s)
P
export PATH="$fake/bin:$PATH"; printf 'PS1="\\[\\e[34m\\]\\W\\[\\e[0m\\] \\$ "\n' > "$dir/work/.bashrc"
printf '{"theme_preset": "%s"'"${MORE:-}"', "window_opacity": 1.0%s}' "$theme" "${CONF:+, $CONF}" > "$dir/conf/config.json"
a="$dir/work/storefront"; b="$dir/work/payments-api"; mkdir -p "$a/src/checkout" "$a/docs" "$b/src"
cd "$a"; git init -q -b main; git remote add origin https://github.com/acme/storefront
cat > src/checkout/total.ts <<'T'
import { Cart, Coupon } from "./types"

// The sum of a cart in cents, with its coupons applied in order.
export function total(cart: Cart, coupons: Coupon[] = []): number {
  let sum = 0
  for (const line of cart.lines) {
    sum += line.price * line.count
  }
  for (const coupon of coupons) {
    sum -= Math.round(sum * coupon.percent / 100)
  }
  return Math.max(sum, 0)
}

export function format(cents: number, currency = "EUR"): string {
  return new Intl.NumberFormat("en", { style: "currency", currency }).format(cents / 100)
}
T
echo 'export type Cart = { lines: { price: number; count: number }[] }' > src/checkout/types.ts; echo 'export const steps = ["address", "delivery", "payment"]' > src/checkout/steps.ts; echo '{ "name": "storefront", "version": "2.4.0" }' > package.json
printf '# Storefront\n\nThe shop that customers see. It talks to **payments-api** and keeps carts for 30 days.\n\n## Getting started\n\n1. Install with `npm install`\n2. Copy `.env.example` to `.env`\n3. Run `npm run dev`\n\n> Orders in the test shop are never delivered.\n\n| Command | What it does |\n| --- | --- |\n| `npm test` | runs all tests |\n| `npm run build` | makes the release |\n\n- [x] Cart\n- [x] Coupons\n- [ ] Gift cards\n' > README.md; echo 'Delivery times' > docs/delivery.md
git add -A; git commit -qm "Coupons can be combined"; echo x >> docs/delivery.md; git commit -qam "Describe delivery times"; git checkout -q -b checkout-steps
sed -i 's/let sum = 0/let sum = cart.shipping ?? 0/; s/  return Math.max(sum, 0)/  \/\/ A coupon never makes a cart negative.\n  return Math.max(Math.round(sum), 0)/' src/checkout/total.ts; echo 'export const next = (s: string) => steps[steps.indexOf(s) + 1]' >> src/checkout/steps.ts; echo 'draft' > docs/gift-cards.md; git add src/checkout/steps.ts
cd "$b"; git init -q -b main; echo 'package main' > src/main.go; git add -A; git commit -qm "Start"; echo '// retries' >> src/main.go
export XAUTHORITY="$dir/auth"; touch "$XAUTHORITY"; key=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')
Xvfb -noreset -displayfd 3 -screen 0 "${size}x24" 3>"$dir/number" >"$dir/x.log" 2>&1 & x=$!
for _ in $(seq 250); do [ -s "$dir/number" ] && break; sleep 0.1; done; [ -s "$dir/number" ] || { echo "FAIL no X server: $(cat "$dir/x.log" 2>/dev/null)"; exit 1; }
n=$(cat "$dir/number"); xauth -q add ":$n" . "$key"; export DISPLAY=:$n
xsetroot -solid '#777777' 2>/dev/null; Z=${Z:-1}; [ "$Z" = 1 ] || xprop -root -f RESOURCE_MANAGER 8s -set RESOURCE_MANAGER "Xft.dpi: $((96 * Z))"
"$t" machine add build sam@build.example >/dev/null; cd "$a"; "$t" new "$a" --name shop >/dev/null; "$t" window shop >"$dir/win.log" 2>&1 & win=$!
id=; for _ in $(seq 50); do id=$(xdotool search --class ttb 2>/dev/null | tail -1); [ -n "$id" ] && break; sleep 0.1; done
[ -n "$id" ] || { echo "FAIL no window: $(cat "$dir/win.log")"; exit 1; }
xdotool windowmove "$id" 0 0; xdotool windowsize --sync "$id" "${size%x*}" "${size#*x}"; xdotool windowfocus "$id"; sleep 1
W=$((${size%x*} / Z)); H=$((${size#*x} / Z))
shot() { kill -0 "$win" 2>/dev/null || { echo "FAIL the window is gone before $1:"; tail -20 "$dir/win.log"; exit 1; }; import -window "$id" "$pics/$theme-$1.png"; }
k() { xdotool key --delay 40 "$@"; sleep 0.45; }
w() { xdotool type --delay 12 "$1"; sleep 0.45; }
at() { xdotool mousemove --window "$id" $(($1 * Z)) $(($2 * Z)); sleep 0.2; [ -n "${3:-}" ] && { xdotool click "$3"; sleep 0.5; }; }
find() { k ctrl+shift+p; w "$1"; k Return; sleep 0.4; }
panes() { "$t" pane ls --all --json | grep -o '"pane":[0-9]*' | cut -d: -f2; }
says() { local more="${4:+,$4}"; TTB_PANE=$1 "$t" hook "$2" <<<"{\"hook_event_name\":\"$3\",\"session_id\":\"s$1\"$more}" >>"$dir/hook.log" 2>&1; }
[ -z "${SCENE:-}" ] || { . "$here/$(basename "$SCENE")"; exit; }
p1=$(panes | head -1); "$t" send %$p1 'clear; git log --oneline; git status -s' --enter
for n in "$a" "$a" "$b" "$b" "$dir/work"; do "$t" "$n" >/dev/null 2>&1; sleep 0.2; done
q=($(panes)); names=("Checkout steps" "Coupon rounding" "Dev server" "Webhook retries" "Database migration" "notes")
i=0; for tab in $("$t" tab ls --json | grep -o '"id":[0-9]*' | cut -d: -f2 | head -6); do "$t" tab rename "$tab" "${names[$i]}" >/dev/null 2>&1; i=$((i + 1)); done
printf '\n  Plan the migration\n\n  I read the three files that touch the payments table. The\n  migration adds a column with a default, then fills it in\n  batches of 1000, so nothing is locked for long.\n\n  Edited  migrations/014_currency.sql   +18\n  Edited  src/payments/store.ts         +6 -2\n\n  Next I would run:\n\n      make migrate\n\n  Allow this command?\n  > 1. Yes\n    2. Yes, and do not ask again\n    3. No\n' > "$dir/said4"
for i in 1 3 4; do "$t" send "%${q[$i]}" "clear; cat $dir/said$i 2>/dev/null; (exec -a $([ $i = 3 ] && echo codex || echo claude) sleep 900)" --enter; done; sleep 0.8
says "${q[1]}" claude UserPromptSubmit '"prompt":"Fix the rounding of coupons"'; says "${q[3]}" codex UserPromptSubmit '"prompt":"Retry webhooks"'; says "${q[4]}" claude UserPromptSubmit '"prompt":"Plan the migration"'; says "${q[4]}" claude PermissionRequest '"tool_name":"Bash","tool_input":{"command":"make migrate"}'
says "${q[3]}" codex Stop
k alt+1; k ctrl+shift+d; "$t" send %$(panes | tail -1) "clear; printf '\\033[32m✓\\033[0m 42 tests passed\\n\\033[33m!\\033[0m 1 skipped: gift cards\\n\\n'; ls" --enter; sleep 2.5; at $((W / 2)) $((H - 90))
shot main
# The numbers that show while Alt is held: those of all tabs, and with the setting those of a group's, or with Shift of the groups.
xdotool keydown alt; sleep 0.5; shot numbers; xdotool keyup alt; sleep 0.3; cp "$dir/conf/config.json" "$dir/kept"
sed -i 's/^{/{"tab_group_shortcuts": true, /' "$dir/conf/config.json"; sleep 2.3; xdotool keydown alt; sleep 0.5; shot numbers-group; xdotool keydown shift; sleep 0.5; shot numbers-groups; xdotool keyup shift keyup alt; cp "$dir/kept" "$dir/conf/config.json"; sleep 2.3
at 80 60; shot main-hover; at 80 60 3; shot menu; k Escape; at $((W / 2)) $((H - 90))
k ctrl+shift+p; shot search; w 'pane'; shot search-typed; k Escape; k ctrl+shift+p; w 'zzqx'; shot nothing; k Escape
k ctrl+comma; shot settings; w 'sidebar'; shot settings-typed; k Escape
k ctrl+shift+e; sleep 1; k Down; k Down; shot files; k ctrl+shift+g; sleep 1; k Down; shot changes; at $((W - 230)) 218 1; sleep 0.8; shot diff; k Escape; k ctrl+w; sleep 0.3
# The views of the panel are signs down its right edge.
at $((W - 21)) 26 1; sleep 0.8; shot info; at $((W - 200)) 148; shot info-over; k plus; sleep 0.5; k Return; sleep 0.4; w 3000; shot forward; k Escape; k Escape; at $((W - 21)) 170 1; sleep 2; shot github; at $((W - 21)) 98 1; sleep 0.6; w 'coupon'; sleep 1; shot find; k Escape
k ctrl+shift+e; sleep 0.4; find 'go to file'; w 'total.ts'; sleep 0.6; k Return; sleep 1; shot editor
find 'go to file'; w 'README'; sleep 0.6; k Return; sleep 1; shot markdown
find 'close all'; k Escape; k Escape; k ctrl+shift+e; sleep 0.3; k ctrl+shift+y; sleep 0.8; shot inbox; k ctrl+shift+y; k ctrl+alt+shift+y; sleep 0.8; shot board; k ctrl+alt+shift+y; k Escape
find 'theme'; shot themes; k Escape; find 'ssh machines'; shot machines; w 'add a'; k Return; sleep 0.4; shot form; k Escape; k Escape; xdotool keydown ctrl; k Tab; k Tab; shot switcher; xdotool keyup ctrl; sleep 0.4
# What goes wrong: a folder that isn't a repository, an entry no machine answers to, and a settings file with a mistake.
k alt+6; k ctrl+shift+g; sleep 1; shot no-repository; k ctrl+shift+g; k alt+1; find 'go to file'; w 'steps.ts'; sleep 0.6; k Return; sleep 0.8; echo changed >> "$a/src/checkout/steps.ts"; k space; k ctrl+s; sleep 0.8; shot changed-elsewhere; k Escape; k Escape; k ctrl+w; k Escape
cp "$dir/conf/config.json" "$dir/kept"; echo '{"theme_preset": dark' > "$dir/conf/config.json"; sleep 2.3; shot mistake; cp "$dir/kept" "$dir/conf/config.json"; sleep 2.3
k alt+2; sleep 0.5; k ctrl+shift+i; w 'Please also check the empty cart'; shot message; k ctrl+shift+i
printf '{"theme_preset": "%s"'"${MORE:-}"', "tab_bar_position": "top"}' "$theme" > "$dir/conf/config.json"; sleep 2.3; shot tabs-top
xdotool keydown alt; sleep 0.5; shot tabs-top-numbers; xdotool keyup alt; sleep 0.3
xdotool windowsize --sync "$id" $((720 * Z)) $((480 * Z)); sleep 1; shot small
echo "$(ls "$pics" | grep -c "^$theme-") pictures"; cat "$dir/win.log" "$dir/hook.log" | tail -5
