# Pictures of every box that asks for something: questions, one line to type, and forms.
# Usage: SCENE=scripts/modal-pictures.sh scripts/looks.sh bin/ttb PICTURES-FOLDER [dark|light] [WIDTHxHEIGHT]
p1=$(panes | head -1); "$t" send %$p1 'clear; git log --oneline; git status -s' --enter; sleep 0.6
"$t" tab rename "$("$t" tab ls --json | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)" "Checkout steps" >/dev/null 2>&1
# One line to type.
find 'rename tab'; shot ask; k Escape
# Several fields.
find 'new worktree tab'; sleep 0.6; shot form-worktree; k Escape
# With more agents, and in a machine what fits beside each other and what is a list.
for n in claude codex opencode gemini; do printf '#!/bin/sh\n' > "$fake/bin/$n"; chmod +x "$fake/bin/$n"; done
find 'new worktree tab'; sleep 0.6; k Down; k Down; k Down; shot form-agents; k Right; k Right; shot form-agents-next; k Escape
find 'port forward'; sleep 0.6; k plus; sleep 0.5; k Return; sleep 0.4; shot form-port; k Escape; k Escape
find 'ssh machines'; w 'add a'; k Return; sleep 0.4; shot form-machine; k ctrl+o; for _ in 1 2 3 4 5 6 7 8; do k Down; done; shot form-machine-all; k space; shot form-list; k Down; k Return; shot form-listed; k Escape; k Escape
# Questions about files and changes.
find 'go to file'; w 'steps.ts'; sleep 0.6; k Return; sleep 1; find 'replace'; k Tab; k Tab; shot form-replace; k Escape
find 'go to line'; w 'abc'; k Return; shot ask-wrong; k Escape
find 'save as'; shot form-save-as; k Escape
k Escape; find 'close file'
k ctrl+shift+e; sleep 1; k Down; k Down; k m; w 'delete'; k Return; shot delete-file; k Escape; k Escape
find 'discard all'; shot discard-all; k Escape; k Escape; k ctrl+shift+e; sleep 0.3
# Questions about what runs.
"$t" send %$p1 'clear; (exec -a claude sleep 900)' --enter; sleep 0.8
find 'close tab'; shot close-busy; k Escape
find 'delete workspace'; shot delete-workspace; k Escape
find 'stop server'; shot stop-server; k Escape
find 'restart server'; shot restart-server; k Escape
find 'go to file'; w 'steps.ts'; sleep 0.6; k Return; sleep 1; w '// more '; find 'close file'; shot unsaved; k Escape
xdotool windowsize --sync "$id" $((640 * Z)) $((420 * Z)); sleep 1; find 'close tab'; shot small-close; k Escape; find 'ssh machines'; w 'add a'; k Return; sleep 0.4; shot small-form; k Escape
echo "$(ls "$pics" | grep -c "^$theme-") pictures"; tail -5 "$dir/win.log"
