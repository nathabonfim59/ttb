#!/usr/bin/env bash
# Files too long to be read whole, and taking files and pictures along. Usage: scripts/long.sh bin/ttb59
set -uo pipefail
. "$(dirname "$(realpath "$0")")/inside.sh"
soon() { for _ in $(seq 25); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.15; done; check "$1" "$s" "$2"; }
find_() { key $'\x06'; key "$1" --enter; }
echo '{"document_ratio": 0.85}' > "$dir/conf/config.json"; sleep 2.6
# The file has holes, so it takes no room: 200 MB with something at three places.
git init -q; truncate -s 200000000 big.bin
put() { printf "$2" | dd of=big.bin bs=1 seek="$1" conv=notrunc status=none; }
put 0 'BEGINS'; put 150000000 'needle'; put 199999994 'ENDING'; cp --sparse=always big.bin was.bin
act() { pre ' '; key "$1"; key --key enter; }
act 'go to file'; key 'big.bin'; sleep 0.5; key --key enter; soon "a long file opens" "200000000 bytes"; check "from its beginning" "$(screen)" "BEGINS"; check "what the bytes are worth" "$(screen)" "32: 1229407554"
find_ '@bebc1fc'; soon "an offset near the end" "ENDING"; check "with its number" "$(screen)" "0bebc1f0"
key $'\e[5~'; key $'\e[5~'; soon "page up from there" "0bebbf"
find_ 'needle'; soon "a search goes through all of it" "08f0d180"; check "and finds it" "$(screen)" "needle"
key --key tab; key 'NEEDLE'; soon "typed over" "NEEDLE"; find_ '@0'; soon "back at the beginning" "BEGINS"
key --key tab; key '58'; soon "changed there too" "XEGINS"; find_ '@8f0d180'; soon "the first change is still there" "NEEDLE"
key --key C-z; key --key C-z; soon "the last change is undone" "BEGINS"
key --key C-s; soon "saved" "saved "; check "only what was changed" "$(cmp -l big.bin was.bin | wc -l)" 6; check "the size stays" "$(stat -c %s big.bin)" 200000000
find_ '@8f0d180'; soon "again there" "NEEDLE"; key 'ab'; put 150000000 'n'; put 150000001 'n'; key --key C-s; sleep 0.5; key --key C-s; soon "somebody else's change isn't written over" "changed by another program"
check "so the file is as they left it" "$(dd if=big.bin bs=1 skip=150000000 count=2 status=none)" nn
key --key escape; sleep 0.4; key --key escape; sleep 0.4
printf 'one\n' > note.txt; act 'go to file'; key 'note.txt'; sleep 0.5; key --key enter; soon "a file" "one"; act 'save to downloads'; soon "goes to the downloads" "note.txt is in"; act 'save to downloads'; soon "under a free name" "note (2).txt is in"; check "both are there" "$(cat "$HOME/Downloads/note.txt" "$HOME/Downloads/note (2).txt" | tr '\n' ' ')" "one one"
key --key escape; sleep 0.4; echo iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg== | base64 -d > dot.png
act 'go to file'; key 'dot.png'; sleep 0.5; key --key enter; soon "a picture opens" "1 × 1"; act 'save to downloads'; soon "and goes there as well" "dot.png is in"; check "as it was" "$(cmp dot.png "$HOME/Downloads/dot.png" && echo same)" same
exit $bad
