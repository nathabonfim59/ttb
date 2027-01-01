#!/usr/bin/env bash
# The pictures of the web app for the manual, in the projects of looks.sh; docs-pictures.sh takes them with the others.
# Alone: SCENE=phone-pictures.sh PW=PYTHON-WITH-PLAYWRIGHT scripts/looks.sh bin/ttb PICTURES-FOLDER dark|light
[ -n "${pics:-}" ] || { echo "looks.sh plays this, see above"; exit 2; }
[ -n "${q:-}" ] || MANUAL=1 . "$here/site-pictures.sh"
port=$((20000 + $$ % 20000)); mkfifo "$dir/keys"; sleep 60 > "$dir/keys" & held=$!
"$t" phone --port $port < "$dir/keys" > "$dir/said" 2>&1 & phone=$!
trap 'kill $phone $held 2>/dev/null; "$t" server stop >/dev/null 2>&1; kill $win $wm $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
for _ in $(seq 40); do grep -q '^Code' "$dir/said" && break; sleep 0.1; done
timeout 60 "${PW:-python3}" "$here/docs-phone.py" "http://127.0.0.1:$port" "$(grep -oE '#[A-Z0-9]{8}' "$dir/said" | tail -1)" "$pics" "$theme" "$a"
