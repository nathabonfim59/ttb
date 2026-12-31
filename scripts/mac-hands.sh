# For the checks of the window on macOS: a ttb of its own, its keys, its mouse and what a screen reader finds.
# Sourced with the program, a folder for pictures and one with the packages as arguments.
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
reader() { timeout 25 osascript -l JavaScript "$(dirname "${BASH_SOURCE[0]}")/reader.js" "$win" "$@" 2>&1; }
# The middle of what a reader finds by its name, on the screen.
spot() { reader | grep -m1 "'$1" | sed 's/.* @//' | awk -F'[ ,]' '{ printf "%d %d", $1 + $3 / 2, $2 + $4 / 2 }'; }
