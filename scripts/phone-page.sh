#!/usr/bin/env bash
# The web app in a real browser, as on a phone and on a tablet: what one does in it arrives on the computer.
# Needs playwright for the python3 in PW. Usage: scripts/phone-page.sh bin/ttb [chromium|webkit] [PICTURES-FOLDER]
set -uo pipefail
here=$(realpath "$(dirname "$0")"); engine=${2:-chromium}; pics=${3:+$(mkdir -p "$3"; realpath "$3")}; was=$HOME; py=${PW:-python3}
"$py" -c 'import playwright' 2>/dev/null || { echo "skip the web app in a browser: no playwright"; exit 0; }
. "$here/phone-scene.sh" "$1"
HOME=$was XDG_CACHE_HOME= timeout 110 "$py" "$here/phone_page.py" "$at" "$code" "$p1" "$p2" "$p3" "$dir/shop" "$engine" "$t" "$served" "$pics"
