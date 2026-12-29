#!/usr/bin/env bash
# All that a window does with groups, tabs and panes, done without one. Usage: scripts/headless.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(realpath "$(mktemp -d)"); chmod 700 "$dir"; mkdir -p "$dir/conf" "$dir/work/in" "$dir/other"
export TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf"; unset TTB_PANE TTB_WS
r() { timeout 20 "$t" "$@" 2>&1; }
trap 'r server stop >/dev/null; rm -rf "$dir"' EXIT
bad=0; cd "$dir/other" || exit 1
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
# A value out of JSON: get 'EXPRESSION with v'
get() { python3 -Ic 'import json,sys; v=json.load(sys.stdin); print(json.dumps(eval(sys.argv[1])))' "$1"; }
groups() { r group ls one --json; }
tree() { r ws tree one | tr -s ' \n' ' '; }
new=$(r new "$dir/other" --name one --json); p=$(get 'v["pane"]' <<<"$new"); a=$(get 'v["tab"]' <<<"$new")
b=$(r tab new one --json | get 'v["tab"]'); r new "$dir/other" --name two >/dev/null; far=$(r tab new two --json | get 'v["tab"]')
check "a group with a color and tabs" "$(r group new api --ws one --color 7FB4CA --tab @$a --tab @$b)" ""
g=$(groups | get 'v["groups"][0]["id"]')
check "it has them" "$(groups | get '[[x["name"],x["color"],x["tabs"],x["folded"]] for x in v["groups"]]')" "[[\"api\", \"#7fb4ca\", [$a, $b], false]]"
check "for people too" "$(r group ls one)" "$g"$'\tapi\t#7fb4ca\t-\t'"@$a @$b"
r group color api red; check "a color by name" "$(groups | get 'v["groups"][0]["color"]')" red
check "what is no color is refused" "$(r group color api pink; echo "code $?")" "code 2"
r group color $g none; check "none is that of the theme" "$(groups | get 'v["groups"][0]["color"]')" '""'
check "a wrong color makes no group" "$(r group new web --ws one --color pink >/dev/null; groups | get 'len(v["groups"])')" 1
check "nor does a tab from elsewhere" "$(r group new web --ws one --tab @$far; groups | get 'len(v["groups"])')" $'another workspace: name it with --ws\n1'
r group rename api "the api"; check "a new name" "$(groups | get 'v["groups"][0]["name"]')" "the api"
(cd "$dir" && r group new --ws one --folder work >/dev/null); check "a folder gives its name" "$(r group ls one)" $'\twork\t-\t'"$dir/work"
r group move work 0; check "it goes first" "$(groups | get '[x["name"] for x in v["groups"]]')" '["work", "the api"]'
c=$(r tab new one --cwd "$dir/work/in" --json | get 'v["tab"]')
check "a tab in the folder joins, without any window" "$(r tab ls one --json | get "[x['group']['name'] for x in v['tabs'] if x['id']==$c]")" work
r tab group @$c none; check "and stays out once taken out" "$(groups | get 'v["groups"][0]["tabs"]')" "[]"
r tab group @$c @$b work 2>/dev/null; check "several go in at once" "$(groups | get 'v["groups"][0]["tabs"]')" "[$b, $c]"
check "not into a group of another workspace" "$(r tab group @$far work)" "no group work in two"
r group folder work none; check "a folder taken away" "$(groups | get 'v["groups"][0]["folder"]')" '""'
r group fold work; r group fold work; check "folding twice folds" "$(groups | get 'v["groups"][0]["folded"]')" true
r group unfold work; check "and it opens" "$(groups | get 'v["groups"][0]["folded"]')" false
r group new work --ws two >/dev/null; check "one name in two workspaces has to be said clearer" "$(r group rm work)" "more than one group is called work"
check "or with the workspace" "$(r group rm work --ws two --json)" '"removed":'
d=$(r tab new one --group work --json | get 'v["tab"]'); check "a new tab goes into a group by name" "$(groups | get 'v["groups"][0]["tabs"]')" "$d]"
check "and says when there is none" "$(r tab new one --group nope)" "no group nope"
r group rm work; check "a group goes, its tabs stay" "$(groups | get 'len(v["groups"])') $(r tab ls one | grep -c "^@")" "1 4"
r tab select @$a; check "a tab comes to the front" "$(r ls --json | get '[x["active_tab"] for x in v["workspaces"]][0]')" "$a"
r tab sleep @$b; check "a tab sleeps" "$(r tab ls one)" "(asleep)"
r tab wake @$b; check "and wakes" "$(r tab ls one | grep -c asleep)" 0
r tab rename @$d gone; r tab close @$d; sleep 0.5; check "closed tabs are listed" "$(r tab closed one)" "@$d"$'\tgone'
check "and come back" "$(r tab reopen @$d --ws one >/dev/null; r tab ls one)" gone
check "but not one that never was" "$(r tab reopen @99999 --ws one; echo "code $?")" "code 1"
q=$(r split %$p --h --json | get 'v["pane"]'); check "two panes" "$(tree)" "beside 50% %$p"
r pane swap %$p %$q; check "swapped" "$(tree)" "beside 50% %$q"
r pane resize %$p left --by 0.1; check "the divider goes left" "$(tree)" "beside 40%"
r pane resize %$p right; check "and right" "$(tree)" "beside 45%"
check "by no more than there is" "$(r pane resize %$p right --by 3; echo "code $?")" "code 2"
r pane focus %$q; check "a pane gets the keys" "$(r ls --json | get '[t["active"] for x in v["workspaces"] for t in x["tabs"]][0]')" "$q"
n=$(r pane move %$q --json | get 'v["tab"]'); check "a pane gets a tab of its own" "$(r tab ls one | grep -w "^@$n")" "%$q"
check "and goes below another" "$(r pane move %$q --to %$p --side down >/dev/null; tree)" "below 50% %$p"
check "a whole tab next to a pane" "$(r pane move @$b --to %$p --side left >/dev/null; r tab ls one | grep -cw "^@$b")" 0
check "swapping needs one tab" "$(r pane swap %$p %$(r tab new one --json | get 'v["pane"]'))" "different tabs"
check "and a pane that is there" "$(r pane focus %99999; echo "code $?")" "code 1"
check "only an ssh pane starts again" "$(r pane restart %$p)" "wasn't opened for ssh"
r send %$p 'seq 200' --enter; sleep 0.5; r pane clear %$p; check "the scrollback goes" "$(r capture %$p --scrollback | grep -c '^5$')" 0
check "handled" "$(r pane handled %$p --json)" "{\"pane\":$p,"
check "the server never crashed" "x$(r server logs | grep -A20 crash.log)x" xx
exit $bad
