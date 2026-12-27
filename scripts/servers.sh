#!/usr/bin/env bash
# The module of language servers: off until it is turned on, its page, and what is chosen there for a language.
# speaker.py stands in for the servers. Usage: scripts/servers.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); fake=$(mktemp -d); cp "$here/speaker.py" "$fake/pylsp"; chmod +x "$fake/pylsp"; cp "$fake/pylsp" "$fake/mine"; export PATH="$fake:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
soon() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.15; done; check "$1" "$s" "$2"; }
none() { check "$1" "[$(grep -c -- "$3" <<<"$2")]" "[0]"; }
act() { pre ' '; key "$1"; key --key enter; }
runs() { pgrep -fc "$fake/$1"; }
until_runs() { for _ in $(seq 30); do [ "$(runs "$2")" = "$3" ] && break; sleep 0.15; done; check "$1" "[$(runs "$2")]" "[$3]"; }
conf="$dir/conf/config.json"; told() { grep "^$1 " "$fake/told" 2>/dev/null | tail -1; }
git init -q; printf 'x = wrong\n' > app.py; printf 'const a = wrong;\n' > some.zz
pre e; key --key enter; soon "a file opens" "x = wrong"; sleep 1; check "nothing starts by itself" "[$(runs pylsp)]" "[0]"; none "and nothing is said about it" "$s" "anguage server"
key $'\e[24~'; soon "f12 says that it is a module" "Language servers are a module that is off"
act 'problems'; soon "so do the problems" "Language servers are a module that is off"
pre ' '; key 'language serv'; none "there is no page yet" "$(screen)" "Language Servers…"; key --key escape
pre s; key 'module_lsp' --enter; sleep 0.5; key --key escape; check "the switch is written" "$(cat "$conf")" '"module_lsp"'
until_runs "the server of the open file starts" pylsp 1; soon "and says what is wrong" "✗ 1"
act 'language servers'; soon "now there is a page" "Rust"; soon "with what runs" "Running"; check "the first one installed" "$(grep Python <<<"$s")" "pylsp"; soon "and its memory" " MB"; check "one that isn't there says so" "$(grep 'Go  ' <<<"$s")" "Not installed"
key 'python' --enter; soon "a language has its own list" "Command and Arguments"; check "with where it runs" "$s" "For the project repo"
key 'log' --enter; soon "its log" "the speaker is awake"; pre e; key --key enter; soon "the file is back" "x = wrong"
act 'language servers'; key 'python' --enter; key 'stop' --enter; until_runs "it can be stopped" pylsp 0; soon "which shows" "Start"; sleep 1.5; check "and stays so" "[$(runs pylsp)]" "[0]"
key --key C-u; key 'start' --enter; until_runs "and started" pylsp 1
key --key C-u; key 'settings' --enter; soon "its settings are a box" "in JSON"; key '"python": {"analysis": {"mode": 1}}'; key --key C-s; sleep 1.5
check "they are written" "$(tr -d ' \n' < "$conf")" '"python":{"settings":{"python":{"analysis":{"mode":1}}}}'; check "sent at the start" "$(told options)" '{"python":{"analysis":{"mode":1}}}'; check "and when it asks" "$(told asked)" '[{"mode":1},null]'; check "one server is left" "[$(runs pylsp)]" "[1]"
key --key C-u; key 'settings' --enter; key --key C-a; key '{ no'; key --key C-s; soon "wrong JSON is refused" "isn't valid JSON"; key --key escape; sleep 0.3
check "and changes nothing" "$(tr -d ' \n' < "$conf")" '"mode":1'
key --key escape; key --key escape; act 'language servers'; key 'python' --enter; key 'command' --enter; soon "a command of one's own is asked for" "Command for Python"; key "$fake/mine --fast 'a b'" --enter; until_runs "it is started so" mine 1; check "with its words" "$(told args)" '["--fast","a b"]'; check "the other one ended" "[$(runs pylsp)]" "[0]"
key --key C-u; key 'use it' --enter; until_runs "a language can be turned off" mine 0; check "in the file too" "$(tr -d ' \n' < "$conf")" '"on":false'
key --key escape; key --key escape; act 'language servers'; key 'add a' --enter; soon "a server can be added" "File Endings"
key 'Other One'; key --key tab; key '.zz'; key --key tab; key "$fake/mine own"; key --key enter; sleep 0.8; check "it is written" "$(tr -d ' \n' < "$conf")" '"OtherOne":{"files":["zz"]'
key --key escape; key --key escape; pre e; key --key down; key --key enter; until_runs "and starts for its files" mine 1; check "as told" "$(told args)" '["own"]'; soon "and says what is wrong there" "✗ 1"
echo '{"module_lsp": true, "language_servers": {"rust": {"server": "gopls"}, "python": 4}}' > "$conf"; soon "a mistake in the file is told" "language_servers.rust.server can only be rust-analyzer"; until_runs "what isn't in it any more ends" mine 0
echo '{}' > "$conf"; sleep 2.6; check "without the module none runs" "[$(runs pylsp)$(runs mine)]" "[00]"
if [ "$bad" != 0 ]; then screen; fi
exit $bad
