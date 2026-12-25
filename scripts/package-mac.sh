#!/usr/bin/env bash
# Packs a release build on macOS: a tarball with the program, ttb.app in a zip, and their checksums.
# Usage: scripts/package-mac.sh bin/ttb OUT-FOLDER
set -euo pipefail
t=$(realpath "$1"); mkdir -p "$2"; out=$(realpath "$2"); cd "$(dirname "$0")/.."
cpu=$(lipo -archs "$t"); case $cpu in arm64|x86_64) ;; *) echo "no packages for $cpu" >&2; exit 1;; esac
v=$("$t" version | cut -d' ' -f2); [ -n "$v" ]
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
d=$work/ttb-$v; mkdir "$d"
install -m755 "$t" "$d/ttb"
install -m644 LICENSE README.md CHANGELOG.md "$d"; cp -R licenses "$d/licenses"
COPYFILE_DISABLE=1 tar -C "$work" -czf "$out/ttb-$v-macos-$cpu.tar.gz" "ttb-$v"
a=$work/ttb.app/Contents; mkdir -p "$a/MacOS" "$a/Resources"
install -m755 "$t" "$a/MacOS/ttb"
sed "s/VERSION/$v/" packaging/Info.plist > "$a/Info.plist"
install -m644 packaging/ttb.icns LICENSE "$a/Resources"; cp -R licenses "$a/Resources/licenses"
plutil -lint "$a/Info.plist" >/dev/null
# Not signed by a developer Apple knows; this only says that it is whole.
codesign --force --sign - "$work/ttb.app"
codesign --verify --strict "$work/ttb.app"
rm -f "$out/ttb-$v-macos-$cpu.app.zip"; (cd "$work" && zip -qry "$out/ttb-$v-macos-$cpu.app.zip" ttb.app)
cd "$out" && shasum -a 256 "ttb-$v-macos-$cpu.tar.gz" "ttb-$v-macos-$cpu.app.zip" > SHA256SUMS
cat SHA256SUMS
