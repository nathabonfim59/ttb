#!/usr/bin/env bash
# Several tabs picked with Ctrl and Shift: moved and closed together, with one question about their
# worktrees; and what programs hear about the theme. Usage: scripts/several.sh bin/ttb59
set -uo pipefail
here=$(realpath "$(dirname "$0")"); . "$here/inside.sh"
git init -q -b main .; git commit -qm one --allow-empty
i=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
ws=$(inner ls --json | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
count() { inner tab ls --json | grep -o '"panes":' | wc -l; }
line() { screen | grep -n -m1 -- "$1" | cut -d: -f1; }
click() { key "$(printf '\e[<%d;5;%dM\e[<%d;5;%dm' "$1" "$2" "$1" "$2")"; sleep 0.4; }
for n in one two three four; do inner tab new --ws "$ws" --cwd "$dir/repo" >/dev/null; inner tab rename "$(inner tab ls --json | grep -o '"id":[0-9]*,' | grep -o '[0-9]*' | sort -n | tail -1)" "tab-$n" >/dev/null; done; sleep 0.8
s=$(screen); for n in one two three four; do [ -n "$(line "tab-$n")" ] || { echo "FAIL tab-$n isn't listed"; echo "$s"; exit 1; }; done
click 0 "$(line tab-one)"; click 16 "$(line tab-three)"; click 2 "$(line tab-three)"
check "ctrl and a click picks another" "$(screen)" "2 tabs"
key 'move'; key --key enter; sleep 0.3; key 'new group'; key --key enter; key 'Both'; key --key enter; sleep 0.8
check "both go into a new group" "$(inner tab ls --json | grep -o '"group":{"id":[0-9]*' | sort | uniq -c | sort -n | tail -1 | awk '{print $1}')" 2
click 0 "$(line tab-two)"; click 4 "$(line tab-four)"; click 2 "$(line tab-four)"; check "shift and a click takes all between" "$(screen)" "2 tabs"
was=$(count); key close; key --key enter; sleep 0.8; s=$(screen); [[ "$s" == *"Close anyway"* ]] && { key --key down; key --key enter; sleep 0.8; }
check "they close together" "$((was - $(count)))" 2; check "the others stay" "$(screen)" "tab-three"
# Two worktrees, one with changes: one question for both.
inner worktree new --repo "$dir/repo" --branch wa --ws "$ws" >/dev/null; inner worktree new --repo "$dir/repo" --branch wb --ws "$ws" >/dev/null; sleep 1.2
trees() { git worktree list | tail -n +2 | wc -l; }
check "two worktrees" "$(trees)" 2; echo x > "$(git worktree list --porcelain | grep '^worktree' | tail -1 | cut -d' ' -f2-)/new.txt"
click 0 "$(line wa)"; click 16 "$(line wb)"; click 2 "$(line wb)"; key close; key --key enter; sleep 1; s=$(screen); [[ "$s" == *"Close anyway"* ]] && { key --key down; key --key enter; sleep 1; }
s=$(screen); check "one question names both" "$s" "Remove the worktrees"; check "and marks the one with changes" "$(echo "$s" | grep -c 'have changes')" 1
key 'without'; key --key enter; sleep 1.5; check "only the clean one goes" "$(trees)" 1
# A worktree that another pane is still in isn't offered, also when that pane isn't the one in front.
inner worktree new --repo "$dir/repo" --branch wc --ws "$ws" >/dev/null; sleep 1; tree=$(git worktree list | grep '\[wc\]' | cut -d' ' -f1); [ -d "$tree" ] || { echo "FAIL no folder for wc"; bad=1; }
c=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
inner split "$i" --h >/dev/null; h=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); inner send "$h" "cd $tree" --enter; sleep 0.6; rows() { screen | grep -n "wc  " | cut -d: -f1; }; click 0 "$(rows | head -1)"; key --key C-b; key --key left; sleep 0.8
click 0 "$(rows | tail -1)"; key --key C-b; key ' '; key 'close tab'; key --key enter; sleep 1; s=$(screen); [[ "$s" == *"Close anyway"* ]] && { key --key down; key --key enter; sleep 1; s=$(screen); }
check "a worktree somebody is still in isn't offered" "$(echo "$s" | grep -c 'Remove the worktree')" 0; check "though its tab closed" "$(inner pane ls --json | grep -c "\"pane\":${c#%},")" 0
# Enter alone never ends what runs.
click 0 "$(line tab-three)"; r=$(count); key 'sleep 60' --enter; sleep 0.5
key --key C-b; key ' '; key 'close tab'; key --key enter; sleep 0.5; check "closing what runs asks" "$(screen)" "Keep it open"; key --key enter; sleep 0.5; check "and enter keeps it" "$(count)" "$r"; key --key C-c
# A split of a tab with a picked shell or another machine has the same in it.
mkdir "$dir/bin"; printf '#!/bin/sh\necho far-away; exec sleep 30\n' > "$dir/bin/ssh"; chmod +x "$dir/bin/ssh"
inner tab new --ws "$ws" -- "$dir/bin/ssh" me@far >/dev/null; sleep 0.8; k=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); inner split "$k" --h >/dev/null; sleep 0.8
m=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); check "a split goes to the same machine" "$([ "$m" != "$k" ] && inner capture "$m")" far-away
# The theme.
cat > "$dir/ask.py" <<'P'
import os, sys, termios, tty, select, time
f = os.open("/dev/tty", os.O_RDWR); old = termios.tcgetattr(f); tty.setraw(f)
os.write(f, b"\x1b[?2031h\x1b[?996n\x1b]11;?\x07"); got = b""; end = time.time() + float(sys.argv[1])
while time.time() < end:
    if select.select([f], [], [], 0.1)[0]: got += os.read(f, 1000)
os.write(f, b"\x1b[?2031l"); termios.tcsetattr(f, termios.TCSANOW, old); print(repr(got))
P
click 0 "$(line tab-three)"; j=$i
inner send $j "clear; python3 -I $dir/ask.py 4" --enter; sleep 1
echo '{"theme_preset": "light"}' > "$dir/conf/config.json"; sleep 4.5; s=$(inner capture $j)
check "a program hears that the theme is dark" "$s" '[?997;1n'
check "and, when it changes, that it is light" "$s" '[?997;2n'
inner send $j "clear; python3 -I $dir/ask.py 0.6" --enter; sleep 1.4
check "the background it asks for is the theme's" "$(inner capture $j | grep -o 'rgb:[0-9a-f]\{2\}' | head -1 | cut -c5 | tr 'c-f' L)" L
exit $bad
