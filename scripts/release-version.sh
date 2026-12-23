#!/usr/bin/env bash
# For the release workflow: checks that a tag fits the version in main.blood, or makes that one the
# nightly on the way to the version after it. Usage: scripts/release-version.sh tag|branch NAME
set -eu
v=$(sed -n 's/^pub const VERSION: str = "\(.*\)"/\1/p' main.blood)
if [ "$1" = tag ]; then
    [ "v$v" = "$2" ] || { echo "main.blood says $v" >&2; exit 1; }
else
    v="${v%.*}.$((${v##*.} + 1))-nightly.$(date -u +%Y%m%d)"
    sed -i.old "s/^pub const VERSION: str = .*/pub const VERSION: str = \"$v\"/" main.blood
fi
echo "$v"
