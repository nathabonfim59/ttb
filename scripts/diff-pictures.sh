#!/usr/bin/env bash
# The pictures of a diff whose sides are joined by ribbons, in the window and in a terminal, played by looks.sh in its
# made-up projects:
#   Z=2 SCENE=diff-pictures.sh CONF='"font_family": "JetBrains Mono", "ui_font_family": "Open Sans"' \
#     scripts/looks.sh bin/ttb PICTURES-FOLDER dark|light 2400x1280
[ -n "${pics:-}" ] || { echo "looks.sh plays this, see above"; exit 2; }
python3 -I - "$a/src/checkout/cart.ts" <<'P'
import subprocess, sys
was = '''import { Cart, Coupon, Line } from "./types"

// What one line of a cart costs, in cents.
export function lineTotal(line: Line): number {
  return line.price * line.count
}

export function subtotal(cart: Cart): number {
  let sum = 0
  for (const line of cart.lines) {
    sum += lineTotal(line)
  }
  return sum
}

// Kept for the old checkout page.
export function legacyTotal(cart: Cart): number {
  let sum = 0
  for (const line of cart.lines) {
    sum += line.price * line.count
  }
  return Math.round(sum)
}

export function discount(sum: number, coupon: Coupon): number {
  return Math.round(sum * coupon.percent / 100)
}

export function total(cart: Cart, coupons: Coupon[] = []): number {
  let sum = subtotal(cart)
  for (const coupon of coupons) {
    sum -= discount(sum, coupon)
  }
  return Math.max(sum, 0)
}

export function isEmpty(cart: Cart): boolean {
  return cart.lines.length === 0
}

export function count(cart: Cart): number {
  return cart.lines.reduce((n, line) => n + line.count, 0)
}
'''
open(sys.argv[1], "w").write(was)
subprocess.run(["git", "add", sys.argv[1]], check=True); subprocess.run(["git", "commit", "-qm", "Totals of a cart", "--", sys.argv[1]], check=True)
now = was.replace('''export function subtotal''', '''// Free from 50 euros on, and within the shop's own city.
export function shipping(cart: Cart, city: string): number {
  if (subtotal(cart) >= 5000) return 0
  if (city === SHOP_CITY) return 0
  return 490
}

export function subtotal''', 1)
i = now.index("// Kept for"); j = now.index("export function discount")
now = now[:i] + now[j:]
now = now.replace("coupon.percent / 100)", "coupon.percent / 100 + 0.5)").replace("  return Math.max(sum, 0)", "  // A coupon never makes a cart negative.\n  return Math.max(sum, 0) + shipping(cart, city)").replace("coupons: Coupon[] = []): number", "city: string, coupons: Coupon[] = []): number")
open(sys.argv[1], "w").write(now)
P
set_conf() { sed -i 's/^{/{"diff_view": "'"$1"'", "document_layout": "fill", /' "$dir/conf/config.json"; sleep 2.3; }
set_conf ribbons; find 'open all changes'; sleep 1; at $((W / 2)) $((H - 60)); k Home; shot ribbons-all
k Escape; git -C "$a" stash -q -- src/checkout/steps.ts src/checkout/total.ts; find 'open all changes'; sleep 1
# The change that came first, one that went, and lines that became others.
k n; shot ribbons-new; k n; shot ribbons-gone; k n; shot ribbons-changed; xdotool mousemove --window "$id" $((W * Z / 2)) $((H * Z / 2)); xdotool click --repeat 2 --delay 60 5; sleep 0.5; shot ribbons-scrolled
k Escape; sleep 0.4
# The same in a terminal: a ttb of its own in the first tab.
mkdir -m 700 "$dir/in"; cp "$dir/conf/config.json" "$dir/in/config.json"; sed -i 's/"window_opacity": 1.0/"tab_bar_position": "top"/' "$dir/in/config.json"
TTB_SOCKET="$dir/in/s.sock" TTB_CONFIG_DIR="$dir/in" "$t" new "$a" --name shop >/dev/null
"$t" send "%$(panes | head -1)" "clear; cd $a; env -u TTB_PANE -u TTB_WS COLORTERM=truecolor TTB_SOCKET=$dir/in/s.sock TTB_CONFIG_DIR=$dir/in $t attach shop" --enter; sleep 2.5
k ctrl+b; k space; w 'open all changes'; k Return; sleep 1; k n; shot ribbons-terminal; k n; shot ribbons-terminal-gone; k n; shot ribbons-terminal-changed
TTB_SOCKET="$dir/in/s.sock" "$t" server stop >/dev/null 2>&1
