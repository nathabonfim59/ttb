#!/usr/bin/env bash
# Exact versions of language servers: looking for them, installing, using and removing them. A folder stands in for
# the makers' releases, and small programs for npm and go, so nothing asks the network. Usage: scripts/versions.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); fake=$(mktemp -d); feed="$fake/feed"; mkdir "$fake/bin"; export TTB_UPDATE_URL="file://$feed" PATH="$fake/bin:$PATH"
sys=$(uname -m); [ "$sys" = x86_64 ] || { echo "skip: the stand-ins are for x86_64"; exit 0; }
# release PROJECT VERSION FILE: as the makers' lists have it, also as the latest one.
release() {
    local d="$feed/servers/$1"; mkdir -p "$d/tags"
    printf '{"tag_name":"%s","assets":[{"name":"%s","browser_download_url":"file://%s","digest":"sha256:%s"}]}' "$2" "$(basename "$3")" "$3" "$(sha256sum "$3" | cut -d' ' -f1)" | tee "$d/tags/$2" > "$d/latest"
}
ra() { mkdir -p "$feed/$1"; { cat "$here/speaker.py" | sed "s/^docs = {}/if '--version' in sys.argv: print('$1'); sys.exit(${2:-0})\ndocs = {}/"; } | gzip > "$feed/$1/rust-analyzer-x86_64-unknown-linux-gnu.gz"; release rust-lang/rust-analyzer "$1" "$feed/$1/rust-analyzer-x86_64-unknown-linux-gnu.gz"; }
ra 2026-12-14; ra 2026-12-21
mkdir -p "$fake/zip/clangd_23.1.0/bin"; printf '#!/bin/sh\necho clangd 23.1.0\n' > "$fake/zip/clangd_23.1.0/bin/clangd"; chmod +x "$fake/zip/clangd_23.1.0/bin/clangd"; (cd "$fake/zip" && python3 -I - "$feed/clangd-linux-23.1.0.zip" <<'P'
import sys, zipfile
z = zipfile.ZipFile(sys.argv[1], "w"); z.write("clangd_23.1.0/bin/clangd"); z.close()
P
); release clangd/clangd 23.1.0 "$feed/clangd-linux-23.1.0.zip"
cat > "$fake/bin/npm" <<J
#!/bin/sh
echo "npm \$*" >> "$fake/asked"
[ "\$1" = view ] && { echo 1.1.400; exit; }
case "\$*" in *9.9.9*) echo "no such version" >&2; exit 1;; esac
mkdir -p "\$3/node_modules/.bin"; for p in pyright-langserver typescript-language-server; do echo '#!/bin/sh' > "\$3/node_modules/.bin/\$p"; done
J
cat > "$fake/bin/go" <<J
#!/bin/sh
echo "go \$*" >> "$fake/asked"
[ "\$1" = list ] && { echo v0.20.0; exit; }
printf '#!/bin/sh\necho gopls\n' > "\$GOBIN/gopls"; chmod +x "\$GOBIN/gopls"
J
chmod +x "$fake/bin/"*
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
kept="$dir/in/state/language-servers"; conf="$dir/conf/config.json"; ask() { inner tongues "$@"; }
# What the helper does.
check "the newest one is found" "$(ask newest rust-analyzer)" '"version":"2026-12-21","why":""'
check "one is installed" "$(ask install rust-analyzer 2026-12-14)" '"why":""'; check "in its folder" "$(ls "$kept/rust-analyzer/2026-12-14")" rust-analyzer; check "and listed" "$(ask)" '"kept":["rust-analyzer 2026-12-14"]'
check "from a zip too" "$(ask install clangd 23.1.0)$(ls "$kept/clangd/23.1.0/clangd_23.1.0/bin")" '"why":""}clangd'
check "with npm" "$(ask newest pyright)$(ask install pyright 1.1.400)" '"why":""'; check "the exact one, and none of its scripts" "$(grep install "$fake/asked")" "--ignore-scripts --no-audit --no-fund --save-exact pyright@1.1.400"
check "that for TypeScript with a compiler" "$(ask install typescript-language-server 5.1.3; grep typescript-l "$fake/asked")" "typescript-language-server@5.1.3 typescript@"
check "with go" "$(ask newest gopls)$(ask install gopls v0.20.0; ls "$kept/gopls/v0.20.0")" gopls
check "what npm says is passed on" "$(ask install pyright 9.9.9)" "no such version"; [ -e "$kept/pyright/9.9.9" ]; check "and nothing stays of it" "$? $(ls -A "$kept/pyright")" "1 1.1.400"
check "a version that isn't there" "$(ask install rust-analyzer 2020-01-01)" '"why":"curl'
check "a path is no version" "$(ask install rust-analyzer ../../x)" "isn't a version"; check "nor to be removed" "$(ask remove rust-analyzer ..)" "isn't a version"
ra 2026-12-28 3; check "one that doesn't run" "$(ask install rust-analyzer 2026-12-28)" "doesn't run on this computer"
ra 2026-12-29; echo x >> "$feed/2026-12-29/rust-analyzer-x86_64-unknown-linux-gnu.gz"; check "a wrong checksum" "$(ask install rust-analyzer 2026-12-29)" "doesn't match its checksum"; check "neither is there" "$(ls -A "$kept/rust-analyzer" | tr '\n' ' ')." "2026-12-14 ."
mkdir "$kept/rust-analyzer/.work-999999"; check "what was left halfway goes with the next" "$(ask install rust-analyzer 2026-12-21; ls -A "$kept/rust-analyzer" | tr '\n' ' ')." "2026-12-14 2026-12-21 ."; ask remove rust-analyzer 2026-12-21 >/dev/null
env PATH=/nowhere "$t" tongues install gopls v0.21.0 > "$fake/none"; check "without go it says so" "$(cat "$fake/none")" "gopls comes with go, which isn't installed"
# The page.
soon() { for _ in $(seq 60); do s=$(screen); [[ "$s" == *"$2"* ]] && break; sleep 0.15; done; check "$1" "$s" "$2"; }
act() { pre ' '; key "$1"; key --key enter; }
ra 2026-12-21; echo '{"module_lsp": true}' > "$conf"; git init -q; echo 'let a = wrong;' > a.rs; sleep 2
[ -e "$kept/rust-analyzer/2026-12-21" ]; check "nothing is fetched by itself" "$?" 1
act 'language servers'; key 'rust' --enter; soon "there is a row for the version" "the installed one"; key 'version' --enter; soon "with those that are here" "2026-12-14"
key 'look for' --enter; soon "the newest is offered" "Install 2026-12-21"; [ -e "$kept/rust-analyzer/2026-12-21" ]; check "but not fetched yet" "$?" 1
key 'install 2026' --enter; for _ in $(seq 40); do grep -q '"version"' "$conf" && break; sleep 0.2; done; check "installed, it is taken" "$(tr -d ' \n' < "$conf")" '"rust":{"server":"rust-analyzer","version":"2026-12-21"}'
key --key C-u; soon "the other one can go" "Remove 2026-12-14"; key 'remove 2026-12-14' --enter; for _ in $(seq 40); do [ -e "$kept/rust-analyzer/2026-12-14" ] || break; sleep 0.2; done; check "which it does" "$(ls "$kept/rust-analyzer" | tr '\n' ' ')." "2026-12-21 ."
check "one in use can't" "$(ask remove rust-analyzer 2026-12-21)" "is in use"
key --key escape; sleep 0.3; key --key escape; sleep 0.3; key --key escape; pre e; key --key enter; soon "it runs for a file" "✗ 1"; check "from that folder" "$(pgrep -fa rust-analyzer | grep "$kept/rust-analyzer/2026-12-21/rust-analyzer")" "2026-12-21"
echo '{"module_lsp": true, "language_servers": {"rust": {"version": "2026-12-01"}}}' > "$conf"; soon "one that is only named isn't fetched" "rust-analyzer 2026-12-01 isn't installed"; sleep 0.5; check "nor another taken" "$(pgrep -fc "$kept/rust-analyzer")" 0
if [ "$bad" != 0 ]; then screen; fi
exit $bad
