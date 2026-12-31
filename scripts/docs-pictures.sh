#!/usr/bin/env bash
# The pictures of the manual, played by looks.sh in its made-up projects:
#   Z=2 SCENE=docs-pictures.sh CONF='"font_family": "JetBrains Mono", "ui_font_family": "Open Sans"' \
#     scripts/looks.sh bin/ttb PICTURES-FOLDER dark|light 1960x1280
# agent-picture comes from SCENE=shown-pictures.sh, started the same way.
[ -n "${pics:-}" ] || { echo "looks.sh plays this, see above"; exit 2; }
sleep 1; shot first
MANUAL=1 . "$here/site-pictures.sh"
k alt+1; "$t" send "%${q[0]}" "clear; git log --oneline; git status -s; cat $dir/tests" --enter; sleep 2; at $((W / 2)) $((H - 70))
shot tabs; at 80 86 3; shot menu; k Escape; at $((W / 2)) $((H - 70))
k ctrl+shift+p; w 'pane'; shot search; k Escape
find 'keyboard shortcuts'; sleep 0.4; shot keys; k Escape; k Escape
# With the same agents wherever this runs.
for n in claude codex opencode gemini; do printf '#!/bin/sh\n' > "$fake/bin/$n"; chmod +x "$fake/bin/$n"; done
find 'new worktree tab'; sleep 0.8; shot worktree; k Escape; k Escape
for n in claude codex opencode gemini; do rm "$fake/bin/$n"; done
k ctrl+shift+g; sleep 1.5; shot changes
at $((W - 21)) 26 1; sleep 1; shot info; at $((W - 21)) 170 1; sleep 2; shot github; at $((W - 200)) 125 1; sleep 1.5; shot issue; at $((W / 2)) $((H - 90)) 1; k Escape; k Escape; at $((W - 21)) 62 1; sleep 0.8; k ctrl+shift+e; sleep 0.4
# At the prompt, in a tab whose history has what a person ran.
printf 'HISTCONTROL=ignorespace\n' >> "$dir/work/.bashrc"; printf 'npm run dev\ngit switch -c checkout-steps\nnpm test -- checkout\ngit push -u origin checkout-steps\nssh devbox\n' > "$dir/work/.bash_history"
"$t" "$a" >/dev/null 2>&1; sleep 1.2; p=%$(panes | tail -1); "$t" tab rename "$("$t" tab ls --json | grep -o '"id":[0-9]*' | cut -d: -f2 | tail -1)" "Prompt" >/dev/null 2>&1; find 'prompt'; sleep 0.4
for c in 'git log --oneline' 'git status -s' 'make lint'; do "$t" send "$p" "$c" --enter; sleep 0.6; done
w 'git s'; sleep 0.5; shot suggest; k ctrl+u; w 'git ch'; k Tab; sleep 1; shot complete; k Escape; k ctrl+u; sleep 0.3; k ctrl+r; sleep 0.8; shot history; k Escape; k ctrl+u; sleep 0.3; k alt+1
sleep 0.5; k ctrl+shift+f; w 'pass'; shot find; k Escape
k ctrl+comma; shot settings; w 'font'; shot settings-typed; k Escape; k Escape; find 'theme'; shot themes; k Escape
k ctrl+shift+y; sleep 0.8; shot inbox; k ctrl+shift+y; k ctrl+alt+shift+y; sleep 0.8; shot board; k ctrl+alt+shift+y; k Escape
k alt+2; sleep 0.5; k ctrl+shift+i; w 'Please also check the empty cart, see @tot'; sleep 0.8; shot message; k Escape; k Escape
"$t" machine add devbox sam@devbox.example >/dev/null; "$t" machine add shop-server deploy@shop.example >/dev/null
k alt+1; find 'ssh machines'; shot machines; k Return; sleep 0.5; k Down; k Down; k Return; sleep 0.6; shot form; k Escape; k Escape; k Escape
cp "$here/farcopy.py" "$dir/work/devbox"
cat > "$dir/work/far" <<'T'
cd; clear; printf '\e[32msam@devbox\e[0m:\e[34m~/api\e[0m$ '
exec -a ssh python3 devbox 'npm run migrate\nnpm test' 6
T
k alt+1; sleep 0.4; # Escape twice asks bash for completions.
"$t" send "%${q[0]}" --key C-c; sleep 0.3; "$t" send "%${q[0]}" "bash ~/far" --enter; sleep 2; shot asking; sleep 21 # the notice goes by itself
k alt+1; sleep 0.4; find 'go to file'; w 'total.ts'; sleep 0.8; k Return; sleep 1.2; k Down; k Down; k Down; shot editor
# The same place with a Neovim, where one is installed.
if command -v nvim >/dev/null; then
    k Escape; k ctrl+w; k Escape; mkdir -p "$dir/work/.config/nvim"
    printf 'vim.o.number = true\nvim.o.relativenumber = true\nvim.o.cursorline = true\nvim.o.signcolumn = "yes"\n' > "$dir/work/.config/nvim/init.lua"
    sed -i 's/^{/{"editor_neovim": true, /' "$dir/conf/config.json"; sleep 2.3
    find 'go to file'; w 'total.ts'; sleep 0.8; k Return; sleep 2.5; w ':vsplit src/checkout/types.ts'; k Return; sleep 0.6; k ctrl+w; w 'l'; w '3GVjj'; sleep 0.8; shot neovim; k Escape
    sed -i 's/"editor_neovim": true, //' "$dir/conf/config.json"
fi
# The page for the phone, in a browser as wide as one; node has to find puppeteer-core.
port=$((20000 + $$ % 20000)); mkfifo "$dir/keys"; sleep 60 > "$dir/keys" & held=$!
"$t" phone --port $port < "$dir/keys" > "$dir/said" 2>&1 & phone=$!
trap 'kill $phone $held 2>/dev/null; "$t" server stop >/dev/null 2>&1; kill $win $wm $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
for _ in $(seq 40); do grep -q '^Code' "$dir/said" && break; sleep 0.1; done
timeout 60 node "$here/docs-phone.js" "http://127.0.0.1:$port/$(grep -oE '#[A-Z0-9]{8}' "$dir/said" | tail -1)" "$pics" "$theme"
echo "$(ls "$pics" | grep -c "^$theme-") pictures"; cat "$dir/win.log" "$dir/hook.log" | tail -5
