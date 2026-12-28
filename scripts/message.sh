#!/usr/bin/env bash
# The box to write an agent a message in, through the terminal client. Usage: scripts/message.sh bin/ttb
set -uo pipefail
. "$(dirname "$0")/inside.sh"
mkdir -p "$dir/bin" src .claude/commands "$dir/home/.claude/skills/tidy"; echo x > src/main.rs; echo x > src/other.rs; echo x > .claude/commands/ship.md; git init -q -b main .
# Stands in for an agent: shows each line it is sent, and says where a paste begins and ends.
cat > "$dir/bin/claude" <<A
#!$(command -v python3)
import os, sys, termios, tty
tty.setraw(0); sys.stdout.write("\x1b[?2004hready\r\n"); sys.stdout.flush()
got = b""
while True:
    b = os.read(0, 4096)
    if not b or b == b"\x03": break
    got += b
    if got.endswith(b"\r") and not got.endswith(b"~\r") and b != b"\r": continue
    if b == b"\r":
        sys.stdout.write("GOT " + repr(got.decode()) + "\r\n"); sys.stdout.flush(); got = b""
A
chmod +x "$dir/bin/claude"
a=%$(inner pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
says() { TTB_SOCKET="$dir/in/s.sock" TTB_PANE=${a#%} "$t" hook claude <<<"$1"; sleep 0.5; }
pre M; check "without an agent there is nobody to write to" "$(screen)" "no agent runs"
key "$dir/bin/claude" --enter; sleep 0.5; says '{"hook_event_name":"UserPromptSubmit","session_id":"q1"}'
pre M; check "the box opens" "$(screen)" "Message to claude"
key 'first line'; key --key C-j; key 'read @oth'; s=$(screen); check "files are offered" "$s" "src/other.rs"; check "only those that fit" "$(grep -c 'src/main.rs' <<<"$s")" 0
key --key enter; check "enter takes one" "$(screen)" "read @src/other.rs"; key 'please'
key --key escape; check "escape puts it away" "$(screen | grep -c 'Message to')" 0; pre M; check "and keeps the text" "$(screen)" "read @src/other.rs please"
key --key enter; sleep 0.6; check "enter sends it in one piece, and then enter" "$(inner capture $a | tr -d '\n')" "GOT '\\x1b[200~first line\\rread @src/other.rs please\\x1b[201~\\r'"
pre M; check "the next one is empty" "$(screen | grep -c 'please.*│$')" 0; key '/sh'; check "a command of the project" "$(screen)" "ship"; key --key tab; check "is taken with tab" "$(screen)" "/ship"
outer send $p --key C-u; sleep 0.3; key '/ti'; check "and a skill from home" "$(screen)" "tidy  yours"; outer send $p --key C-u; key '/compa'; check "and its own" "$(screen)" "compact"; key --key escape; outer send $p --key C-u; sleep 0.2
key 'half a thought'; says '{"hook_event_name":"PermissionRequest","session_id":"q1","tool_name":"Bash","tool_input":{"command":"ls"}}'
s=$(screen); check "it steps aside when the agent asks" "$(grep -c 'Message to' <<<"$s") $s" "0 "; check "and says so" "$s" "your message is kept"
pre M; check "it doesn't open over a question" "$(screen)" "answer that first"
says '{"hook_event_name":"PostToolUse","session_id":"q1"}'; pre M; check "afterwards the text is still there" "$(screen)" "half a thought"
# A right click reaches the agent from the pane beside it, and from Files.
key --key escape; pre %; sleep 0.8; key 'clear; echo pick-this' --enter; sleep 0.4
# The last place on the screen that has a text; presses with a button there, and drags over it.
find() { local at before; at=$(screen | grep -n -- "$1" | tail -1); y=${at%%:*}; before=${at#*:}; before=${before%"$1"*}; x=$((${#before} + 1)); }
m() { outer send $p $'\e[<'"$1;$2;$3$4"; sleep 0.2; }
find pick-this; m 0 $x $y M; m 32 $((x + 4)) $y M; m 32 $((x + 8)) $y M; m 0 $((x + 8)) $y m; m 2 $((x + 2)) $y M; m 2 $((x + 2)) $y m; sleep 0.4
check "a right click offers the selection to the agent" "$(screen)" "Send Selection to Agent"; key 'send selection' --enter; sleep 0.5; inner send $a --key enter; sleep 0.4
check "that is in the pane beside it" "$(inner capture $a | tr -d '\n')" "pick-this"
pre e; sleep 0.6; find src; m 2 $((x + 1)) $y M; m 2 $((x + 1)) $y m; sleep 0.4; check "a folder in Files too" "$(screen)" "Give to Agent"
key 'give to' --enter; sleep 0.6; inner send $a --key enter; sleep 0.4; check "as its path" "$(inner capture $a | tr -d '\n')" "@src "
exit $bad
