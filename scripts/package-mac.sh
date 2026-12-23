#!/usr/bin/env bash
# Packs a release build on macOS: a tarball with the program, ttb59.app in a zip, and their checksums.
# Usage: scripts/package-mac.sh bin/ttb59 OUT-FOLDER
set -euo pipefail
t=$(realpath "$1"); mkdir -p "$2"; out=$(realpath "$2"); cd "$(dirname "$0")/.."
v=$("$t" version | cut -d' ' -f2); [ -n "$v" ]
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
d=$work/ttb59-$v; mkdir "$d"
install -m755 "$t" "$d/ttb59"
install -m644 LICENSE README.md CHANGELOG.md "$d"; cp -R licenses "$d/licenses"
COPYFILE_DISABLE=1 tar -C "$work" -czf "$out/ttb59-$v-macos-arm64.tar.gz" "ttb59-$v"
a=$work/ttb59.app/Contents; mkdir -p "$a/MacOS" "$a/Resources"
install -m755 "$t" "$a/MacOS/ttb59"
sed "s/VERSION/$v/" packaging/Info.plist > "$a/Info.plist"
install -m644 packaging/ttb59.icns LICENSE "$a/Resources"; cp -R licenses "$a/Resources/licenses"
plutil -lint "$a/Info.plist" >/dev/null
# Not signed by a developer Apple knows; this only says that it is whole.
codesign --force --sign - "$work/ttb59.app"
codesign --verify --strict "$work/ttb59.app"
rm -f "$out/ttb59-$v-macos-arm64.app.zip"; (cd "$work" && zip -qry "$out/ttb59-$v-macos-arm64.app.zip" ttb59.app)
cd "$out" && shasum -a 256 "ttb59-$v-macos-arm64.tar.gz" "ttb59-$v-macos-arm64.app.zip" > SHA256SUMS
cat SHA256SUMS
