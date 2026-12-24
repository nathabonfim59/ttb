#!/usr/bin/env bash
# The pictures of the website, played by looks.sh in its made-up projects:
#   Z=2 SCENE=site-pictures.sh CONF='"font_family": "JetBrains Mono", "ui_font_family": "Open Sans"' \
#     scripts/looks.sh bin/ttb59 PICTURES-FOLDER dark|light 2400x1480
# and then, for each: convert dark-window.png -resize 1800x -quality 84 docs/assets/window-dark.webp
[ -n "${pics:-}" ] || { echo "looks.sh plays this, see above"; exit 2; }
cat > "$dir/plan" <<'T'
> Shops in Japan need prices in yen. Can the
  payments table take a currency?

  It can. Three files touch the table:

    migrations/013_refunds.sql
    src/payments/store.ts
    src/payments/report.ts

  The migration adds a column with a default and
  fills it in batches of 1000, so nothing is
  locked for long.

  Edited  migrations/014_currency.sql  +18
  Edited  src/payments/store.ts        +6 -2

  Next I would run

    make migrate

  Allow this command?
  > 1. Yes
    2. Yes, and do not ask again
    3. No
T
printf '%b\n' "$(cat <<'T'
\033[32m✓\033[0m cart/total.test.ts      \033[2m12 tests  38 ms\033[0m
\033[32m✓\033[0m cart/coupon.test.ts     \033[2m 9 tests  21 ms\033[0m
\033[32m✓\033[0m checkout/steps.test.ts  \033[2m14 tests  64 ms\033[0m
\033[33m!\033[0m checkout/gift.test.ts   \033[2m 1 skipped\033[0m

  Tests  \033[32m35 passed\033[0m, 1 skipped
   Time  1.84 s

T
)" > "$dir/tests"
printf '%b\n' "$(cat <<'T'
\033[36mapi\033[0m   ready on \033[4mhttp://localhost:3000\033[0m
\033[36mapi\033[0m   GET  /cart           \033[32m200\033[0m    8 ms
\033[36mapi\033[0m   POST /cart/coupon    \033[32m200\033[0m   14 ms
\033[35mjobs\033[0m  webhook 4121 sent
\033[36mapi\033[0m   GET  /cart           \033[32m200\033[0m    6 ms
\033[36mapi\033[0m   POST /checkout       \033[33m402\033[0m   31 ms
\033[35mjobs\033[0m  webhook 4122 sent, second try
\033[36mapi\033[0m   GET  /products       \033[32m200\033[0m   11 ms
T
)" > "$dir/log"
for n in "$a" "$a" "$b" "$b" "$dir/work"; do "$t" "$n" >/dev/null 2>&1; sleep 0.2; done
q=($(panes)); names=("Checkout steps" "Coupon rounding" "Dev server" "Webhook retries" "Currency column" "notes")
i=0; for tab in $("$t" tab ls --json | grep -o '"id":[0-9]*' | cut -d: -f2 | head -6); do "$t" tab rename "$tab" "${names[$i]}" >/dev/null 2>&1; i=$((i + 1)); done
for i in 1 3 4; do "$t" send "%${q[$i]}" "clear; $([ $i = 4 ] && echo "cat $dir/plan;") (exec -a $([ $i = 3 ] && echo codex || echo claude) sleep 900)" --enter; done; sleep 0.8
says "${q[1]}" claude UserPromptSubmit '"prompt":"Fix the rounding of coupons"'; says "${q[3]}" codex UserPromptSubmit '"prompt":"Retry webhooks"'; says "${q[4]}" claude UserPromptSubmit '"prompt":"Prices in yen"'; says "${q[4]}" claude PermissionRequest '"tool_name":"Bash","tool_input":{"command":"make migrate"}'
says "${q[3]}" codex Stop
printf 'export type Coupon = { percent: number }\nexport type Cart = { shipping?: number; lines: { price: number; count: number }[] }\n' > "$a/src/checkout/types.ts"
[ -z "${MANUAL:-}" ] || return 0
# The agent at the left, tests and a server at the right.
k alt+5; k ctrl+shift+d; r1=$(panes | tail -1); "$t" send "%$r1" "cd $a; clear; cat $dir/tests" --enter; k ctrl+alt+shift+d; r2=$(panes | tail -1)
"$t" send "%$r2" "clear; cat $dir/log; exec sleep 900" --enter; sleep 2.5; k ctrl+shift+bracketleft; sleep 0.4
shot window
k ctrl+shift+y; sleep 0.8; k ctrl+shift+p; k Escape; sleep 0.5; shot inbox; k ctrl+shift+y; sleep 0.4
k alt+1; "$t" send "%${q[0]}" "clear; git log --oneline; git status -s; cat $dir/tests" --enter; sleep 0.8; k ctrl+shift+e; sleep 1; find 'go to file'; w 'total.ts'; sleep 0.8; k Return; sleep 1.2; shot files
k ctrl+shift+g; sleep 1.5; shot changes; k Escape; k ctrl+w; k Escape; k ctrl+shift+g; sleep 0.4
k ctrl+shift+p; w 'pane'; shot search; k Escape
echo "$(ls "$pics" | grep -c "^$theme-") pictures"; cat "$dir/win.log" "$dir/hook.log" | tail -5
