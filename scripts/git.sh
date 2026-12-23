#!/usr/bin/env bash
# The Changes page and the history beyond staging: conflicts, stash, discarding, publishing and what
# a commit's menu does, through the terminal client in scratch repositories.
# Usage: scripts/git.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/home" "$dir/repo" "$dir/conf"
export HOME="$dir/home" TTB59_CONFIG_DIR="$dir/conf" GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@localhost GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@localhost
outer() { SHELL=/bin/sh TTB59_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB59_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
printf 'PS1="> "\n' > "$dir/home/.bashrc"; cd "$dir/repo"
SHELL=/bin/bash inner new "$dir/repo" --name w >/dev/null; outer new "$dir/repo" >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
python3 -I - "$dir/out/s.sock" "${p#%}" <<'P'
import socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
s.sendall(b'{"id":1,"method":"pane.resize","params":{"pane":%s,"rows":36,"cols":140}}\n' % sys.argv[2].encode())
s.settimeout(5); s.recv(4096)
P
outer send $p "env -u TTB59_PANE -u TTB59_WS SHELL=/bin/bash TTB59_SOCKET=$dir/in/s.sock $t attach w" --enter; sleep 1.5
key() { outer send $p "$@"; sleep 0.4; }
pre() { outer send $p --key C-b; key "$1"; }
screen() { outer capture $p; }
# Runs an action by its name.
act() { pre ' '; key "$1"; key --key enter; }
# On the Changes page: shows it anew, and takes the row that many below the top.
page() { key --key escape; key --key escape; pre g; key r; }
down() { for _ in $(seq "$1"); do outer send $p --key down; done; sleep 0.3; }
pre g; check "a folder that is no repository" "$(screen)" "Initialize repository"
down 1; key --key enter; check "becomes one" "$(git rev-parse --is-inside-work-tree 2>&1)" true
git checkout -q -b main 2>/dev/null; printf 'one\n' > a.txt; git add a.txt; git commit -qm first; git init -q --bare "$dir/far.git"; git remote add origin "$dir/far.git"
act 'commit all'; check "a message is asked for" "$(screen)" "Commit message"; key --key escape
echo two > b.txt; act 'commit and push'; key 'not yet' --enter; check "nothing staged is git's to say" "$(screen)" "git: "
act 'commit all'; key 'second' --enter; check "commit all stages first" "$(git log -1 --format=%s) $(git status --porcelain)" "second "
page; check "a branch nobody has" "$(screen)" "Publish Branch"; down 1; key --key enter; sleep 1; check "is published" "$(git -C "$dir/far.git" log -1 --format=%s main 2>&1)" second
echo x >> a.txt; echo new > n.txt; act 'stash all'; check "the stash takes everything" "$(git status --porcelain)$(git stash list | wc -l)" 1
act 'bring back'; check "and gives it back" "$(git status --porcelain | tr -d '\n')" " M a.txt?? n.txt"
act 'discard all'; check "discarding asks first" "$(screen)" "be undone"; key --key down; key --key enter; check "known files only" "$(git status --porcelain)" "?? n.txt"
echo x >> a.txt; act 'discard all'; key --key down; key --key down; key --key enter; check "or everything" "[$(git status --porcelain)]" "[]"
git checkout -q -b side; echo side > a.txt; git commit -qam side; echo pick > p.txt; git add p.txt; git commit -qm picked; git checkout -q main; echo main > a.txt; git commit -qam ours
git merge side >/dev/null 2>&1; page; check "a merge that stopped" "$(screen)" "Merging"; check "lists the conflict" "$(screen)" "! a.txt"
key m; sleep 0.2; n=$(screen | grep -n '! a.txt' | head -1 | cut -d: -f1); key --key escape; page; down $((n - 3)); key m; check "a conflict has a menu" "$(screen)" "Take Theirs"
key 'theirs' --enter; check "their side" "$(cat a.txt) $(git diff --name-only --diff-filter=U | wc -l)" "side 0"
page; n=$(screen | grep -n 'Continue' | head -1 | cut -d: -f1); down $((n - 3)); key --key enter; check "the merge goes on" "$(git log -1 --format=%p | wc -w) $(ls .git/MERGE_HEAD 2>&1)" "2 ls:"
git reset -q --hard HEAD~1; act 'commit history'; check "the history has every branch" "$(screen)" "picked"; check "drawn as lines" "$(screen)" "| *"
key a; check "or this one alone" "$(screen | grep -c picked)" 0; key a
key /; key 'pick' --enter; check "a filter" "$(screen | grep -E '[0-9a-f]{7} 2' | wc -l)" 1
key m; check "a commit has a menu" "$(screen)" "Cherry Pick"; key 'cherry' --enter; check "cherry-pick" "$(git log -1 --format=%s)" picked
key --key escape; act 'commit history'; key m; key 'revert' --enter; sleep 0.3; check "revert" "$(git log -1 --format=%s)" 'Revert "'
page; key --key escape; echo '{"scm_graph_expanded": true}' > "$dir/conf/config.json"; sleep 1.3; page; check "the page has a history too" "$(screen)" "▾ History"
n=$(screen | grep -n 'Revert "pick' | head -1 | cut -d: -f1); down $((n - 3)); key m; key 'hard' --enter; check "a hard reset asks" "$(screen)" "Later commits leave"; key --key escape
down 0; page; n=$(screen | grep -n '[0-9a-f] picked' | head -1 | cut -d: -f1); down $((n - 3)); key m; key 'hard' --enter; key --key down; key --key enter; check "and moves the branch" "$(git log -1 --format=%s)" picked
page; n=$(screen | grep -n 'first' | tail -1 | cut -d: -f1); down $((n - 3)); key m; key 'branch here' --enter; key 'old-one' --enter; check "a branch from a commit" "$(git branch --show-current) $(git log -1 --format=%s)" "old-one first"
check "nobody crashed" "$(screen)" "old-one"
exit $bad
