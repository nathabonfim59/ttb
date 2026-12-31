#!/usr/bin/env bash
# The pictures of the history of a project and of a file that an agent made, for the home page and the manual, played by
# looks.sh in its made-up projects. Needs a Chrome too, which makes the screenshot that is looked at:
#   Z=2 SCENE=work-pictures.sh CONF='"font_family": "JetBrains Mono", "ui_font_family": "Open Sans"' \
#     scripts/looks.sh bin/ttb PICTURES-FOLDER dark|light 2400x1480
# The manual has them at 1960x1280.
[ -n "${pics:-}" ] || { echo "looks.sh plays this, see above"; exit 2; }
MANUAL=1 . "$here/site-pictures.sh"
# Three weeks of four people, made in a clone, so that the files of the project stay as they are.
at_hour() { export GIT_AUTHOR_NAME=$1 GIT_COMMITTER_NAME=$1 GIT_AUTHOR_EMAIL="${1,,}@example.com" GIT_COMMITTER_EMAIL="${1,,}@example.com" GIT_AUTHOR_DATE="@$(($(date +%s) - $2 * 3600)) +0000"; export GIT_COMMITTER_DATE=$GIT_AUTHOR_DATE; }
made() { at_hour "$1" "$2"; mkdir -p "$(dirname "$4")"; for i in $(seq "${5:-6}"); do echo "// $3, $i" >> "$4"; done; git add "$4"; git commit -qm "$3" ${6:+-m "$6"}; }
joins() { at_hour "$1" "$2"; git merge -q --no-ff "$3" -m "Merge branch '$3'"; }
(
    cd "$a"; at_hour Noor 500; one=$(git commit-tree "main~1^{tree}" -m "Coupons can be combined"); at_hour Kim 470; two=$(git commit-tree "main^{tree}" -p "$one" -m "Describe delivery times")
    git clone -q "$a" "$dir/clone"; cd "$dir/clone"; git checkout -q -B main "$two"
    made Leo 420 "Keep carts for 30 days" src/cart/keep.ts 22
    git checkout -qb search; made Kim 400 "Search ignores accents" src/search/fold.ts 31; made Kim 380 "Rank exact matches first" src/search/rank.ts 14
    git checkout -q main; made Noor 390 "Prices come with their currency" src/cart/price.ts 9; joins Kim 340 search
    git tag v2.3.0
    git checkout -qb gift-cards; made Sam 300 "Gift cards as a way to pay" src/checkout/gift.ts 44; made Sam 270 "A gift card can pay a part" src/checkout/gift.ts 17
    git checkout -q main; made Leo 280 "Load pictures when they come into view" src/product/picture.ts 12
    git checkout -qb retry-payments; made Noor 250 "Try a payment again after a timeout" src/checkout/retry.ts 26
    git checkout -q gift-cards; made Sam 200 "Show what is left on a gift card" src/checkout/gift.ts 11
    git checkout -q main; joins Noor 190 retry-payments; joins Sam 150 gift-cards; git tag v2.4.0
    git checkout -qb old-banner; made Leo 140 "Banner for the summer sale" src/home/banner.ts 8; made Leo 139 "Banner closes for good" src/home/banner.ts 5
    git checkout -q main; git merge -q --squash old-banner >/dev/null; at_hour Leo 120; git commit -qm "Summer sale banner (#198)"
    git checkout -q -B checkout-steps; made Sam 96 "Split the checkout into steps" src/checkout/address.ts 38
    git checkout -qb wishlist main; made Kim 80 "A list of wishes per customer" src/wishes/list.ts 29
    git checkout -q main; made Noor 72 "Say why a card was refused" src/checkout/refused.ts 13
    git checkout -q checkout-steps; made Sam 50 "Remember the last delivery address" src/checkout/address.ts 19 "The form starts with the address of the last order, unless that was a gift. It is kept for 30 days, as the cart is."; joins Sam 30 main
    git checkout -q wishlist; made Kim 26 "Share a wish list by link" src/wishes/share.ts 21
    git checkout -q main; made Leo 20 "Focus goes back to the card form" src/checkout/focus.ts 7
    git checkout -q checkout-steps; made Sam 5 "The steps can be reached by keyboard" src/checkout/keys.ts 24 "Tab goes through the steps, Enter opens one. A step that isn't filled in yet says what is missing."
    cd "$a"; git fetch -q "$dir/clone" '+refs/tags/*:refs/tags/*' +main:main +wishlist:wishlist +old-banner:old-banner +checkout-steps:new
    git update-ref refs/remotes/origin/main main; git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main; git update-ref refs/remotes/origin/checkout-steps new~1
    git reset -q new; git branch -qD new; git ls-files -d -z | xargs -0 git checkout -q --; git config branch.checkout-steps.remote origin; git config branch.checkout-steps.merge refs/heads/checkout-steps
) || echo "FAIL the made-up history"
sed -i 's/^{/{"document_layout": "fill", /' "$dir/conf/config.json"; sleep 2.3
k alt+1; sleep 1; find 'commit history'; sleep 3; k Down; k Down; k Down; k Down; sleep 1; shot commits; k Escape; k Escape; k Escape; sleep 0.4
sed -i 's/"document_layout": "fill", //' "$dir/conf/config.json"; sleep 2.3
# A page the agent has built, as a browser took it, and what the agent says about it.
mkdir -p "$a/shots"; echo shots >> "$a/.git/info/exclude"
cat > "$dir/page.html" <<'T'
<!DOCTYPE html><meta charset="utf-8"><style>
body{margin:0;font:17px/1.5 "Open Sans",sans-serif;color:#26303a;background:#f4f1ea}header{display:flex;justify-content:space-between;padding:22px 48px;background:#fff;font-weight:600}
main{display:grid;grid-template-columns:1fr 330px;gap:36px;padding:36px 48px}ol{display:flex;gap:12px;list-style:none;padding:0;margin:0 0 26px}li{flex:1;border-top:4px solid #cfd6d2;padding-top:8px;color:#75807b}li.on{border-color:#23705a;color:#23705a;font-weight:600}
h1{font-size:34px;margin:0 0 18px}label{display:block;margin:0 0 16px;font-size:14px;color:#5d6964}label b{display:block;margin-top:4px;padding:11px 14px;border:1px solid #c9d0cc;border-radius:8px;background:#fff;color:#26303a;font-size:17px;font-weight:400}
.go{display:inline-block;margin-top:8px;padding:13px 28px;border-radius:8px;background:#23705a;color:#fff;font-weight:600}aside{background:#fff;border-radius:14px;padding:24px;align-self:start}aside p{display:flex;justify-content:space-between;margin:0 0 12px}aside .sum{border-top:1px solid #dfe4e1;padding-top:12px;font-weight:700}
</style><header><span>Storefront</span><span>Cart 3</span></header><main><section><ol><li class="on">1 Address</li><li>2 Delivery</li><li>3 Payment</li></ol><h1>Where should it go?</h1><label>Name<b>Kim Example</b></label><label>Street and number<b>12 Harbour Road</b></label><label>City<b>Lisbon</b></label><span class="go">Go on to delivery</span></section>
<aside><p><span>Desk lamp</span><span>€49.00</span></p><p><span>Notebook, 2</span><span>€17.80</span></p><p><span>Coupon</span><span>−€6.68</span></p><p class="sum"><span>Total</span><span>€60.12</span></p></aside></main>
T
google-chrome --headless --no-sandbox --hide-scrollbars --window-size=1100,720 --user-data-dir="$dir/chrome" --screenshot="$a/shots/checkout.png" "file://$dir/page.html" >/dev/null 2>&1; [ -s "$a/shots/checkout.png" ] || echo "FAIL no screenshot"
cat > "$dir/done" <<'T'
> Build the first step of the
  checkout and show me how it
  looks.

  The address has a step of its
  own now. I opened the page and
  took a picture of it:

  shots/checkout.png

  Name, street and city are
  filled in from the last order.
T
"$t" tab rename "$("$t" tab ls --json | grep -o '"id":[0-9]*' | cut -d: -f2 | sed -n 2p)" "Checkout page" >/dev/null 2>&1; p="%${q[1]}"; "$t" send "$p" --key C-c; sleep 0.4; "$t" send "$p" "clear; cat $dir/done; (exec -a claude sleep 900)" --enter; k alt+2; sleep 1
# The path is in the ninth row of the terminal.
xdotool mousemove --window "$id" $((${PX:-290} * Z)) $((${PY:-172} * Z)); sleep 0.6; xdotool keydown ctrl; sleep 0.5; xdotool mousemove_relative 2 0; sleep 0.6; xdotool click 1; sleep 0.5; xdotool keyup ctrl; sleep 1.5; shot made
echo "$(ls "$pics" | grep -c "^$theme-") pictures"; cat "$dir/win.log" "$dir/hook.log" | tail -5
