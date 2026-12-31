#!/usr/bin/env bash
# The window on macOS: it opens, takes keys, shortcuts, pastes and shows them. The terminal it runs in
# must be allowed to control the computer and record the screen.
# Usage: scripts/mac.sh bin/ttb [folder for pictures] [folder with the packages]
set -uo pipefail
t=$(realpath "$1"); pics=${2:-}; dist=${3:+$(realpath "$3")}; dir=$(cd "$(mktemp -d)" && pwd -P); chmod 700 "$dir"
[ -n "$pics" ] && mkdir -p "$pics"
export TTB_SOCKET="$dir/s.sock" SHELL=/bin/sh TTB_CONFIG_DIR="$dir/conf" TTB_UPDATE_URL=file:///nowhere
win= app= there=
trap '"$t" server stop >/dev/null 2>&1; kill $win $app 2>/dev/null; rm -rf "$dir"; [ -n "$there" ] && rm -rf "$there"' EXIT
bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
events() { timeout 20 osascript -e "tell application \"System Events\" to $1" 2>&1; }
text() { events "keystroke \"$1\""; }
line() { text "$1"; events 'key code 36'; sleep "${2:-0.6}"; }
shot() { [ -n "$pics" ] && timeout 20 screencapture -x "$pics/$1.png"; }
# Mouse events, in points from the window's top left: kind (1 down, 2 up, 5 move, 6 drag), x, y.
mouse() { timeout 20 osascript -l JavaScript - "$@" <<'J' 2>&1
ObjC.import('CoreGraphics'); ObjC.import('unistd')
function run(a) {
  const p = Application('System Events').processes['ttb'].windows[0].position()
  for (let i = 0; i + 2 < a.length; i += 3) {
    const e = $.CGEventCreateMouseEvent($(), +a[i], { x: p[0] + +a[i + 1], y: p[1] + +a[i + 2] }, 0)
    $.CGEventPost(0, e); $.usleep(60000)
  }
}
J
}
panes() { "$t" pane ls --json | grep -o '"pane":[0-9]*' | cut -d: -f2; }
all() { for q in $(panes); do "$t" capture "%$q"; done; }
"$t" window >"$dir/win.log" 2>&1 & win=$!
sleep 4
check "the window stays open" "$(kill -0 $win 2>&1 && echo up; cat "$dir/win.log")" up
shot first
line 'echo typed-$((40+2)) é'
check "typed keys reach the shell" "$(all)" typed-42
line 'printf \"\\033[1;32mgreen\\033[0m \\033[44m blue \\033[0m 漢字 ⌘ \\n\"'
printf '\360\237\230\200 \360\237\221\251\342\200\215\360\237\222\273 \360\237\207\247\360\237\207\267 \342\234\205 end\n' > "$dir/emoji"
line "cat $dir/emoji"
shot text
printf 'echo pasted-%s' x | pbcopy
events 'keystroke "v" using command down'; sleep 0.6
check "cmd-v pastes" "$(all)" 'echo pasted-x'
events 'key code 36'; sleep 0.4
# A screenshot is a TIFF there; `cat` stands in for the agent.
echo iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg== | base64 -d > "$dir/one.png"
sips -s format tiff -z 30 40 "$dir/one.png" --out "$dir/one.tiff" >/dev/null; osascript -e "set the clipboard to (read (POSIX file \"$dir/one.tiff\") as TIFF picture)"
says() { echo "{\"hook_event_name\":\"$1\",\"session_id\":\"m1\"}" | TTB_PANE=$(panes | head -1) "$t" hook claude; }
says UserPromptSubmit; line "cat > $dir/said"; events 'keystroke "v" using command down'; sleep 1.5; events 'key code 36'; sleep 0.3; events 'keystroke "d" using control down'; sleep 0.5; says SessionEnd
f=$(tr -d " '\n" < "$dir/said"); check "a picture is pasted to an agent as a file" "$(file -b "$f") $f" "PNG image data, 40 x 30"; printf none | pbcopy
events 'keystroke "d" using command down'; sleep 1
check "cmd-d splits" "$("$t" ls --json)" '"Split"'
events 'keystroke "t" using command down'; sleep 1
check "cmd-t makes a tab" "$(panes | wc -l | tr -d ' ')" 3
events 'keystroke "1" using command down'; sleep 0.6
events 'key code 14 using option down'; text e; sleep 0.5
check "an accent key and a letter make one" "$(all)" é
events 'keystroke "u" using control down'; sleep 0.3
line 'cat -v'; events 'key code 123'; events 'key code 122'; events 'key code 36'; sleep 0.4
check "arrows and function keys" "$(all)" '^[[D^[OP'
events 'keystroke "c" using control down'; sleep 0.3
events 'keystroke "p" using command down'; sleep 0.5; text theme; sleep 0.4; shot search; events 'key code 36'; sleep 1; text nord; sleep 1; shot themes; events 'key code 36'
for _ in $(seq 20); do grep -q '"nord"' "$dir/conf/config.json" 2>/dev/null && break; sleep 0.25; done
check "search everywhere changes the theme" "$(cat "$dir/conf/config.json")" '"theme_preset": "nord"'
events 'keystroke "," using command down'; sleep 0.8; shot settings; events 'key code 53'; sleep 0.3
line 'echo copy-me'; events 'keystroke "a" using command down'; events 'keystroke "c" using command down'; sleep 0.5
check "cmd-c copies" "$(pbpaste)" copy-me
line 'clear; echo word-one two'; "$t" capture "%$(panes | sed -n 2p)" >/dev/null
printf none | pbcopy
# The first row of the pane that has the keyboard, from its second word on.
mouse 5 667 45 1 667 45 6 720 45 6 800 45 2 800 45; sleep 0.4; shot selected; events 'keystroke "c" using command down'; sleep 0.5
check "the mouse selects" "$(pbpaste)" two
# The second tab, below the name of the project, its branch and the first tab, each 32 high.
mouse 5 120 146 1 120 146 2 120 146; sleep 0.8
check "a click goes to the other tab" "$("$t" ls --json | grep -o '"active_tab":[0-9]*' | head -1)" ':1'
events 'keystroke "1" using command down'; sleep 0.4
# A screen reader's view, asked twice: the first question says that something listens.
if [ -n "$win" ]; then
    reader() { timeout 25 osascript -l JavaScript "$(dirname "$0")/reader.js" "$win" "$@" 2>&1; }
    reader >/dev/null; sleep 0.8; all=$(reader); echo "$all" | cut -c1-160 | head -30
    check "a reader finds the tabs" "$all" "AXList 'Tabs'"; check "and the terminal with its text" "$all" "AXTextArea"
    n=$(panes | wc -l); events 'keystroke "p" using command down'; sleep 0.5; text 'new tab'; sleep 0.6
    check "the search and its rows" "$(reader)" "AXButton 'New Tab"
    reader 'New Tab'; sleep 1.2; check "a press does what a click does" "$(($(panes | wc -l) - n))" 1; events 'keystroke "w" using command down'; sleep 0.8; events 'key code 36'; sleep 0.5
    echo "panes: $n, $(panes | wc -l)"; events 'keystroke "1" using command down'; sleep 0.4
fi
check "there is a menu bar" "$(events 'get name of menu bar items of menu bar 1 of process "ttb"')" Terminal
size() { "$t" pane ls --json | grep -o '"cols":[0-9]*' | head -1; }
was=$(size); events 'tell process "ttb" to set size of window 1 to {1200, 700}'; sleep 1.2
check "a new size reaches the shell" "$([ "$(size)" != "$was" ] && echo "yes" || echo "$was $(size)")" yes
shot end
# A real input method: Pinyin, which every Mac has.
cat > "$dir/source.swift" <<'W'
import Carbon
let want = CommandLine.arguments[1]
let all = TISCreateInputSourceList(nil, true).takeRetainedValue() as! [TISInputSource]
func name(_ s: TISInputSource) -> String { Unmanaged<CFString>.fromOpaque(TISGetInputSourceProperty(s, kTISPropertyInputSourceID)!).takeUnretainedValue() as String }
for s in all where want.hasPrefix(name(s)) { print(name(s), TISEnableInputSource(s), TISSelectInputSource(s)) }
print("now", name(TISCopyCurrentKeyboardInputSource().takeRetainedValue()))
W
timeout 60 swiftc -o "$dir/source" "$dir/source.swift" 2>&1 | grep error; was=$("$dir/source" none | sed 's/now //')
"$dir/source" com.apple.inputmethod.SCIM.ITABC; sleep 2
# Chosen by a program without a window, it only counts once another application was in front.
open -a Finder; sleep 2; timeout 20 osascript -e 'tell application "Finder" to close every window' >/dev/null 2>&1
osascript -e 'tell application "System Events" to set frontmost of process "ttb" to true' >/dev/null 2>&1; sleep 1.5
events 'keystroke "u" using control down'; text nihao; sleep 1.5; shot pinyin; got=$(all); events 'key code 49'; sleep 1; shot pinyin-chosen
[[ "$got" == *nihao* ]] && echo "typed before it was chosen"
check "an input method gives Chinese" "$(all)" 你好
"$dir/source" "$was"; events 'keystroke "u" using control down'; sleep 0.5
# A file out of Finder.
mkdir "$dir/drag"; echo x > "$dir/drag/dropped-file.txt"
# Just after the input method changes, a small window without a name is the program's first. While it
# goes away, the other can't be reached for a moment.
for _ in $(seq 20); do
    events 'set position of window "ttb" of process "ttb" to {0, 30}' >/dev/null; events 'set size of window "ttb" of process "ttb" to {620, 420}' >/dev/null; sleep 0.5
    at=$(events 'get {position, size} of window "ttb" of process "ttb"'); [ "$at" = "0, 30, 620, 420" ] && break
done
check "the window goes to a corner" "$at" "0, 30, 620, 420"
timeout 30 osascript -e 'tell application "Finder"' -e 'activate' -e "open (POSIX file \"$dir/drag\" as alias)" -e 'delay 1' -e 'set w to front Finder window' -e 'set toolbar visible of w to false' -e 'set statusbar visible of w to false' -e 'set current view of w to icon view' -e 'set bounds of w to {640, 420, 1010, 720}' -e 'set position of item 1 of (POSIX file "'"$dir/drag"'" as alias) to {120, 90}' -e 'delay 1' -e 'get bounds of w' -e 'end tell' 2>&1
sleep 1; shot drag-before
timeout 30 osascript -l JavaScript - 760 540 420 200 <<'J' 2>&1
ObjC.import('CoreGraphics'); ObjC.import('unistd')
function run(a) {
  const [x0, y0, x1, y1] = a.map(Number), go = (k, x, y) => { $.CGEventPost(0, $.CGEventCreateMouseEvent($(), k, { x, y }, 0)); $.usleep(40000) }
  go(5, x0, y0); $.usleep(900000); go(1, x0, y0); $.usleep(400000)
  for (let i = 1; i <= 30; i++) go(6, x0 + (x1 - x0) * i / 30, y0 + (y1 - y0) * i / 30)
  $.usleep(600000); go(6, x1 + 2, y1); $.usleep(300000); go(2, x1 + 2, y1)
}
J
sleep 1.5; shot drag-after
check "a file dragged out of Finder leaves its path" "$(all)" dropped-file.txt
osascript -e 'tell application "Finder" to close every window' >/dev/null 2>&1; osascript -e 'tell application "System Events" to set frontmost of process "ttb" to true' >/dev/null 2>&1; sleep 0.5; events 'keystroke "u" using control down'; sleep 0.3
# What is dragged inside the window: a tab, back with Escape and before another one, and a file into a folder.
events 'set size of window "ttb" of process "ttb" to {1150, 700}' >/dev/null; mkdir -p "$dir/tree/into"; echo kept > "$dir/tree/kept.txt"; echo out > "$dir/tree/out.txt"
order() { "$t" tab ls --json | grep -o '"id":[0-9]*' | cut -d: -f2 | tr '\n' ' '; }
# The middle of what a reader finds by its name, on the screen, and going from one place to another with the button down.
spot() { reader | grep -m1 "'$1" | sed 's/.* @//' | awk -F'[ ,]' '{ printf "%d %d", $1 + $3 / 2, $2 + $4 / 2 }'; }
pull() { timeout 20 osascript -l JavaScript - "$@" <<'J' 2>&1
ObjC.import('CoreGraphics'); ObjC.import('unistd')
function run(a) {
  const [x0, y0, x1, y1] = a.map(Number), go = (k, x, y) => { $.CGEventPost(0, $.CGEventCreateMouseEvent($(), k, { x, y }, 0)); $.usleep(40000) }
  go(5, x0, y0); $.usleep(900000); go(1, x0, y0); $.usleep(300000)
  for (let i = 1; i <= 15; i++) go(6, x0 + (x1 - x0) * i / 15, y0 + (y1 - y0) * i / 15)
  $.usleep(500000)
}
J
}
up() { timeout 20 osascript -l JavaScript -e "ObjC.import('CoreGraphics'); \$.CGEventPost(0, \$.CGEventCreateMouseEvent(\$(), 2, { x: $1, y: $2 }, 0))" >/dev/null 2>&1; sleep 1; }
ids=($(order)); "$t" tab rename "${ids[0]}" Alpha >/dev/null; "$t" tab rename "${ids[1]}" Beta >/dev/null; sleep 1.5; was=$(order)
a=($(spot Alpha)); b=($(spot Beta)); echo "Alpha at ${a[*]}, Beta at ${b[*]}"
pull "${b[@]}" $((a[0] + 20)) $((a[1] - 10)); shot drag-tab; events 'key code 53'; sleep 0.4; shot drag-tab-back; up $((a[0] + 20)) $((a[1] - 10)); check "Escape puts a dragged tab back" "$(order)" "$was"
pull "${b[@]}" $((a[0] + 20)) $((a[1] - 10)); up $((a[0] + 20)) $((a[1] - 10)); check "a tab is dragged before another" "$(order)" "${ids[1]} ${ids[0]} "
# Held over a tab for three seconds: that one opens, and what is held goes beside its pane; a tab, and then the split it became.
front() { "$t" ls --json | grep -o '"active_tab":[0-9]*' | head -1 | cut -d: -f2; }
home() { "$t" pane ls --json | grep -o '"pane":[0-9]*\|"tab":[0-9]*' | cut -d: -f2 | paste -d' ' - - | awk -v p="$1" '$1 == p { print $2 }'; }
wide() { "$t" pane ls --json | grep -o '"pane":[0-9]*\|"cols":[0-9]*' | cut -d: -f2 | paste -d' ' - - | awk -v p="$1" '$1 == p { print $2 }'; }
# The button stays down on the way.
on() { timeout 20 osascript -l JavaScript -e "ObjC.import('CoreGraphics'); ObjC.import('unistd'); for (let i = 1; i <= 10; i++) { \$.CGEventPost(0, \$.CGEventCreateMouseEvent(\$(), 6, { x: $1 + ($3 - $1) * i / 10, y: $2 + ($4 - $2) * i / 10 }, 0)); \$.usleep(40000) }" >/dev/null 2>&1; sleep 0.5; }
"$t" tab new >/dev/null; sleep 0.8; c=$(order | awk '{ print $NF }'); cp=$(panes | sort -n | tail -1); "$t" tab rename "$c" Gamma >/dev/null; "$t" tab new >/dev/null; sleep 0.8; d=$(order | awk '{ print $NF }'); dp=$(panes | sort -n | tail -1); "$t" tab rename "$d" Delta >/dev/null; sleep 1.5; was=$(order); full=$(wide "$cp")
b=($(spot Beta)); g=($(spot Gamma)); e=($(spot Delta)); area=($(reader | grep -m1 AXTextArea | sed 's/.* @//; s/[, ]/ /g')); echo "Beta at ${b[*]}, Gamma at ${g[*]}, Delta at ${e[*]}, panes at ${area[*]}, $full wide"
pull "${e[@]}" "${g[@]}"; check "a moment over a tab opens nothing" "= $(front)" "= $d"; sleep 3.2; shot linger-tab; check "three seconds over a tab open it" "= $(front)" "= $c"
events 'key code 53'; sleep 0.8; shot linger-tab-back; check "Escape brings back the tab from before" "= $(front) $(order)" "= $d $was"; up "${g[@]}"
pull "${e[@]}" "${g[@]}"; sleep 3.2; up "${g[@]}"; shot linger-tab-after; check "a tab goes into the split of another" "$(home "$dp") $(order)" "$c ${was% "$d" }"
halves() { local x y; x=$(wide "$cp"); y=$(wide "$dp"); if ((x + y + 1 >= full - 2 && x + y <= full && x - y <= 2 && y - x <= 2)); then echo halves; else echo "$x and $y of $full"; fi; }
check "both get half of the room" "$(halves)" halves
# The grip in the middle of the right one's top row.
r=($((area[0] + 16 + (area[2] - 16) * 3 / 4)) $((area[1] + 15)))
pull "${r[@]}" "${b[@]}"; sleep 3.2; shot linger-split; check "a split opens a tab too" "= $(front)" "= ${ids[1]}"; up "${b[@]}"; shot linger-split-after; check "and goes into it" "= $(home "$dp")" "= ${ids[1]}"; "$t" tab select "$c" >/dev/null; sleep 1; shot linger-left; check "the one it left has all the room again" "= $(wide "$cp") =" "= $full ="; "$t" tab select "${ids[1]}" >/dev/null; sleep 1
# And back, let go of over the left half of the pane there.
pull "${r[@]}" "${g[@]}"; sleep 3.2; x=$((area[0] + area[2] / 8)); y=$((area[1] + area[3] / 2)); on "${g[@]}" "$x" "$y"; shot linger-side; up "$x" "$y"; shot linger-side-after; check "it lands beside the pane it is let go of on" "$(home "$dp") $(halves)" "$c halves"
"$t" tab close "$c" >/dev/null; sleep 1; check "the other tabs are as they were" "= $(order)" "= ${ids[1]} ${ids[0]} "
"$t" tab new --cwd "$dir/tree" >/dev/null; sleep 1.5; events 'keystroke "e" using {command down, shift down}'; sleep 2
a=($(spot kept.txt)); b=($(spot '▸ into')); echo "kept.txt at ${a[*]}, into at ${b[*]}"
pull "${a[@]}" "${b[@]}"; shot drag-file; up "${b[@]}"; sleep 1; shot drag-file-after; check "a file is dragged into a folder" "$(cat "$dir/tree/into/kept.txt" 2>&1) [$(ls "$dir/tree" | tr '\n' ' ')]" "kept [into kept.txt out.txt ]"
# Out to the Finder, below this window.
events 'set size of window "ttb" of process "ttb" to {1000, 380}' >/dev/null
timeout 30 osascript -e 'tell application "Finder"' -e "open (POSIX file \"$dir/drag\" as alias)" -e 'delay 1' -e 'set bounds of front Finder window to {200, 430, 700, 700}' -e 'end tell' 2>&1; sleep 1
events 'set frontmost of process "ttb" to true' >/dev/null; sleep 1; a=($(spot out.txt)); echo "out.txt at ${a[*]}"
pull "${a[@]}" 600 620; shot drag-out; up 600 620; sleep 1; shot drag-out-after; check "a file is dragged out to the Finder" "$(cat "$dir/drag/out.txt" 2>&1)" out
osascript -e 'tell application "Finder" to close every window' >/dev/null 2>&1; events 'set frontmost of process "ttb" to true' >/dev/null; sleep 1
# Clicks and drags in texts: columns and rows of the pane in front. Presses so often at one place, drags to another; a last 1 holds Cmd.
events 'set size of window "ttb" of process "ttb" to {1000, 600}' >/dev/null; sleep 1; mkdir -p "$dir/tree/far"; echo from-given > "$dir/tree/far/given.txt"
# The keys go from the tree back to the terminal.
events 'key code 53'; sleep 0.5; "$t" tab new --cwd "$dir/tree" >/dev/null; sleep 1.5
taps() { timeout 20 osascript -l JavaScript - "$@" <<'J' 2>&1
ObjC.import('CoreGraphics'); ObjC.import('unistd')
function run(a) {
  const [x0, y0, n, x1, y1, cmd] = a.map(Number)
  const go = (k, x, y) => { const e = $.CGEventCreateMouseEvent($(), k, { x, y }, 0); if (cmd) $.CGEventSetFlags(e, 0x100000); $.CGEventPost(0, e); $.usleep(40000) }
  go(5, x0, y0); $.usleep(700000)
  for (let i = 1; i < n; i++) { go(1, x0, y0); go(2, x0, y0) }
  go(1, x0, y0)
  if (x0 !== x1 || y0 !== y1) for (let i = 1; i <= 8; i++) go(6, x0 + (x1 - x0) * i / 8, y0 + (y1 - y0) * i / 8)
  $.usleep(300000); go(2, x1, y1)
}
J
}
# What the terminal shows has several lines; its place is at the end of the last.
area=($(reader | awk '/AXTextArea .Terminal/ { f = 1 } f && / @[0-9]+,[0-9]+ [0-9]+,[0-9]+$/ { sub(/.* @/, ""); gsub(/,/, " "); print; exit }')); c=$(wide "$(panes | sort -n | tail -1)"); echo "the pane is at ${area[*]}, $c wide"
px() { echo $((area[0] + 8 + $1 * (area[2] - 8) / c + 4)); }; py() { echo $((area[1] + 15 + $1 * 18)); }
line "clear; echo 'word-one two'; echo 'three four'"; printf none | pbcopy
taps "$(px 10)" "$(py 0)" 2 "$(px 3)" "$(py 0)"; sleep 0.4; shot pull-words; events 'keystroke "c" using command down'; sleep 0.5; check "two clicks and a drag take whole words" "[$(pbpaste)]" "[word-one two]"
printf none | pbcopy; taps "$(px 10)" "$(py 0)" 3 "$(px 2)" "$(py 1)"; sleep 0.4; shot pull-lines; events 'keystroke "c" using command down'; sleep 0.5; check "three and a drag take whole lines" "$(pbpaste)" $'word-one two\nthree four'
events 'keystroke "p" using command down'; sleep 0.6; text 'iiii mmmm'; sleep 0.6; f=($(reader | grep -m1 AXTextField | sed 's/.* @//; s/[, ]/ /g')); echo "the field is at ${f[*]}"
taps $((f[0] + f[2] / 2)) $((f[1] + f[3] / 2)) 3 $((f[0] + f[2] / 2 - 30)) $((f[1] + f[3] / 2)); shot pull-field; text zz; sleep 0.5; check "three clicks and a drag take all of a field" "$(reader | grep -m1 AXTextField)" "= zz @"; events 'key code 53'; sleep 0.5
line "clear; echo 'Run(T=./far; go)'"; events 'key down command'; taps "$(px 8)" "$(py 0)" 1 "$(px 8)" "$(py 0)" 1; events 'key up command'; sleep 1.5; shot given-folder; check "cmd-click shows a folder that a variable gets" "$(reader)" "'▾ far"
events 'key code 53'; sleep 0.5; line "clear; echo 'Run(S=./far/given.txt; go)'"; events 'key down command'; taps "$(px 12)" "$(py 0)" 1 "$(px 12)" "$(py 0)" 1; events 'key up command'; sleep 1.5; shot given-file; check "and opens a file" "$(reader)" "from-given"; events 'key code 53'; sleep 0.5
for _ in 1 2; do "$t" tab close "$(order | awk '{ print $NF }')" >/dev/null; sleep 1; done
events 'keystroke "q" using command down'; sleep 1.5
check "cmd-q closes the window and keeps the shells" "$(kill -0 $win 2>/dev/null || echo gone; panes | wc -l)" gone
cat "$dir/win.log"
if [ -n "$dist" ]; then
    (cd "$dir" && unzip -q "$dist"/ttb-*-macos-*.app.zip)
    # The system takes a program for scripts and addresses only from where programs are kept.
    there="$HOME/Applications/ttb-check-$$"; mkdir -p "$there"; mv "$dir/ttb.app" "$there/"
    "$t" server stop >/dev/null 2>&1
    # As the Finder opens it, with only the variables of this check.
    open -n --stderr "$dir/app.log" --env "TTB_SOCKET=$TTB_SOCKET" --env "TTB_CONFIG_DIR=$TTB_CONFIG_DIR" --env "TTB_UPDATE_URL=$TTB_UPDATE_URL" --env SHELL=/bin/zsh "$there/ttb.app"
    for _ in $(seq 20); do app=$(pgrep -f "$there/ttb.app/Contents/MacOS/ttb window" | head -1); [ -n "$app" ] && break; sleep 0.5; done
    sleep 3; line 'echo app-$((40+2)) $LANG $PWD; shopt 2>/dev/null; [[ -o login ]] && echo logged-in' 1
    check "ttb.app opens a window at home" "$(all)" "app-42 en_US.UTF-8 $HOME"
    check "with a login shell" "$(all)" $'\nlogged-in'
    shot app
    # What the Finder and other programs hand over.
    printf '#!/bin/sh\necho script-$((20+3)) in "$PWD"\n' > "$dir/go.command"; chmod +x "$dir/go.command"
    open -a "$there/ttb.app" "$dir/go.command"; sleep 3; check "a script opened with it runs" "$(all)" "script-23"
    mkdir "$dir/a place"; open -a "$there/ttb.app" "$dir/a place"; sleep 2; check "a folder opens as a tab" "$("$t" tab ls --json)" '"label":"a place"'
    open -a "$there/ttb.app" "x-man-page://3/printf"; sleep 3; check "a page of the manual" "$(all)" "PRINTF(3)"
    n=$(panes | wc -l); open -a "$there/ttb.app" "ssh://-oProxyCommand=touch"; sleep 2; check "an address that is no machine opens nothing" "$(panes | wc -l)" "$n"
    open -a "$there/ttb.app" "ssh://nobody@localhost:1"; sleep 1; seen=$(ps -axo command | grep '[s]sh.*-p 1 nobody@localhost'; "$t" tab ls --json; all); check "a machine" "$seen" "localhost"
    events 'keystroke "p" using command down'; sleep 0.6; text 'default terminal'; sleep 0.6; events 'key code 36'; sleep 1; shot default; sleep 1
    defaults read com.apple.LaunchServices/com.apple.launchservices.secure LSHandlers 2>/dev/null | grep -B4 -A4 -i 'ssh\|x-man\|ttb' | head -40
    check "it can be the default terminal" "$(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.URLForApplicationToOpenURL($.NSURL.URLWithString("ssh://box")).path.js' 2>&1)" "ttb.app"
    # A notification of a tab that isn't in front, and a click on it.
    first=$(panes | head -1); "$t" send "%$first" "printf '\\033]777;notify;ttb;look here\\007'" --enter; sleep 2.5; shot notice
    osascript -e 'tell application "System Events" to tell process "NotificationCenter" to get entire contents of windows' 2>&1 | cut -c1-900
    # Closed, it stays in the Dock and the menu bar, and opens again.
    shown() { "$t" ls --json | grep -o '"clients":\["window"\]' || echo none; }
    osascript -e 'tell application "System Events" to set frontmost of (first process whose unix id is '"$app"') to true' 2>&1; sleep 0.6
    events 'keystroke "w" using {command down, shift down}'; sleep 2; check "closed, the app stays without a window" "$(shown) $(kill -0 $app 2>/dev/null && echo up)" "none up"
    kill -0 $app 2>/dev/null || { ls -t ~/Library/Logs/DiagnosticReports | head -3; f=$(ls -t ~/Library/Logs/DiagnosticReports/ttb* 2>/dev/null | head -1); [ -n "$f" ] && grep -E '"(type|signal|indicator|symbol|asi)"' "$f" | head -30 | cut -c1-200; }
    open -a "$there/ttb.app"; sleep 5; check "and opens one again" "$(shown)" window; was=$app; app=$(pgrep -f "$there/ttb.app/Contents/MacOS/ttb window" | tail -1); check "as a new program" "$(kill -0 $was 2>/dev/null || echo gone)" gone
    cat "$dir/app.log"; ps -axo pid,ppid,stat,command | grep '[t]tb59' | cut -c1-200
    [ -n "$app" ] || { timeout 8 "$there/ttb.app/Contents/MacOS/ttb" </dev/null 2>&1 | head -5; echo "by hand ${PIPESTATUS[0]}"; ls -t ~/Library/Logs/DiagnosticReports | head -3; log show --last 1m --style compact 2>/dev/null | grep -i ttb | tail -25 | cut -c1-260; }
fi
# A pane is a terminal of its own: the shell controls its jobs, and what is in front is known.
"$t" new "$dir" >/dev/null; q=%$("$t" pane ls --all --json | grep -o '"pane":[0-9]*' | cut -d: -f2 | sort -n | tail -1); sleep 2
"$t" send $q "sleep 77" --enter; sleep 1; check "a program has a group of its own, in front" "$(ps -axo pid,pgid,tpgid,command | awk '/[s]leep 77/{print ($1 == $2 && $2 == $3) ? "yes" : $0}')" yes
"$t" wait $q --until free --timeout 1 >/dev/null; check "the pane is busy" "$?" 124; "$t" send $q --key C-c; "$t" wait $q --until free --timeout 5 >/dev/null; check "ctrl-c ends it" "$? $(ps -axo command | grep -c '^[s]leep 77')" "0 0"
"$t" send $q "sleep 78" --enter; sleep 1; "$t" send $q --key C-z; sleep 1; "$t" send $q jobs --enter; sleep 1; check "ctrl-z suspends it" "$("$t" capture $q)" suspended; "$t" send $q "kill %1" --enter; sleep 1
printf '#!/bin/bash\nprintf "\\033]9;4;3;0\\007busy\\n"; read -r; printf "\\033]9;4;0;0\\007over\\n"; exec -a goose sleep 20\n' > "$dir/goose"; chmod +x "$dir/goose"
"$t" send $q "bash -c 'exec -a goose bash $dir/goose'" --enter; check "an agent is known without hooks" "$("$t" wait $q --until working --timeout 8 --json) $("$t" agents --json)" '"agent":"goose","status":"working"'; "$t" send $q --key C-c; sleep 1
# A program that freezes when its terminal goes away doesn't stay behind.
printf 'import os, signal, time\nsignal.signal(signal.SIGHUP, lambda *a: os.kill(os.getpid(), signal.SIGSTOP))\nprint("up", flush=True); time.sleep(60)\n' > "$dir/freezes"
"$t" send $q "python3 $dir/freezes" --enter; sleep 3; check "a program is there" "$("$t" capture $q)" up
"$t" pane close $q >/dev/null; sleep 3; check "and goes with its pane" "[$(ps -axo pid,ppid,pgid,tpgid,stat,command | grep "$dir/freezes" | grep -v grep)]" "[]"
check "a program that isn't there is said" "$("$t" run -- nothing-like-this 2>&1)" "nothing-like-this"
exit $bad
