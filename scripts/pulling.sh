#!/usr/bin/env bash
# Two clicks and a drag do the same in every field: words, and the first one stays in; three take all of it.
# Usage: scripts/pulling.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); fake=$(mktemp -d); mkdir "$fake/bin"
# The stand-ins for GitHub are those of hub.sh, so nothing leaves the computer.
. <(sed -n '/^cat > "$fake\/bin\/curl"/,/^chmod/p' "$here/hub.sh"); chmod +x "$fake/bin/"*
export PATH="$fake/bin:$PATH"; unset GH_TOKEN GITHUB_TOKEN
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
git init -q -b main .; git remote add origin https://github.com/them/thing; echo x > a.txt; mkdir "$dir/bin"; printf '#!/bin/bash\nstty raw -echo; echo ready; cat >/dev/null\n' > "$dir/bin/claude"; chmod +x "$dir/bin/claude"
a=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
m() { outer send $p $'\e[<'"$1;$2;$3${4:-}"; sleep 0.06; }
# Where a text is on the screen, the last one: x and y from 1.
find() { local at before; at=$(screen | grep -n -- "$1" | tail -1); y=${at%%:*}; before=${at#*:}; before=${before%"$1"*}; x=$((${#before} + 1)); }
# Clicks into the `two` of `one two three` so often, with the button left down, goes from there to `one`, and lets go.
pull() { find 'one two three'; for _ in $(seq 2 "$1"); do m 0 $((x + 5)) $y M; m 0 $((x + 5)) $y m; done; m 0 $((x + 5)) $y M; m 32 $((x + 4)) $y M; m 32 $((x + 1)) $y M; m 0 $((x + 1)) $y m; sleep 0.4; }
# The field is open and empty.
field() { key 'one two three'; sleep 0.2; pull 2; key X; sleep 0.3; check "$1" "$(screen)" "$2"; key --key C-u; key --key C-k; key 'one two three'; sleep 0.4; pull 3; key Y; sleep 0.3; check "$1, all of it" "$(screen | grep -c 'three')$(screen)" "0"; }
pre ' '; field "Search Everywhere" "X three"; key --key escape
pre ,; key --key C-u; field "a name in a box" "X three"; key --key escape
pre f; sleep 0.3; field "the search in files" "X three"; key --key escape; key --key escape
pre /; field "the find bar" "X▏ three"; key --key escape
pre A; sleep 0.5; key /; field "the search of the inbox" "X▏ three"; key --key escape; pre A; sleep 0.4
pre e; sleep 0.6; find a.txt; m 2 $((x + 1)) $y M; m 2 $((x + 1)) $y m; sleep 0.4; key 'rename' --enter; sleep 0.4; key --key C-u; key --key C-k; field "a name in the tree" "X three"; key --key escape; key --key escape
pre G; for _ in $(seq 25); do [[ "$(screen)" == *"#7 Broken thing"* ]] && break; sleep 0.2; done; key /; field "the search of GitHub" "X three"; key --key escape; key --key escape
git add a.txt; git -c user.name=t -c user.email=t@localhost commit -qm first; pre ' '; key 'commit history' --enter; sleep 1; key /; field "the search of all commits" "X three"; key --key C-u; key --key escape; key --key escape; sleep 0.3
inner send $a --key C-c; sleep 0.2; inner send $a "$dir/bin/claude" --enter; sleep 0.5; TTB_SOCKET="$dir/in/s.sock" TTB_PANE=${a#%} "$t" hook claude <<<'{"hook_event_name":"UserPromptSubmit","session_id":"q1"}'; sleep 0.5
pre M; field "a message to an agent" "X three"; key --key C-u
# More lines than show: a drag past the upper edge goes on, one line at a time.
outer send $p "$(printf '\e[200~'; seq -f 'line %g' 1 40 | tr '\n' '\r'; printf '\e[201~')"; sleep 0.5; find 'line 40'; s=$(screen); top=$(grep -n 'line [0-9]' <<<"$s" | head -1); first=${top##*line }; first=${first%% *}
m 0 $((x + 1)) $y M; m 32 $((x + 1)) $((y - 1)) M; check "a drag within a long message doesn't move it" "$(screen)" "line $first "
for _ in 1 2 3; do m 32 $((x + 1)) $((${top%%:*} - 1)) M; done; m 0 $((x + 1)) $((${top%%:*} - 1)) m; sleep 0.3; check "past its edge it does" "$(screen)" "line $((first - 2)) "
exit $bad
