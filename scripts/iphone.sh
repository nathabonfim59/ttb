#!/usr/bin/env bash
# The page for the phone, in Safari of a simulated iPhone; on a Mac with Xcode. Usage: scripts/iphone.sh bin/ttb59 PICTURES-FOLDER
set -uo pipefail
t=$(realpath "$1"); mkdir -p "$2"; pics=$(realpath "$2"); here=$(realpath "$(dirname "$0")"); dir=$(mktemp -d); mkdir "$dir/conf" "$dir/work"; port=$((20000 + $$ % 20000))
export TTB59_SOCKET="$dir/s.sock" TTB59_CONFIG_DIR="$dir/conf" SHELL=/bin/sh
# The first start of a simulator takes minutes, longer than safaridriver waits. One that was off is switched off again.
phone=$(xcrun simctl list devices available | grep -E '^ +iPhone' | tail -1 | grep -oE '[0-9A-F-]{36}'); [ -n "$phone" ] || { echo "FAIL there is no iPhone to simulate"; exit 1; }
xcrun simctl list devices | grep "$phone"; xcrun simctl list devices | grep "$phone" | grep -q Booted && was=on || was=off
timeout 500 xcrun simctl bootstatus "$phone" -b | tail -3; open -a Simulator; timeout 60 xcrun simctl openurl "$phone" about:blank; sleep 20; xcrun simctl io "$phone" screenshot "$pics/iphone-start.png" 2>&1 | tail -1
served= other=; trap 'kill $served $other 2>/dev/null; "$t" server stop >/dev/null 2>&1; rm -rf "$dir"; [ $was = off ] && xcrun simctl shutdown "$phone"' EXIT
cd "$dir/work" || exit 1; git init -q -b main; git -c user.name=x -c user.email=x@example.com commit -q --allow-empty -m one; echo 'new line' > fresh.txt; mkdir sub; echo inside > sub/deep.txt
"$t" new "$dir/work" --name desk >/dev/null
mkfifo "$dir/keys"; sleep 900 > "$dir/keys" & other=$!
"$t" phone --port $port < "$dir/keys" > "$dir/said" 2>&1 & served=$!
for _ in $(seq 40); do grep -q '^Code' "$dir/said" && break; sleep 0.1; done
code=$(grep -oE '#[A-Z0-9]{8}' "$dir/said" | tail -1); python3 -I "$here/iphone.py" "http://127.0.0.1:$port/$code" "$pics" "$phone"; bad=$?
echo "paired: $("$t" phone ls)"; exit $bad
