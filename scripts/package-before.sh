#!/usr/bin/env bash
# For the release workflow: the archives once more under the program's old name, because `ttb59 update` of a build
# from before looks for those and for a program `ttb59` in them. Adds them to SHA256SUMS. This can go once nobody
# has such a build any more. Usage: scripts/package-before.sh DIST-FOLDER VERSION
set -euo pipefail
cd "$1"; v=$2; work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
for f in "ttb-$v"-{linux-x86_64,linux-arm64,macos-arm64}.tar.gz; do
    [ -f "$f" ] || { echo "no $f"; continue; }
    old=ttb59-${f#ttb-}; mkdir "$work/$f"; tar -xzf "$f" -C "$work/$f"
    mv "$work/$f/ttb-$v" "$work/$f/ttb59-$v"; mv "$work/$f/ttb59-$v/ttb" "$work/$f/ttb59-$v/ttb59"
    tar -C "$work/$f" -czf "$old" "ttb59-$v"; sha256sum "$old" >> SHA256SUMS; echo "$old"
done
