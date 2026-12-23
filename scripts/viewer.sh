#!/usr/bin/env bash
# Pictures and diagrams in the document view, through the terminal client.
# Usage: scripts/viewer.sh bin/ttb59
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/docs" "$dir/conf"; export SHELL=/bin/sh TTB59_CONFIG_DIR="$dir/conf"
outer() { TTB59_SOCKET="$dir/out/s.sock" timeout 20 "$t" "$@" 2>&1; }
inner() { TTB59_SOCKET="$dir/in/s.sock" timeout 20 "$t" "$@" 2>&1; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; echo '{"sidebar_collapsed": true, "document_layout": "fill"}' > "$dir/conf/config.json"
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
python3 -I - "$dir/docs" <<'P'
import struct, sys, zlib
def chunk(k, d): return struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d))
w, h = 120, 80
raw = b"".join(b"\0" + b"\xff\x20\x40" * w for _ in range(h))
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
open(sys.argv[1] + "/a.png", "wb").write(png)
open(sys.argv[1] + "/b.md", "w").write("# Plan\n\n```mermaid\ngraph LR\n  A[Start here] --> B{Is it ok}\n  B -->|yes| C[Ship it]\n```\n\nAfter it.\n\n```mermaid\nnot a diagram\n```\n")
open(sys.argv[1] + "/c.svg", "w").write('<svg xmlns="http://www.w3.org/2000/svg" width="60" height="40"><rect width="60" height="40" fill="#00aa00"/></svg>\n')
open(sys.argv[1] + "/d.png", "wb").write(b"\x89PNG broken")
open(sys.argv[1] + "/e.md", "w").write("# Shots\n\n![one of them](a.png)\n\n![not there](gone.png)\n\nbelow\n")
P
outer new /tmp >/dev/null
p=%$(outer pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
screen() { outer capture $p; }
key() { outer send $p "$@"; sleep 0.35; }
key "cd $dir/docs; env -u TTB59_PANE -u TTB59_WS TTB59_SOCKET=$dir/in/s.sock $t" --enter; sleep 1.3
# Opens the file so many rows down the Files page.
open() { key --key escape; key --key C-b; key e; for _ in $(seq "$1"); do outer send $p --key down; done; sleep 0.3; key --key enter; sleep 0.3; }
key --key C-b; key e; key --key enter; sleep 0.3
check "a picture opens as one" "$(screen)" "a.png  PNG  120 × 80"
check "drawn in half blocks" "$(screen)" "▀▀▀▀▀▀▀▀▀▀"
key --key C-o; check "and as bytes" "$(screen)" "89 50 4e 47"
key --key C-o; check "and back" "$(screen)" "120 × 80"
open 1; key --key C-o
check "a diagram is drawn between the text" "$(screen)" "Start here"
check "its edges are named" "$(screen)" "yes"
check "the text around it stays" "$(screen)" "After it."
check "no code of the drawn one is left" "$(screen | grep -c 'graph LR')" 0
key d; s=$(screen); check "d shows a diagram by itself" "$s" "fit  + larger"; for _ in 1 2 3 4 5 6; do key --key right; done; check "that is moved over with the arrows" "$(screen)" "Ship it"; check "without the text around it" "$(echo "$s" | grep -c 'After it')" 0
key --key escape; s=$(screen); check "Escape goes back to the page" "$s" "After it."; check "with the diagram in it" "$s" "Start here"
open 2; check "a drawing opens as a picture" "$(screen)" "▀▀▀▀▀▀"
key --key C-o; check "with its text behind it" "$(screen)" '<svg xmlns'
open 3; check "a broken picture is shown as bytes" "$(screen)" "50 4e 47 20 62 72"
open 4; key --key C-o; s=$(screen); check "a page shows the picture beside it" "$s" "▀▀▀▀▀▀"; check "in place of its name" "$(echo "$s" | grep -c "one of them")" 0; check "but names one that is missing" "$s" "not there"
exit $bad
