#!/usr/bin/env bash
# The server becomes another version of itself while everything in its panes goes on.
# Usage: scripts/renew.sh bin/ttb59
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
mkdir "$dir/new"; cp "$t" "$dir/new/ttb59"; new() { TTB59_SOCKET=$dir/in/s.sock "$dir/new/ttb59" "$@"; }
pid() { inner server status --json | grep -o '"pid":[0-9]*' | cut -d: -f2; }
last() { inner pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2; }
new server status >/dev/null 2>&1 || { echo "FAIL the inner server isn't at $dir/in/s.sock"; ls "$dir/in"; exit 1; }
i=%$(last); ws=$(inner ls --json | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
inner tab rename "$(inner tab ls --json | grep -o '"id":[0-9]*,' | head -1 | grep -o '[0-9]*')" kept-name >/dev/null
# One that prints all the time, one that has the whole screen, one that doesn't read, one that failed.
cat > "$dir/count" <<'C'
echo "pid=$$"; for n in $(seq 1 400); do echo "n$n."; sleep 0.01; done; echo counted
C
inner split "$i" --h --cwd "$dir" >/dev/null; c=%$(last); sleep 0.5
printf 'printf "under-it\\n\\n"; printf "\\033[?1049h\\033[2J\\033[5;9Hin-the-middle"; read -r x; printf "\\033[?1049l"; echo "left-with-$x"\n' > "$dir/full"
inner tab new --ws "$ws" --cwd "$dir" >/dev/null; f=%$(last); sleep 0.5; inner send "$f" 'clear; bash full' --enter
inner tab new --ws "$ws" --cwd "$dir" >/dev/null; q=%$(last); sleep 0.5; inner send "$q" 'sleep 4' --enter; sleep 0.3; inner send "$q" 'echo typed-$((20+3))' --enter
inner tab new --ws "$ws" --cwd "$dir" >/dev/null; x=%$(last); sleep 0.5; inner send "$x" '(exit 7)' --enter; sleep 0.5
before=$(inner tab ls --json); srv=$(pid); inner send "$c" 'bash count' --enter; sleep 1
new server restart; check "it restarts" "code $?" "code 0"
check "the process is the same" "$(pid)" "$srv"; check "but runs the other file" "$(if [ -d /proc ]; then readlink "/proc/$srv/exe"; else ps -o command= -p "$srv"; fi)" "$dir/new/ttb59"
check "the window is still there" "$(screen)" kept-name; check "the tabs are as they were" "$(inner tab ls --json | sed 's/"attached":[a-z]*//')" "$(echo "$before" | sed 's/"attached":[a-z]*//')"
key 'echo from-the-$((40+2))' --enter; sleep 0.5; check "and takes keys" "$(screen)" from-the-42
new server restart; for _ in $(seq 60); do out=$(inner capture "$c" --scrollback); [[ "$out" == *counted* ]] && break; sleep 0.5; done; sleep 1
check "what prints goes on through two of them" "$out" counted; check "without losing a line" "$(echo "$out" | grep -o 'n[0-9]*\.' | awk '{ if ($0 != "n" NR ".") { print "wrong at " NR ": " $0; exit } } END { print NR }')" 400
check "a full screen stays" "$(inner capture "$f")" in-the-middle; check "without what is under it" "$(inner capture "$f" | grep -c under-it)" 0
inner send "$f" well --enter; sleep 0.5; s=$(inner capture "$f"); check "it ends on the screen from before" "$(echo "$s" | grep -A2 under-it)" $'under-it\n\nleft-with-well'
check "what was typed ahead arrives" "$(inner capture "$q")" typed-23
echo "exit 5" > "$dir/five"; check "its children end as its own" "$(inner exec "$x" --timeout 9 -- bash five; echo "code $?")" "code 5"
inner send "$x" exit --enter; sleep 1; check "a shell that ends is noticed" "$(inner pane ls --json | grep -c "\"pane\":${x#%},")" 0; check "and leaves no zombie" "$(ps -A -o ppid=,stat= | awk -v s="$srv" '$1 == s && $2 ~ /Z/' | grep -c .)" 0
# What can't work changes nothing.
ask() { { echo "{\"id\":1,\"method\":\"renew\",\"params\":$1}"; sleep 1.5; } | timeout 4 "$t" server bridge 2>&1 | head -1; }
echo "not a program" > "$dir/nothing"; chmod +x "$dir/nothing"; export TTB59_SOCKET=$dir/in/s.sock
check "a file that doesn't run is refused" "$(ask "{\"program\":\"$dir/nothing\",\"reads\":[1]}")" "goes on as it is"; chmod +x "$dir/five"; check "nor another program" "$(ask "{\"program\":\"$dir/five\",\"reads\":[1]}")" "goes on as it is"; check "one that isn't there" "$(ask "{\"program\":\"$dir/none\",\"reads\":[1]}")" "there is no"
check "one that can't read what is left for it" "$(ask "{\"program\":\"$dir/new/ttb59\",\"reads\":[99]}")" "can't take over"; check "and all goes on" "$(pid; inner capture "$i")" "$srv"
check "nothing is left lying around" "$(find "$dir/in" -name 'hand*' | wc -l)" 0; check "its log tells" "$(inner server logs)" "took over"
inner server stop; sleep 0.5; check "it still stops" "$(inner server status 2>&1)" "no server is running"
exit "$bad"
