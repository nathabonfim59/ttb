#!/usr/bin/env bash
# Programs that say how to start them again (OSC 7577) come back after the server died, and nothing else
# gets to run that way. Usage: scripts/comeback.sh bin/ttb [PART]
set -uo pipefail
if [ $# -lt 2 ]; then
  # The parts have nothing in common, so they run side by side.
  out=$(mktemp -d); trap 'rm -rf "$out"' EXIT; bad=0; declare -A pids
  for x in back again ends off first zsh fish nu pwsh; do "$0" "$1" $x > "$out/$x" 2>&1 & pids[$x]=$!; done
  for x in "${!pids[@]}"; do wait "${pids[$x]}" || bad=1; cat "$out/$x"; done
  exit $bad
fi
part=$2; t=$(realpath "$1"); dir=$(cd "$(mktemp -d)" && pwd -P); chmod 700 "$dir"; mkdir -p "$dir/home" "$dir/conf" "$dir/work dir" "$dir/bin"
export HOME="$dir/home" TTB_CONFIG_DIR="$dir/conf"; unset HISTFILE ZDOTDIR XDG_CONFIG_HOME XDG_DATA_HOME
trap 'for s in "$dir"/*/s.sock; do TTB_SOCKET=$s "$t" server stop >/dev/null 2>&1; done; pkill -f "$dir/bin/" ; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
r() { timeout 40 "$t" "$@" 2>&1; }
# Reports as the specification has it, with what follows in $SAYS, writes down what it was started with, and stays.
cat > "$dir/bin/editor" <<'P'
#!/usr/bin/python3 -I
import base64, hashlib, json, os, sys, time
here, token = os.path.dirname(os.path.dirname(os.path.abspath(__file__))), os.environ.get("OSC7577_TOKEN", "")
b = lambda s: base64.b64encode(s.encode()).decode()
def say(rest, at=0, key=None):
    body = f"pid={os.getpid()}:time={int(time.time()) - at}:{rest}"
    mac = hashlib.sha256(f"{body}:{key or token}".encode()).hexdigest()
    sys.stdout.write(f"\033]7577;{body}:mac={mac}\033\\"); sys.stdout.flush()
with open(f"{here}/log", "a") as f: f.write(json.dumps([sys.argv[1:], os.getcwd(), os.environ.get("FROM_RC", ""), len(token)]) + "\n")
args = sys.argv[1:]
again = "argv=" + ",".join(b(x) for x in ["editor", "--again", *args])
if args[:1] == ["--again"]: print("again-here", flush=True)
elif args[:1] == ["plain"]: say(again)
elif args[:1] == ["named"]: say(again + ":cwd=" + b(os.getcwd()))
elif args[:1] == ["clears"]: say(again); say("clear=1")
elif args[:1] == ["rejected"]: say(again); say("argv=" + b("./editor"))
elif args[:1] == ["forged"]: say(again, key="x" * 43)
elif args[:1] == ["late"]: say(again, at=90)
elif args[:1] == ["quits"]: say(again); time.sleep(0.5); sys.exit()
elif args[:1] == ["breaks"]: say("argv=" + b("no-such-program"))
if args[-1:] != ["silent"]: print("up-" + (args or ["x"])[0], flush=True)
time.sleep(600)
P
chmod +x "$dir/bin/editor"
# The path and the variable come from the shell's own files; a function of the same name must not run instead.
rc='export PATH="'$dir/bin':$PATH" FROM_RC=yes; PS1="> "'
printf '%s\neditor() { echo the-function-ran; }\n' "$rc" > "$HOME/.bashrc"; cp "$HOME/.bashrc" "$HOME/.bash_profile"; printf '%s\neditor() { echo the-function-ran; }\n' "$rc" > "$HOME/.zshrc"; echo skip_global_compinit=1 > "$HOME/.zshenv"
mkdir -p "$HOME/.config/fish" "$HOME/.config/nushell" "$HOME/.config/powershell"
printf 'set -x PATH %s $PATH\nset -x FROM_RC yes\nfunction editor; echo the-function-ran; end\n' "$dir/bin" > "$HOME/.config/fish/config.fish"
printf '$env.PATH = ($env.PATH | prepend "%s"); $env.FROM_RC = "yes"; $env.PROMPT_COMMAND = "> "; $env.config.show_banner = false\n' "$dir/bin" > "$HOME/.config/nushell/config.nu"
printf '$env:PATH = "%s:$env:PATH"; $env:FROM_RC = "yes"; function global:editor { "the-function-ran" }\n' "$dir/bin" > "$HOME/.config/powershell/Microsoft.PowerShell_profile.ps1"
# One that is the first program of its pane, without a shell.
direct() { n=$(lines); p=$(r split %"$(last)" --v --cwd "${2:-$dir/work dir}" -- "$dir/bin/editor" "$1"); more "$n"; }
there() { r pane ls --all --json | grep -c "\"pane\":${1#%},"; }
last() { r pane ls --all --json | grep -o '"pane":[0-9]*' | cut -d: -f2 | sort -n | tail -1; }
lines() { cat "$dir/log" 2>/dev/null | wc -l | tr -d ' '; }
# Until the log has more than $1 lines: the first Python of a machine takes its time. Then it still has to report.
more() { for _ in $(seq 100); do [ "$(lines)" -gt "$1" ] && break; sleep 0.2; done; sleep 0.8; }
# A pane of its own, with the line running in it.
start() { r tab new --cwd "${2:-$dir/work dir}" >/dev/null; p=%$(last); r wait "$p" --until free --timeout 30 >/dev/null; n=$(lines); r send "$p" "$1" --enter; if [[ $1 == *editor* ]]; then more "$n"; else sleep 1; fi; }
dies() { kill -9 "$(r server status --json | grep -o '"pid":[0-9]*' | cut -d: -f2)"; pkill -9 -f "$dir/bin/"; [ -n "${gone:-}" ] && rmdir "$dir/gone"; sleep 0.5; : > "$dir/log"; r ls >/dev/null; sleep "${1:-2}"; }
begin() { mkdir -m 700 "$dir/$1"; export TTB_SOCKET="$dir/$1/s.sock" SHELL=$2; r new "$dir/work dir" >/dev/null; r wait %"$(last)" --until free --timeout 30 >/dev/null; }

case $part in
back)
  export OSC7577_TOKEN=the-token-of-the-terminal-around-this; begin main /bin/bash
  start 'echo "[$OSC7577_TOKEN]" > "$HOME/one"'; start 'echo "[$OSC7577_TOKEN]" > "$HOME/two"'; unset OSC7577_TOKEN
  check "each pane has a secret" "$(grep -cE '^\[[A-Za-z0-9_-]{43}\]$' "$HOME/one" "$HOME/two" | cut -d: -f2 | tr '\n' ' ')" "1 1"
  check "of its own" "$(sort -u "$HOME/one" "$HOME/two" | wc -l)" 2
  start "command editor plain '\$(touch $dir/ran)' '; touch $dir/ran' \"it's\" '' 'ü *'"; a=$p
  for x in quits clears rejected forged late; do start "command editor $x"; done
  check "a layout with commands is private" "$(ls -l "$dir/main/state/layout.json")" "-rw-------"
  sleep 2; check "all of them ran" "$(wc -l < "$dir/log")" 6; dies 3
  check "a program comes back with its words as they were" "$(cat "$dir/log")" "[[\"--again\", \"plain\", \"\$(touch $dir/ran)\", \"; touch $dir/ran\", \"it's\", \"\", \"\\u00fc *\"], \"$dir/work dir\", \"yes\", 43]"
  check "and only that one: not those that quit, took it back, or didn't have the secret" "$(wc -l < "$dir/log")" 1
  check "nothing in its words was run" "$(ls "$dir/ran" 2>&1)" "No such file"
  check "it says what it goes on with" "$(r capture "$a")" "Going on with editor --again plain"
  r send "$a" --key C-z; sleep 0.7; r send "$a" 'echo at-$((40+2))' --enter; sleep 0.5
  check "it is a job of the shell" "$(r capture "$a")" at-42; r send "$a" 'fg' --enter; sleep 0.7
  # It didn't report again: what it was started with still holds.
  sleep 5; dies 3; check "it comes back a second time" "$(cat "$dir/log")" '"--again", "plain"'
  r send "$a" --key C-c; sleep 3; dies 3; check "not after it was ended" "$(wc -l < "$dir/log")" 0;;
again)
  begin main /bin/bash
  start "command editor plain renewed"; b=$p; r server restart >/dev/null; sleep 1; dies 3
  check "what was said outlives a new version of the server" "$(cat "$dir/log")" '"--again", "plain", "renewed"'
  r pane close "$b" >/dev/null; sleep 0.5
  start "command editor plain slept"; tab=$(r pane ls --all --json | grep -o "\"pane\":${p#%},[^}]*" | grep -o '"tab":[0-9]*' | cut -d: -f2)
  check "it runs before its tab sleeps" "$(cat "$dir/log")" '["plain", "slept"]'; : > "$dir/log"
  r tab sleep "@$tab" --force >/dev/null; sleep 1; r tab wake "@$tab" >/dev/null; sleep 2; check "a tab that slept goes on with it" "$(cat "$dir/log")" '"--again", "plain", "slept"';;
ends)
  begin main /bin/bash; mkdir "$dir/gone"; start "command editor named" "$dir/gone"; b=$p
  check "it runs in its folder" "$(cat "$dir/log")" "$dir/gone"; gone=1; dies 3; gone=
  check "without the folder it named it stays away" "$(wc -l < "$dir/log"; r capture "$b" | tr -d '\n')" "isn't started again: its folder"; r pane close "$b" >/dev/null
  start "command editor breaks"; b=$p; dies 3; check "one that can't be started is told" "$(r capture "$b")" "can't start no-such-program"
  sleep 3; dies 3; check "and isn't tried again" "$(r capture "$b" --scrollback | grep -c "can't start")" 1;;
first)
  begin main /bin/bash; direct plain; a=$p; mkdir "$dir/gone"; direct named "$dir/gone"; b=$p; direct breaks; c=$p
  check "all of them ran" "$(wc -l < "$dir/log")" 3; gone=1; dies 3; gone=
  check "the first program of a pane comes back with what the shell's files set" "$(cat "$dir/log")" "[[\"--again\", \"plain\"], \"$dir/work dir\", \"yes\", 43]"
  check "as the first one" "$(ps -o args= -p "$(r pane ls --all --json | grep -o "\"pane\":${a#%},[^}]*" | grep -o '"pid":[0-9]*' | cut -d: -f2)")" "editor --again plain"
  sleep 5; dies 3; check "also a second time" "$(cat "$dir/log")" '"--again", "plain"'
  check "and as the first one" "$(ps -o args= -p "$(r pane ls --all --json | grep -o "\"pane\":${a#%},[^}]*" | grep -o '"pid":[0-9]*' | cut -d: -f2)")" "editor --again plain"
  r send "$a" --key C-c; sleep 1.5; check "its pane closes with it" "$(there "$a")" 0
  check "without its folder the pane stays and says why" "$(r capture "$b" --scrollback | tr -d '\n')" "isn't started again: its folder"
  check "and so when it can't be started" "$(r capture "$c" --scrollback)" "can't start no-such-program"
  r send "$c" 'echo at-$((40+2))' --enter; r send "$b" 'echo at-$((40+3))' --enter; sleep 0.7
  check "with a shell" "$(r capture "$c")" at-42; check "in both" "$(r capture "$b")" at-43; check "that ttb knows as one" "$(r pane state "$c" --json)" '"free":true'
  sleep 5; dies 3; check "neither is tried again" "$(r capture "$c" --scrollback | grep -c "can't start") $(r capture "$b" --scrollback | tr -d '\n' | grep -o "isn't started again" | wc -l | tr -d ' ')" "1 1";;
off)
  begin main /bin/bash; start "command editor plain off"; check "it runs" "$(cat "$dir/log")" plain
  echo '{"restore_programs": false}' > "$dir/conf/config.json"; dies 3; check "the setting turns it off" "$(wc -l < "$dir/log")" 0
  start 'echo "[$OSC7577_TOKEN]" > "$HOME/three"'; check "then there is no secret either" "$(cat "$HOME/three")" "[]";;
*)
  where=$(command -v "$part") || { echo "     $part isn't here"; exit 0; }
  begin main "$where"; start "$dir/bin/editor plain 'a;b'"; for _ in $(seq 20); do [ -s "$dir/log" ] && break; sleep 0.5; done
  check "in $part it runs" "$(cat "$dir/log")" plain; sleep 0.5; dies 1; for _ in $(seq 40); do [ -s "$dir/log" ] && break; sleep 0.5; done
  check "in $part it comes back too" "$(cat "$dir/log")" "[[\"--again\", \"plain\", \"a;b\"], \"$dir/work dir\", \"yes\", 43]"
  : > "$dir/log"; direct breaks; c=$p; direct plain; a=$p; dies 1; for _ in $(seq 40); do grep -q again "$dir/log" && break; sleep 0.5; done; sleep 1
  check "in $part the first program of a pane too" "$(grep -c '"--again", "plain"\]' "$dir/log")" 1
  r send "$a" --key C-c; sleep 1.5; case $part in pwsh) check "in $part its shell stays" "$(there "$a")" 1;; *) check "in $part its pane closes with it" "$(there "$a")" 0;; esac
  for _ in $(seq 20); do r capture "$c" --scrollback | grep -q "can't start" && break; sleep 0.5; done; sleep 1; r wait "$c" --until free --timeout 20 >/dev/null; r send "$c" "cd $HOME" --enter; sleep 1.5
  check "in $part there is a shell when it can't be started" "$(r pane ls --all --json | grep -o "\"pane\":${c#%},[^}]*")" "\"cwd\":\"$HOME\"";;
esac
exit $bad
