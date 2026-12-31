#!/usr/bin/env bash
# Puts Blood into ~/blood on GitHub's machines. The checksums are kept here and not fetched along with the download, so
# that a release changed afterwards is refused. For a new version, change all four lines.
set -euo pipefail
v=0.0.23
case "$(uname -sm)" in
    "Linux x86_64") on=linux-x86_64 sum=22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a ;;
    "Linux aarch64") on=linux-arm64 sum=d91624e00ac7560d213b17b6e0e44bd147710971a15a4fbd6985bf6efb506d7e ;;
    "Darwin arm64") on=macos-arm64 sum=f211878a859e2c230a952092a10b07979783afc18d68ab321f4ea927c3e34355 ;;
    *) echo "no Blood for $(uname -sm)" >&2; exit 1 ;;
esac
f=${RUNNER_TEMP:?}/blood.tar.gz
curl -fsSL --retry 3 -o "$f" "https://github.com/anomalyco/blood/releases/download/v$v/blood-$v-$on.tar.gz"
echo "$sum  $f" | shasum -a 256 -c -
mkdir -p "$HOME/blood"; tar -xzf "$f" -C "$HOME/blood"; echo "$HOME/blood" >> "${GITHUB_PATH:?}"
