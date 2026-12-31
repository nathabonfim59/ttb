#!/usr/bin/env bash
# The pictures of a forked agent session for the manual, played by looks.sh in its made-up projects. The agent is a stand-in
# that prints what one would show:
#   Z=2 SCENE=fork-pictures.sh CONF='"font_family": "JetBrains Mono", "ui_font_family": "Open Sans"' \
#     scripts/looks.sh bin/ttb PICTURES-FOLDER dark|light 1960x1280
[ -n "${pics:-}" ] || { echo "looks.sh plays this, see above"; exit 2; }
MANUAL=1 . "$here/site-pictures.sh"
cat > "$dir/known" <<'T'
> Shops in Japan need prices in
  yen. Can the payments table
  take a currency?

  It can. The migration adds a
  column with a default and fills
  it in batches of 1000.

T
{ cat "$dir/known"; printf '  Next I would run\n\n    make migrate\n\n  Allow this command?\n  > 1. Yes\n    2. No\n'; } > "$dir/first"
{ cat "$dir/known"; printf '> Can it be undone if a shop\n  complains?\n\n  Yes. 014_down.sql drops the\n  column, and no other table\n  refers to it. Orders keep their\n  amounts, which were in euros\n  before.\n\n> '; } > "$dir/second"
printf '#!/bin/bash\nclear; cat "%s/second"; exec -a claude sleep 900\n' "$dir" > "$fake/bin/claude"; chmod +x "$fake/bin/claude"
p="%${q[4]}"; "$t" send "$p" --key C-c; sleep 0.4; "$t" send "$p" "clear; cat $dir/first; (exec -a claude sleep 900)" --enter; sleep 1
says "${q[4]}" claude UserPromptSubmit '"prompt":"Prices in yen"'; says "${q[4]}" claude PermissionRequest '"tool_name":"Bash","tool_input":{"command":"make migrate"}'; k alt+5; sleep 1
at 100 285 3; at 190 500; at 194 503; sleep 0.4; shot fork-menu; k Escape
find 'fork agent session to the right'; sleep 2.5; shot fork
echo "$(ls "$pics" | grep -c "^$theme-") pictures"; cat "$dir/win.log" "$dir/hook.log" | tail -5
