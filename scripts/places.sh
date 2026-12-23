#!/usr/bin/env bash
# The switcher looking at one machine, the menu of new tabs and long names.
# The other machine is a stand-in ssh. Usage: scripts/places.sh bin/ttb59
set -uo pipefail
here=$(realpath "$(dirname "$0")"); real=$(realpath "$1"); fake=$(mktemp -d); chmod 700 "$fake"; mkdir -m 700 "$fake/bin" "$fake/far"
cat > "$fake/bin/ssh" <<S
#!/bin/bash
[ "\$1" = -G ] && exit 0
[ "\$1" = -S ] && exit 1
[ -e "$fake/off" ] && { echo "ssh: connect to host box port 22: No route to host" >&2; exit 255; }
case "\${@: -1}" in
  *bridge) TTB59_SOCKET="$fake/far/s.sock" exec "$real" server bridge;;
  *"ls --json") TTB59_SOCKET="$fake/far/s.sock" exec "$real" ls --json;;
  *) echo "a shell on box"; exec sleep 30;;
esac
S
printf '#!/bin/sh\nsleep 30\n' > "$fake/bin/claude"; cp "$fake/bin/claude" "$fake/bin/codex"; chmod +x "$fake/bin/"*; ln -s "$real" "$fake/bin/ttb59"; export PATH="$fake/bin:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; TTB59_SOCKET="$fake/far/s.sock" "$real" server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
hides() { check "$1" "$(grep -c -- "$3" <<<"$2")" 0; }
sw() { pre w; sleep 0.6; }
TTB59_SOCKET="$fake/far/s.sock" "$real" new "$fake" --name over-there >/dev/null
inner machine add box me@box.test >/dev/null; inner machine add other me@other.test >/dev/null
inner new "$dir" --name second >/dev/null; sleep 0.5
sw; s=$(screen); check "the machines are in a row" "$s" "This Computer ●"; check "one that nobody asked is empty" "$s" "box ○"; check "it opens on all" "$s" "New Workspace on box"
key --key right; s=$(screen); check "a step looks at this computer" "$s" "second"; hides "and only that" "$s" "New Workspace on box"; check "where a workspace can be made" "$s" "New Workspace  "
key --key right; s=$(screen); check "the next one isn't connected" "$s" "me@box.test"; hides "nothing of here is in its list" "$s" "second  "
key --key enter; sleep 1.5; s=$(screen); check "connecting shows what it has" "$s" "over-there"; check "its dot says so" "$s" "box ●"; hides "still only that one" "$s" "on other"
key --key backspace; s=$(screen); check "backspace goes back to all" "$s" "New Workspace on other"
key '@ot'; s=$(screen); check "a machine by its name" "$s" "me@other.test"; hides "nothing else then" "$s" "over-there"; key ' '; s=$(screen); check "a space looks at it" "$s" "Connect  "; hides "and takes the name away" "$s" "› @ot"
touch "$fake/off"; key --key enter; sleep 1.5; check "why it can't be reached" "$(screen)" "No route to host"; key --key escape; rm "$fake/off"
pre ' '; key 'workspace on machine' --enter; sleep 0.5; check "from the search" "$(screen)" "› @"; key 'this' --enter; sleep 0.5; s=$(screen); check "and picked there" "$s" "second"; hides "as if by its chip" "$s" "on box"; key --key escape
pre ' '; key 'new tab with' --enter; sleep 0.5; s=$(screen); check "what a new tab can be" "$s" "SSH: box"; check "shells" "$s" "Shell: bash"; hides "agents nobody used aren't named" "$s" "Agent: claude"
check "but one step away" "$s" "Other Agents…"; key 'other agents' --enter; sleep 0.6; check "in the search" "$(screen)" "Agent: codex"; key 'claude' --enter; sleep 0.8
pre ' '; key 'new tab with' --enter; sleep 0.5; check "one that was used is named" "$(screen)" "Agent: claude"; key --key escape; sleep 0.4
tab=$(inner tab ls --json | grep -o "\"id\":[0-9]*" | tail -1 | cut -d: -f2); inner tab rename "$tab" "the one with a very long name indeed" >/dev/null; sleep 0.8; s=$(screen); check "a long name keeps its end" "$s" "the one wi…ame indeed"
exit $bad
