#!/usr/bin/env bash
# What ttb59 adds to each shell: folder, prompt and exit codes, a history for each pane, and lines
# of several lines. Shells that aren't installed are passed over. Usage: scripts/shells.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir -p "$dir/home" "$dir/conf" "$dir/work"
export HOME="$dir/home" TTB59_CONFIG_DIR="$dir/conf"; unset HISTFILE ZDOTDIR XDG_CONFIG_HOME XDG_DATA_HOME
trap 'for s in "$dir"/*/s.sock; do TTB59_SOCKET=$s "$t" server stop >/dev/null 2>&1; done; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
echo '{"per_pane_history": true}' > "$dir/conf/config.json"
echo 'PS1="> "' > "$HOME/.bashrc"; printf 'PS1="> "\nHISTFILE=~/.zsh_history SAVEHIST=100 HISTSIZE=100\n' > "$HOME/.zshrc"
# Some systems have every zsh ask about its folders before the first prompt.
echo skip_global_compinit=1 > "$HOME/.zshenv"
mkdir -p "$HOME/.config/nushell" "$HOME/.local/share/fish"; echo '$env.PROMPT_COMMAND = "> "; $env.PROMPT_COMMAND_RIGHT = ""; $env.PROMPT_INDICATOR = ""; $env.config.show_banner = false' > "$HOME/.config/nushell/config.nu"
echo 'echo from-before' > "$HOME/.bash_history"; echo 'echo from-before' > "$HOME/.zsh_history"; printf -- '- cmd: echo from-before\n  when: 1700000000\n' > "$HOME/.local/share/fish/fish_history"
first() { r pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2; }
r() { timeout 40 "$t" "$@" 2>&1; }
# What the server knows of the commands that ran.
ran() { python3 -I - "$TTB59_SOCKET" <<'P'
import json, socket, sys
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); s.settimeout(5)
s.sendall(b'{"id":7,"method":"ran.list","params":{"cwd":""}}\n')
print([(x["cmd"], x["code"]) for x in json.loads(s.makefile().readline())["result"]["ran"]])
P
}
for sh in bash zsh fish nu pwsh; do
  where=$(command -v $sh) || { echo "     $sh isn't here"; continue; }
  export SHELL=$where TTB59_SOCKET="$dir/$sh/s.sock"; mkdir -m 700 "$dir/$sh"
  r new "$HOME" >/dev/null; p=%$(first); r wait $p --until free --timeout 30 >/dev/null
  # PowerShell takes its time to start on a busy machine.
  r send $p "cd $dir/work" --enter; for _ in $(seq 60); do sleep 0.25; r pane ls | grep -qF "$dir/work" && break; done; r wait $p --until free --timeout 10 >/dev/null
  check "$sh says its folder" "$(r pane ls)" "$dir/work"
  r send $p "sh -c 'exit 3'" --enter; sleep 0.8; r wait $p --until free --timeout 10 >/dev/null
  check "$sh says how a command ended" "$(r pane state $p)" '"last_exit":3'
  r send $p "$([ $sh = nu ] && echo ^)sleep 2" --enter; sleep 0.6; check "$sh says when it is busy" "$(r pane state $p)" '"free":false'; r wait $p --until free --timeout 10 >/dev/null
  [[ $sh == nu ]] && continue
  check "$sh says what ran, and how it went" "$(ran)" "\"sh -c 'exit 3'\", 3)"
  [[ $sh == pwsh ]] && continue
  case $sh in fish) own=$HOME/.local/share/fish/fish_history;; *) own=$HOME/.${sh}_history;; esac
  r send $p "echo only-here" --enter; sleep 0.5
  check "$sh has a history for the pane, begun with the real one" "$(cat "$(r pane state $p | grep -o '"history":"[^"]*"' | cut -d'"' -f4)" 2>&1)" "from-before"
  check "$sh leaves the real one alone meanwhile" "$(grep -c only-here "$own")" 0
  r send $p "exit" --enter; sleep 1; check "$sh puts back what is new" "$(grep -c only-here "$own")" 1
  check "$sh keeps what was there" "$(grep -c from-before "$own")" 1
  r new "$HOME" >/dev/null; p=%$(first); r wait $p --until free --timeout 10 >/dev/null; r send $p "echo at-the-end" --enter; sleep 0.6; "$t" server stop >/dev/null 2>&1; sleep 0.3; r ls >/dev/null; sleep 0.3
  check "$sh loses nothing when the server stops" "$(grep -c at-the-end "$own")" 1
done
# Lines of several lines, typed through the client.
mkdir -m 700 "$dir/in" "$dir/out"; echo '{}' > "$dir/conf/config.json"
for sh in bash zsh fish nu pwsh; do
  where=$(command -v $sh) || continue
  export SHELL=$where; mkdir -p -m 700 "$dir/in-$sh"
  export TTB59_SOCKET="$dir/in-$sh/s.sock"; r new "$dir/work" >/dev/null; q=%$(first); r wait $q --until free --timeout 30 >/dev/null
  export TTB59_SOCKET="$dir/out/s.sock"; SHELL=/bin/sh r new /tmp >/dev/null; p=%$(r pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
  r send $p "env -u TTB59_PANE -u TTB59_WS TTB59_SOCKET=$dir/in-$sh/s.sock $t" --enter; sleep 1
  r send $p 'echo on"e"'; sleep 0.3; r send $p $'\e\r'; sleep 0.5; r send $p 'echo tw"o"'; sleep 0.4
  check "$sh waits for the rest" "$(TTB59_SOCKET="$dir/in-$sh/s.sock" r capture $q | grep -c '^one\|^two')" 0
  # Nushell shows the last value only, and has other quotes.
  [[ $sh == nu ]] && { r send $p --key enter; sleep 0.8; check "$sh runs both lines" "$(TTB59_SOCKET="$dir/in-$sh/s.sock" r capture $q)" $'\ntw"o"'; continue; }
  r send $p --key enter; sleep 0.8; check "$sh runs both lines" "$(TTB59_SOCKET="$dir/in-$sh/s.sock" r capture $q | grep '^one$\|^two$' | tr '\n' ' ')" "one two"
done
exit $bad
