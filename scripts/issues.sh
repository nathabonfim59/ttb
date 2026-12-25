#!/usr/bin/env bash
# Searching the GitHub tab, its menu, trying again, comments, and handing an issue to an agent. The stand-ins
# are those of hub.sh, so nothing leaves the computer. Usage: scripts/issues.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); fake=$(mktemp -d); mkdir "$fake/bin"
. <(sed -n '/^cat > "$fake\/bin\/curl"/,/^chmod/p' "$here/hub.sh"); chmod +x "$fake/bin/"*
export PATH="$fake/bin:$PATH"; unset GH_TOKEN GITHUB_TOKEN
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
git init -q -b main . 2>/dev/null; git remote add origin https://github.com/them/thing
# Waits until the screen has it.
seen() { for _ in $(seq 25); do s=$(screen); [[ "$s" == *"$1"* ]] && break; sleep 0.2; done; echo "$s"; }
count() { grep -c -- "$1" <<<"$(screen)"; }
pre G; s=$(seen "#7 Broken thing"); check "the field is there" "$s" "Search in them/thing"; check "an issue has its comments counted" "$s" "1 comment"
key /; key 'roken'; seen "Look in" >/dev/null; for _ in $(seq 25); do [ -s "$fake/searched" ] && break; sleep 0.2; done; sleep 0.3
check "typing searches titles" "$(tail -1 "$fake/searched")" "roken repo:them/thing is:issue is:open in:title"; check "once typing paused" "$(grep -c . "$fake/searched")" 1; check "only what was found shows" "$(count Filler)" 0
key --key down; key --enter; s=$(screen); check "where it looks unfolds" "$s" "Comments"; key --key down --key down; key --enter; check "the text can be searched too" "$(seen 'in its text')" "#9 Broken in its text"; check "by asking for both" "$(tail -1 "$fake/searched")" "in:title,body"
key --key up; key --enter; key --key down; key --enter; check "one place is always left" "$(seen "#7 Broken")" "#7 Broken thing"
key /; key --key C-u; key 'zzz'; check "nothing found says so" "$(seen 'Nothing found')" "Look in texts and comments too"
key --key escape; key --key escape; check "escape leaves the search" "$(seen Filler)" "Filler"; check "and the panel stays" "$(screen)" "Broken thing"
# Row 0 is the field; where it looks is unfolded, so there are four rows more.
key --key down; key --enter; key --key up; key --key escape; key --key down; touch "$fake/down"; key --enter; s=$(seen "Retry"); check "one that can't be opened says why" "$s" "limit for now"; check "and the list stays" "$s" "Filler"
rm "$fake/down"; key --key down; key --enter; s=$(seen "I see it too"); check "trying again opens it" "$s" "I see it too"; check "the comments have a heading" "$s" "1 comment"; check "and who wrote them" "$s" "● other"
check "what can be done is above it" "$(screen | head -1)" "Comment   Agent   More"
key c; check "a comment has a box" "$(screen)" "Comment on #7"; key 'It is "fixed"'; key --enter; key 'in \main'; check "enter is a new line" "$(cat "$fake/said" 2>/dev/null)" ""
key --key escape; key c; check "it is kept when put away" "$(screen)" 'in \main'
touch "$fake/down"; key --key C-s; check "a refusal is said" "$(seen 'The text is kept')" "The text is kept"; rm "$fake/down"; key c; check "with the text still there" "$(screen)" 'in \main'
key --key C-s; check "it is sent" "$(seen 'Your comment is on #7')" "Your comment is on #7"; check "as it was written" "$(cat "$fake/said")" '"It is \"fixed\"\nin \\main"'; check "and shows on the page" "$(seen '● me')" "● me"; check "the login isn't on the command line" "$(grep -c -e gh-secret -e fixed "$fake/argv")" 0
key m; s=$(screen); check "the page has a menu" "$s" "Start Work in a Worktree"; check "that opens the browser" "$s" "Open in Browser"; key --key escape
key a; check "without an agent it says so" "$(screen)" "no agent runs"; key --key escape
pre G; key --key down; key m; s=$(screen); check "a row has the same menu" "$s" "Send to Agent"; key --key escape; key --key escape
printf '#!/bin/sh\nprintf "\\033[?2004hready\\n"; exec cat -v\n' > "$dir/claude"; chmod +x "$dir/claude"
a=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); key "$dir/claude" --enter; sleep 0.5
TTB_SOCKET="$dir/in/s.sock" TTB_PANE=${a#%} "$t" hook claude <<<'{"hook_event_name":"UserPromptSubmit","session_id":"q1"}'; sleep 0.5
pre G; key --key down; key a; s=$(seen "Message to claude"); check "it goes to the agent" "$s" "Message to claude"; check "with what to look at" "$s" 'Look at issue #7 of them/thing: "Broken thing"'; key --enter; sleep 0.8; check "once sent" "$(inner capture $a)" "gh issue view 7"
pre G; key p; seen "#21" >/dev/null; key --key down; key m; check "a pull request can be checked out by it" "$(screen)" "Check Out and Send to Agent"; key 'check out' --enter; check "and that is asked" "$(seen 'gh pr checkout')" "gh pr checkout 22 --repo them/thing"; key --key escape
pre G; key i; sleep 0.4; key --key down; key w; s=$(seen "Worktree Name"); check "work starts in a worktree" "$s" "issue-7-broken-thing"; key --key escape
if [ "$bad" != 0 ]; then screen; fi
exit $bad
