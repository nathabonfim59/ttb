#!/usr/bin/env bash
# The prompt as a text field: clicks, selections and undo, in each shell; prompts that take the whole
# row; folders of shells that don't say them; and shells over a stand-in ssh. Usage: scripts/prompt.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); real=$(realpath "$1"); fake=$(mktemp -d); mkdir "$fake/bin" "$fake/far" "$fake/tmp" "$fake/far/there"
# What sshd would do: the user's shell runs the line, with a home and a folder for temporary files of its own.
printf '#!/bin/bash\ncase "$*" in *" sftp") cd %s; exec /usr/lib/openssh/sftp-server ;; esac\nfor a; do [ "$a" = -G ] && exit; done\n[ -t 0 ] || exit 1\ncd %s\nexec env HOME=%s TMPDIR=%s SHELL="$(cat %s/shell)" "$(cat %s/shell)" -c "${*: -1}"\n' "$fake/far" "$fake/far" "$fake/far" "$fake/tmp" "$fake" "$fake" > "$fake/bin/ssh"
chmod +x "$fake/bin/ssh"; ln -s "$real" "$fake/bin/ttb"; export PATH="$fake/bin:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
for f in "$HOME" "$fake/far"; do echo 'PS1="> "' > "$f/.bashrc"; echo 'PS1="> "' > "$f/.zshrc"; echo skip_global_compinit=1 > "$f/.zshenv"; mkdir -p "$f/.config/fish"; echo 'function fish_prompt; echo -n "> "; end; set -g fish_greeting' > "$f/.config/fish/config.fish"; done
echo '[ -r ~/.bashrc ] && . ~/.bashrc' > "$fake/far/.profile"
# Presses the pointer on the last place where a text shows, $2 characters into it and $3 times.
click() {
    local at; at=$(outer capture $p | python3 -I -c 'import sys
rows = sys.stdin.read().split("\n"); want = sys.argv[1]
r = max(i for i, x in enumerate(rows) if want in x); print(r + 1, rows[r].rindex(want) + 1 + int(sys.argv[2]))' "$1" "$2") || return
    local r=${at% *} c=${at#* } n; for n in $(seq "${3:-1}"); do outer send $p "$(printf '\e[<0;%d;%dM\e[<0;%d;%dm' "$c" "$r" "$c" "$r")"; done; sleep 0.3
}
# A new tab in front with this shell; $q is its pane.
tab() { echo "{\"shell\":{\"program\":\"$1\"}}" > "$dir/conf/config.json"; sleep 0.2; q=%$(inner tab new w --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); inner wait $q --until free --timeout 10 >/dev/null; sleep 0.5; }
last() { inner capture $q | grep -v '^$' | tail -1; }
for sh in bash zsh fish; do
    where=$(command -v $sh) || { echo "     $sh isn't here"; continue; }
    tab "$where"
    key 'echo abXcd'; click 'abXcd' 2; key Z; check "$sh: a click places the caret" "$(last)" "echo abZXcd"
    click 'abZXcd' 2 2; key 'new'; check "$sh: typing replaces what is selected" "$(last)" "echo new"
    click 'new' 1 2; key --key backspace; check "$sh: and backspace deletes it" "$(last)" "echo"; [[ "$(last)" == *new* ]] && { echo "FAIL $sh: still there"; bad=1; }
    key --key C-u; key 'one two'; key --key C-w; key --key C-z; check "$sh: Ctrl-Z takes back" "$(last)" "one two"; key --key C-u
    [ $sh = fish ] || { key "PS1='$(printf 'x%.0s' $(seq 100))> '" --enter; key 'below'; check "$sh: typing starts on its own row behind a long prompt" "$(last | head -c 5)" "below"; key --key C-u; }
done
# The menu of Tab, under the word.
mkdir -p "$fake/many/alpha one" "$fake/many/alpha two"; touch "$fake/many/beta" "$fake/many/bravo"
where=$(command -v bash); tab "$where"; key "cd $fake/many" --enter; sleep 0.8
all() { inner capture $q; }
key 'ls al'; key --key tab; sleep 0.4; check "tab types what they share" "$(last)" 'ls alpha\'; check "and opens a menu" "$(screen)" "│ alpha two/"
check "that begins where the word does" "$(screen | python3 -I -c 'import sys
r = sys.stdin.read().split("\n"); i = [k for k, x in enumerate(r) if "│ alpha one/" in x][-1]; j = [k for k, x in enumerate(r[:i]) if "ls alpha" in x][-1]
print(r[i].rindex("alpha one") - r[j].rindex("alpha"), i - j)')" "0 2"
key --key tab; key --key tab; key --key enter; check "tab goes through them and enter takes one" "$(last)" 'ls alpha\ two/'; check "then it is gone" "$(screen | grep -c '│ alpha')" 0; key --key C-u
key 'echo b'; key --key tab; sleep 0.4; check "nothing is marked at first" "$(screen)" "│ bravo"; key 'r'; check "typing narrows it" "$(screen | grep -c '│ beta')" 0
key --key backspace; check "backspace widens it" "$(screen)" "│ beta"; key --key enter; sleep 0.4; check "enter runs the line while none is marked" "$(all | grep -cx b)" 1
key 'echo b'; key --key tab; sleep 0.4; key --key down; key --key escape; check "escape closes it and leaves the line" "$(last)" "echo b"; check "without a trace" "$(screen | grep -c '│ bravo')" 0
key --key tab; sleep 0.4; key "$(screen | python3 -I -c 'import sys
r = sys.stdin.read().split("\n"); i = [k for k, x in enumerate(r) if "│ bravo" in x][-1]; c = r[i].rindex("bravo") + 1; print("\x1b[<0;%d;%dM\x1b[<0;%d;%dm" % (c, i + 1, c, i + 1), end="")')"; check "a click takes one" "$(last)" "echo bravo"; key --key C-u
# More than fit: the edge has a button that opens them in the search.
mkdir "$fake/lots"; (cd "$fake/lots"; for i in $(seq 10 39); do touch "${i}-part"; done; touch old-paint-counter); key "cd $fake/lots; clear" --enter; sleep 0.5
key 'ls '; key --key tab; sleep 0.4; check "a long menu offers to search" "$(screen)" "─ Search Ctrl-F ─"; check "and says how many" "$(screen)" "1–10 / 31"
key --key C-f; key 'paint'; check "the search finds the middle of a name" "$(screen)" "Complete the Line"; key --key enter; sleep 0.3; check "and types what is taken" "$(last)" "ls old-paint-counter"; key --key C-u
key 'ls 3'; key --key tab; sleep 0.4; key --key C-f; check "it has what fits the word" "$(screen | grep -c 'paint\|1[0-9]-part')" 0; key --key escape; check "and leaves the line alone" "$(last)" "ls 3"; key --key C-u
key 'ls '; key --key tab; sleep 0.4; key "$(screen | python3 -I -c 'import sys
r = sys.stdin.read().split("\n"); i = [k for k, x in enumerate(r) if "Search Ctrl-F" in x][-1]; c = r[i].rindex("Search") + 1; print("\x1b[<0;%d;%dM\x1b[<0;%d;%dm" % (c, i + 1, c, i + 1), end="")')"; check "a click on it does the same" "$(screen)" "Complete the Line"; key --key escape; key --key C-u
tab /bin/sh; key "cd $fake/far/there; echo" --enter; sleep 1; check "a shell that doesn't say its folder" "$(inner pane ls | grep -F "$q")" "$fake/far/there"
echo '{"hosts":[{"name":"box","host":"box.example","options":[],"login":"echo signed in"},{"name":"plain","host":"plain.example","options":[],"shell_integration":false}]}' > "$dir/conf/servers.json"
for sh in bash zsh fish; do
    where=$(command -v $sh) || continue
    echo "$where" > "$fake/shell"; pre ' '; key 'ssh box' ; key --key enter; sleep 1.5
    q=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); check "$sh over ssh: the line to run first" "$(inner capture $q)" "signed in"
    key 'cd there' --enter; sleep 0.5; [ $sh = fish ] || check "$sh over ssh: has a short title" "$(inner pane ls)" "ssh box.example"; check "$sh over ssh: says its folder" "$(inner pane ls | grep -P "^$q\t|^ *$q\b")" "$fake/far/there"
    key "sh -c 'exit 4'" --enter; sleep 0.5; check "$sh over ssh: and how a command ended" "$(inner pane state $q)" '"last_exit":4'
    [ $sh != bash ] || { touch "$fake/far/there/a far file"; key 'ls a'; key --key tab; for _ in 1 2 3 4 5 6; do last | grep -q far && break; sleep 0.3; done; check "tab knows the files over there" "$(last)" 'a\ far\ file'; key --key C-u; }
    check "$sh over ssh: leaves nothing behind" "$(ls -A "$fake/tmp" | wc -l)" 0
    key 'exit' --enter; sleep 0.5
done
exit $bad
