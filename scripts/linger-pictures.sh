# Pictures of what is held over a tab until that one opens: a pane, a tab, and both with the tabs on top; and of what does
# the same without dragging. Usage: SCENE=scripts/linger-pictures.sh scripts/looks.sh bin/ttb PICTURES-FOLDER [dark|light]
for n in "$a" "$a" "$b" "$b"; do "$t" "$n" >/dev/null 2>&1; sleep 0.2; done
names=("Checkout steps" "Coupon rounding" "Dev server" "Webhook retries" "Database migration"); i=0; ids=($("$t" tab ls --json | grep -o '"id":[0-9]*' | cut -d: -f2 | head -5))
for tab in "${ids[@]}"; do "$t" tab rename "$tab" "${names[$i]}" >/dev/null 2>&1; i=$((i + 1)); done
p=($(panes)); "$t" split --v "%${p[0]}" >/dev/null; "$t" send "%${p[3]}" 'clear; git log --oneline' --enter; "$t" send "%${p[1]}" 'clear; ls' --enter; "$t" send "%${p[0]}" 'clear; git status -s' --enter; sleep 1.5; shot tabs
# The middle of the row of a tab, by its place in the list of a group below its heading and branch.
to() { xdotool mousemove --window "$id" $(($1 * Z)) $(($2 * Z)); sleep 0.1; }
linger() { at "$1" "$2"; sleep 0.6; xdotool mousedown 1; sleep 0.15; to $((($1 + $3) / 2)) $((($2 + $4) / 2)); to "$3" "$4"; to $(($3 + 6)) "$4"; sleep 1; shot "$5-before"; sleep 2.5; shot "$5"; to "$6" "$7"; sleep 0.4; shot "$5-over"; k Escape; sleep 0.5; shot "$5-back"; xdotool mouseup 1; sleep 0.4; }
at 90 84 1; sleep 0.5; at 780 20; sleep 0.6; shot grip-near; at 747 20; shot grip; xdotool mousedown 1; sleep 0.3; shot grip-pressed; xdotool mouseup 1; sleep 0.3
linger 747 20 90 252 pane-into-tab 420 400; at 90 116 1; linger 90 116 90 84 tab-into-split 1000 600
at 90 84 1; at 747 200 3; shot pane-menu; k Escape; at 90 116 3; shot tab-menu; k Escape; k ctrl+shift+p; w 'split'; shot commands; k Escape
find 'move tab into a split'; shot which-tab; k Escape
sed -i 's/^{/{"tab_bar_position": "top", /' "$dir/conf/config.json"; sleep 3; shot strip; linger 90 20 480 20 tab-on-top 300 400
