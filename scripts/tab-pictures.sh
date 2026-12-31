#!/usr/bin/env bash
# The pictures of tabs and panes for the manual, played by looks.sh in its made-up projects:
#   Z=2 SCENE=tab-pictures.sh CONF='"font_family": "JetBrains Mono", "ui_font_family": "Open Sans"' \
#     scripts/looks.sh bin/ttb PICTURES-FOLDER dark|light 1960x1280
[ -n "${pics:-}" ] || { echo "looks.sh plays this, see above"; exit 2; }
MANUAL=1 . "$here/site-pictures.sh"
to() { xdotool mousemove --window "$id" $(($1 * Z)) $(($2 * Z)); sleep 0.12; }
"$t" send "%${q[2]}" "clear; cat $dir/log; exec sleep 900" --enter
# One tab with three panes, whose lines have to fit.
sed -E 's/  +[0-9]+ ms//' "$dir/tests" > "$dir/tests-short"
k alt+1; "$t" send "%${q[0]}" 'clear; git log --oneline --no-decorate; git status -s' --enter
k ctrl+shift+d; r=$(panes | tail -1); "$t" send "%$r" "cd $a; clear; cat $dir/tests-short" --enter
k ctrl+alt+shift+d; r=$(panes | tail -1); "$t" send "%$r" "clear; cat $dir/log; exec sleep 900" --enter; sleep 2; shot split
# The lower one is pulled by Alt to below the first.
to 800 450; xdotool keydown alt; sleep 0.2; xdotool mousedown 1; sleep 0.2; to 700 470; to 560 500; to 430 530; to 420 535; sleep 0.6; shot drag-pane; k Escape; xdotool mouseup 1; xdotool keyup alt; sleep 0.5
# A tab is held over another one until that opens, and then goes to its right side.
k alt+2; at 90 118; sleep 0.4; xdotool mousedown 1; sleep 0.2; to 90 134; to 90 150; to 96 150; sleep 3.6; to 400 220; to 700 300; to 850 320; sleep 0.6; shot drag-tab; k Escape; xdotool mouseup 1; sleep 0.5
# The numbers while Alt is held, and with the setting on those of the groups with Shift.
k alt+2; xdotool keydown alt; sleep 0.5; shot numbers; xdotool keyup alt; sleep 0.3; cp "$dir/conf/config.json" "$dir/kept"; sed -i 's/^{/{"tab_group_shortcuts": true, /' "$dir/conf/config.json"; sleep 2.3
xdotool keydown alt; xdotool keydown shift; sleep 0.5; shot numbers-groups; xdotool keyup shift keyup alt; cp "$dir/kept" "$dir/conf/config.json"; sleep 2.3
for n in website writing; do "$t" new "$dir/work" --name $n >/dev/null; done
k alt+1; "$t" machine rm build >/dev/null; k ctrl+shift+o; sleep 1.2; shot workspaces; k Escape
echo "$(ls "$pics" | grep -c "^$theme-") pictures"; cat "$dir/win.log" "$dir/hook.log" | tail -5
