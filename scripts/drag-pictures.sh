# Pictures of what is dragged and where it would land: tabs, groups, panes, files and the tabs of files.
# Usage: SCENE=scripts/drag-pictures.sh scripts/looks.sh bin/ttb PICTURES-FOLDER [dark|light] [WIDTHxHEIGHT]
for n in "$a" "$a" "$b" "$b" "$dir/work"; do "$t" "$n" >/dev/null 2>&1; sleep 0.2; done
names=("Checkout steps" "Coupon rounding" "Dev server" "Webhook retries" "Database migration" "notes"); i=0; ids=($("$t" tab ls --json | grep -o '"id":[0-9]*' | cut -d: -f2 | head -6))
for tab in "${ids[@]}"; do "$t" tab rename "$tab" "${names[$i]}" >/dev/null 2>&1; i=$((i + 1)); done
"$t" group new Release --color green --tab "@${ids[1]}" >/dev/null; "$t" group new Later --color yellow --tab "@${ids[4]}" >/dev/null; "$t" tab group "@${ids[2]}" Release >/dev/null
says "$(panes | head -1)" claude UserPromptSubmit; sleep 1.5
# Holds what is at a place, goes to another one in steps and takes a picture there. Escape and letting go put it back.
pull() { at "$1" "$2"; sleep 0.6; xdotool mousedown 1; sleep 0.15; for s in 1 2 3 4 5 6; do xdotool mousemove --window "$id" $((($1 + ($3 - $1) * s / 6) * Z)) $((($2 + ($4 - $2) * s / 6) * Z)); sleep 0.05; done; sleep 0.4; shot "$5"; [ "${6:-}" = keep ] || { k Escape; shot "$5-back"; xdotool mouseup 1; sleep 0.4; }; }
pull 80 428 90 124 tab-into-group; pull 80 324 90 157 tab-onto-header; pull 70 116 90 500 tab-out-of-group; pull 60 116 90 76 tab-in-group
pull 40 21 90 226 group; pull 60 365 90 262 group-of-folder;
at 60 324 1; pull 70 500 1000 400 tab-to-panes
k ctrl+shift+e; sleep 1; at 1030 93 1; at 1030 145 1; sleep 0.8; shot tree
pull 1030 197 1040 145 file-into-folder; pull 1030 145 1040 197 file-to-the-top; pull 1030 145 600 400 file-to-a-pane
# Tabs of files, of which the one in front is held; panes; and tabs on top.
find 'go to file'; w 'types.ts'; sleep 0.6; k Return; sleep 0.6; find 'keep open'; find 'go to file'; w 'steps.ts'; sleep 0.6; k Return; sleep 0.8; pull 400 22 240 22 file-tab
find 'close all files'; sleep 0.5; at 60 324 1; "$t" split --v "%$(panes | head -1)" >/dev/null; sleep 1; at 568 20; sleep 0.6; shot panes
pull 568 20 90 124 pane-to-group; pull 568 20 740 650 pane-below
sed -i 's/^{/{"tab_bar_position": "top", /' "$dir/conf/config.json"; sleep 3; shot strip; pull 280 20 700 20 tab-on-top
