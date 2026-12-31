#!/usr/bin/env bash
# The pictures of the module about worktrees, played by looks.sh in its made-up projects:
#   Z=2 SCENE=tree-pictures.sh CONF='"module_worktrees": true, "font_family": "JetBrains Mono", "ui_font_family": "Open Sans"' \
#     scripts/looks.sh bin/ttb PICTURES-FOLDER dark|light 1960x1280
# With HINT=1 and without the module only the word about it.
[ -n "${pics:-}" ] || { echo "looks.sh plays this, see above"; exit 2; }
at_hour() { export GIT_AUTHOR_NAME=$1 GIT_COMMITTER_NAME=$1 GIT_AUTHOR_DATE="@$(($(date +%s) - $2 * 3600)) +0000"; export GIT_COMMITTER_DATE=$GIT_AUTHOR_DATE; }
made() { at_hour "$1" "$2"; mkdir -p "$(dirname "$4")"; for i in $(seq "${5:-6}"); do echo "// $3, $i" >> "$4"; done; git add "$4"; git commit -qm "$3"; }
trees="$dir/work/storefront/.ttb/worktrees"; mkdir -p "$trees"
cd "$a"; git add -A; at_hour Sam 90; git commit -qm "Split the checkout into steps"; git checkout -q main; git branch -q -D checkout-steps
printf '.env\n.ttb/\n' > .gitignore; git add .gitignore; at_hour Noor 80; git commit -qm "Keep local files out"
tree() { git -C "$a" worktree add -q -b "$1" "$trees/$1" main; cd "$trees/$1"; }
tree coupon-rounding; made Sam 60 "Round each coupon once" src/checkout/round.ts 12; made Sam 58 "Test the rounding" src/checkout/round.test.ts 21
cd "$a"; git merge -q --squash coupon-rounding >/dev/null; at_hour Sam 50; git commit -qm "Round coupons once per cart (#211)"
tree delivery-dates; made Kim 40 "Show delivery dates" src/product/dates.ts 18; cd "$a"; at_hour Kim 26; git merge -q --no-ff delivery-dates -m "Merge pull request #198 from acme/delivery-dates"
tree gift-cards; made Leo 20 "Gift cards as a way to pay" src/checkout/gift.ts 44; made Leo 9 "A gift card can pay a part" src/checkout/gift.ts 17; echo "// what is left" >> src/checkout/gift.ts; echo draft > docs/gift-texts.md
tree accents; made Noor 6 "Search ignores accents" src/search/fold.ts 31
tree old-banner; made Leo 100 "Banner for the summer sale" src/home/banner.ts 8
[ -z "${HINT:-}" ] || { tree more-one; tree more-two; }
cd "$a"; "$t" worktree rm old-banner >/dev/null 2>&1
for n in "$trees/gift-cards" "$trees/gift-cards" "$trees/gift-cards" "$trees/accents"; do "$t" tab new --cwd "$n" >/dev/null 2>&1; sleep 0.3; done
q=($(panes)); kinds=(sh claude claude codex claude)
for i in 1 2 3 4; do "$t" send "%${q[$i]}" "clear; (exec -a ${kinds[$i]} sleep 900)" --enter; done; sleep 1.2
says "${q[1]}" claude UserPromptSubmit '"prompt":"Let a gift card pay a part"'; says "${q[2]}" claude UserPromptSubmit '"prompt":"Write the texts"'; says "${q[2]}" claude PermissionRequest '"tool_name":"Bash","tool_input":{"command":"npm test"}'
says "${q[3]}" codex UserPromptSubmit '"prompt":"Review the form"'; says "${q[4]}" claude UserPromptSubmit '"prompt":"Fold accents"'; says "${q[4]}" claude Stop
k alt+1; sleep 1; "$t" send "%${q[0]}" 'clear; git log --oneline -6' --enter
if [ -n "${HINT:-}" ]; then k alt+5; sleep 6; shot worktrees-hint; exit; fi
find "right panel: worktrees"; sleep 6; at $((W / 3)) $((H / 2)); find "right panel: worktrees"; find "right panel: worktrees"; sleep 1; shot worktrees
k space; sleep 1; shot worktrees-open
k Return; sleep 2.5; shot worktrees-history
k a; sleep 2.5; shot worktrees-all
find "clean up worktrees"; sleep 0.6; shot worktrees-clean
k Return; sleep 3; shot worktrees-undo
find "right panel: changes"; sleep 1.5; shot worktrees-changes
