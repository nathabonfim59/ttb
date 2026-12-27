#!/usr/bin/env bash
# Names in a file: where the cursor is, a look at each before going there, those of the project, and
# the tree showing a file of another project. Usage: scripts/names.sh bin/ttb
set -uo pipefail
here=$(dirname "$(realpath "$0")"); . "$here/inside.sh"
soon() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
gone() { for _ in $(seq 25); do s=$(screen); [[ "$s" != *"$2"* ]] && break; sleep 0.2; done; if [[ "$s" == *"$2"* ]]; then check "$1" "$s" "no $2"; else check "$1" ok ok; fi; }
act() { pre ' '; key "$1"; sleep 0.3; key --enter; sleep 0.5; }
git init -q .; { echo 'struct Disc;'; echo 'impl Shape for Disc {'; echo '    fn area(&self) -> f64 {'; echo '        1.0'; echo '    }'; echo '}'; for i in $(seq 90); do echo "// line $i"; done; echo 'fn far_away() {'; echo '    let x = 1;'; echo '}'; } > shape.rs; git add .; git commit -qm one
act 'go to file'; key 'shape.rs:4'; sleep 0.4; key --enter; soon "the names around the cursor" "impl Shape for Disc › area   4:1 "
key $'\x14'; soon "the list of names" "Go to name"; key 'far'; soon "the one picked shows already" "let x = 1"; key --key escape; sleep 0.4; gone "leaving goes back" "let x = 1"; check "to the same line" "$(screen | tail -1)" " 4:1 "
key $'\x14'; sleep 0.4; key 'far'; sleep 0.4; key --enter; soon "enter goes there" "far_away   97:1 "
mkdir -p "$dir/else/lib"; git init -q "$dir/else"; echo hello > "$dir/else/lib/note.txt"; echo x > "$dir/else/beside.txt"; printf 'see %s\n' "$dir/else/lib/note.txt" > ref
key --key escape; sleep 0.3; key 'clear; cat ref'; key --enter; sleep 0.6; key $'\e[<16;34;1M'; key $'\e[<16;34;1m'; soon "a file of another project" "hello"
act 'show in files'; soon "its project is in the tree" "beside.txt"; check "unfolded to the file" "$(screen)" "note.txt"
key --key escape; sleep 0.3; key --key escape; sleep 0.3; gone "with the terminal in front the tree follows the shell" "beside.txt"
exit $bad
