#!/usr/bin/env bash
# Copies in the tree of a workspace on another machine: they are made there, take as long as they need, and
# hold up nothing. The other machine is a stand-in ssh whose cp is slow. Usage: scripts/apart.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); real=$(realpath "$1"); fake=$(mktemp -d); chmod 700 "$fake"; mkdir -m 700 "$fake/bin" "$fake/far" "$fake/there" "$fake/tmp" "$fake/w"
cat > "$fake/bin/ssh" <<S
#!/bin/bash
[ "\$1" = -G ] && exit 0
[ "\$1" = -S ] && exit 1
case "\${@: -1}" in *bridge*) TTB_SOCKET="$fake/far/s.sock" exec "$real" server bridge;; *) exit 1;; esac
S
# Only the other machine has this one.
printf '#!/bin/sh\necho "$@" >> "%s/copied"\n[ -e "%s/slow" ] && sleep 7\nexec /bin/cp "$@"\n' "$fake" "$fake" > "$fake/there/cp"; chmod +x "$fake/bin/ssh" "$fake/there/cp"; export PATH="$fake/bin:$PATH"
. "$here/inside.sh"
far() { PATH="$fake/there:$PATH" TMPDIR="$fake/tmp" TTB_SOCKET="$fake/far/s.sock" SHELL=/bin/sh timeout 20 "$real" "$@"; }
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; far server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
see() { local s; for _ in $(seq 50); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.2; done; check "$1" "$s" "$2"; }
echo one > "$fake/w/a.md"; echo two > "$fake/w/b.md"; far new "$fake/w" --name there >/dev/null
pre d; outer send $p "clear; env -u TTB_PANE -u TTB_WS SHELL=/bin/bash PATH=$PATH TTB_CONFIG_DIR=$dir/conf TTB_SOCKET=$dir/in/s.sock $real -m box attach there" --enter; sleep 2
pre e; see "the files of the other machine" "a.md"
key --key C-p --key C-p --key C-p; key --key C-c; key --key C-v; see "a copy is made" "a copy.md"; check "over there" "$(cat "$fake/copied")" "a.md"
touch "$fake/slow"; key --key C-v; see "a slow one says that it is going on" "Copying…"
key --key C-v; sleep 0.5; key m; check "nothing waits for it" "$(screen)" "Duplicate"; key --key escape; check "it isn't there before it is complete" "$(ls "$fake/w" | grep -c 'copy [23]')" 0
for _ in $(seq 60); do [ -e "$fake/w/a copy 3.md" ] && [ -e "$fake/w/a copy 2.md" ] && break; sleep 0.2; done
check "longer than a request may take, it is made all the same, and so is the next one" "$(cat "$fake/w/a copy 2.md" "$fake/w/a copy 3.md" 2>&1 | tr '\n' ' ')" "one one "
see "and shows" "a copy 3.md"; rm "$fake/slow"
mkdir "$fake/w/sub"; key r; sleep 0.5; key --key C-x; key --key C-p --key C-p --key C-p --key C-p --key C-p --key C-p; key --key C-v; see "what is cut is moved" "moved a copy 2.md"; check "over there too" "$(ls "$fake/w/sub") $(ls "$fake/w" | grep -c "copy 2")" "a copy 2.md 0"
for _ in $(seq 25); do [ -z "$(ls -A "$fake/tmp" | grep ttb-copy)" ] && break; sleep 0.2; done; check "nothing is left over" "$(ls -A "$fake/tmp" "$fake/w" | grep -c 'ttb-copy\|^\.ttb')" 0
exit $bad
