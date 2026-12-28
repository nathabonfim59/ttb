#!/usr/bin/env bash
# What a window shows after a lot happened is what a new window shows: no row is lost or old, neither in the
# pictures shared with the compositor nor in the copies of terminals. Needs sway, grim and wtype.
# Usage: scripts/steady.sh bin/ttb [seed]
exec python3 -I "$(dirname "$0")/steady.py" "$@"
