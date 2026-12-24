#!/usr/bin/env bash
# What somebody has from before the program was renamed goes on working: folders, variables, hooks, the skill,
# checkouts, other machines. Usage: scripts/before.sh bin/ttb
# With BEFORE=PATH, a build under the old name, also a server of its that runs and a program of its that updates.
set -uo pipefail
t=$(realpath "$1"); here=$(realpath "$(dirname "$0")"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir -p "$dir/run" "$dir/home/.claude" "$dir/repo" "$dir/bin"; chmod 700 "$dir/run"
for v in $(compgen -e | grep -E '^(TTB|TTB59)_'); do unset "$v"; done; unset XDG_CONFIG_HOME XDG_STATE_HOME TERM_PROGRAM
export HOME="$dir/home" XDG_RUNTIME_DIR="$dir/run" SHELL=/bin/sh GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@localhost GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@localhost
cp "$t" "$dir/bin/ttb"; t="$dir/bin/ttb"
trap 'r server stop >/dev/null; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
r() { timeout 20 "$t" "$@" 2>&1; }
pane() { r pane ls --all --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2; }
now=$(r version | cut -d' ' -f2); conf="$HOME/.config"; state="$HOME/.local/state"
soon() { local what=$1 want=$2 got; shift 2; for _ in $(seq 40); do got=$("$@" 2>&1); [[ "$got" == *"$want"* ]] && break; sleep 0.1; done; check "$what" "$got" "$want"; }
# Its folders.
mkdir -p "$conf/ttb59/themes" "$state/ttb59"; echo '{"font_size": 17}' > "$conf/ttb59/config.json"; echo '{"servers":[]}' > "$conf/ttb59/servers.json"; echo kept > "$state/ttb59/note"
r machine add box me@box.example >/dev/null; check "a command alone leaves them where they are" "$(ls "$conf")|$(grep -c box.example "$conf/ttb59/servers.json")" "ttb59|1"
r new "$dir/repo" --name w >/dev/null; check "a server gives them their new names" "$(ls "$conf" "$state" | tr '\n' ' ')$(cat "$conf/ttb/config.json" "$state/ttb/note")" '17}'
check "and what was in them is there" "$(r machine ls)" box; check "the old names are links" "$(readlink "$conf/ttb59") $(readlink "$state/ttb59")" "$conf/ttb $state/ttb"
r server stop >/dev/null; r new "$dir/repo" --name w >/dev/null; check "it happens once" "$(find "$conf/ttb/" "$state/ttb/" -mindepth 1 -maxdepth 1 -name 'ttb' | wc -l | tr -d ' ')" 0
check "the old address leads to the server" "$(readlink "$dir/run/ttb59/server.sock") $(stat -c %a "$dir/run/ttb59" 2>/dev/null || stat -f %Lp "$dir/run/ttb59")" "$dir/run/ttb/server.sock 700"
# Its variables.
check "an old variable counts" "$(TTB59_CONFIG_DIR="$dir/other" "$t" machine add there me@there.example; ls "$dir/other")" servers.json
check "a new one counts more" "$(TTB59_CONFIG_DIR="$dir/other" TTB_CONFIG_DIR="$dir/third" "$t" machine ls)" local; check "really" "$(TTB59_CONFIG_DIR="$dir/other" TTB_CONFIG_DIR="$dir/third" "$t" machine ls | grep -c there)" 0
check "one for another machine doesn't come back" "$(TTB59_MACHINE=no-such-host.invalid timeout 20 "$t" ls 2>&1 | head -3)" "no-such-host"
# In a pane, for hooks and scripts.
p=$(pane); r send "%$p" 'echo "$TTB59_PANE $((TTB59_WS - TTB_WS)) $TTB_PANE"; ttb59 version; ttb59 hook claude </dev/null; echo "code $?"' --enter
soon "a pane has the old variables" "$p 0 $p" r capture "%$p"; soon "and the old command, by its name" "ttb59 $now" r capture "%$p"; soon "which takes hooks" "code 0" r capture "%$p"
r send "%$p" 'env | grep EMPRYO' --enter; soon "both are passed on" "TTB_* TTB59_*" r capture "%$p"
# Hooks that an old one wrote.
s="$HOME/.claude/settings.json"; echo '{"model":"x","hooks":{"Stop":[{"hooks":[{"type":"command","command":"ttb59 hook claude"}]},{"hooks":[{"type":"command","command":"mine"}]}]}}' > "$s"
check "old hooks are outdated" "$(r hooks ls | grep claude)" outdated; r hooks install claude >/dev/null
check "installing replaces them" "$(grep -c 'ttb59 hook' "$s") $(grep -c mine "$s") $(r hooks ls | grep claude)" "0 1 claude"; check "for good" "$(r hooks ls | grep claude)" installed
sed -i.x 's/ttb hook/ttb59 hook/' "$s"; r hooks remove claude >/dev/null; check "removing takes old ones" "$(grep -c ' hook ' "$s") $(grep -c mine "$s")" "0 1"
mkdir -p "$HOME/.config/opencode/plugins" "$HOME/.copilot/hooks" "$HOME/.kimi"; echo '// `ttb59 hook opencode`' > "$HOME/.config/opencode/plugins/ttb59.js"; echo '{"version":1,"hooks":{"Stop":[{"type":"command","bash":"ttb59 hook copilot"}]}}' > "$HOME/.copilot/hooks/ttb59.json"
check "files of its own too" "$(r hooks ls | grep -E 'opencode|copilot')" outdated; r hooks install opencode >/dev/null; r hooks install copilot >/dev/null
check "they get the new name" "$(ls "$HOME/.config/opencode/plugins" "$HOME/.copilot/hooks" | tr '\n' ' ')" "ttb.js"; check "alone" "$(find "$HOME/.config/opencode" "$HOME/.copilot" -name 'ttb59*' | wc -l)" 0
echo '// `ttb59 hook opencode`' > "$HOME/.config/opencode/plugins/ttb59.js"; echo '// mine' > "$HOME/.config/opencode/plugins/other.js"; r hooks remove opencode >/dev/null; check "and go together" "$(ls "$HOME/.config/opencode/plugins")" other.js
# The skill.
mkdir -p "$HOME/.claude/skills/ttb59"; echo 0.1.0 > "$HOME/.claude/skills/ttb59/.installed-by-ttb59"; r skill install >/dev/null; check "one skill" "$(ls "$HOME/.claude/skills")" ttb; check "not two" "$(ls "$HOME/.claude/skills" | wc -l | tr -d ' ')" 1
# A repository with a setup script and a checkout from before.
cd "$dir/repo"; git init -q -b main .; mkdir .ttb59; printf '#!/bin/sh\necho "$TTB59_WORKTREE_NAME $TTB_WORKTREE_NAME" > ready\n' > .ttb59/setup; chmod +x .ttb59/setup; git add -A; git commit -qm one
echo '/.ttb59/worktrees/' >> .git/info/exclude; git worktree add -q -b old .ttb59/worktrees/old main; git update-ref refs/ttb59/trash/gone HEAD
r worktree new task >/dev/null; soon "the old place of the setup script" "task task" cat .ttb/worktrees/task/ready
check "an old checkout is ours" "$(r worktree ls | grep '/old$')" yes; check "its name is taken" "$(r worktree new old)" "already"; check "it can go" "$(r worktree rm old --close-panes)" "refs/ttb/trash/old"; check "and is gone" "$(ls .ttb59/worktrees 2>&1)" ""
# Another machine that only has the old one, only the new one, or both.
mkdir "$dir/far" "$dir/fake"; printf '#!/bin/sh\nfor a; do l=$a; done\nPATH=%s:/usr/bin:/bin HOME=%s exec sh -c "$l"\n' "$dir/far" "$dir/nowhere" > "$dir/fake/ssh"; chmod +x "$dir/fake/ssh"
says() { printf '#!/bin/sh\necho "%s ran $*"\n' "$1" > "$dir/far/$1"; chmod +x "$dir/far/$1"; }; far() { PATH="$dir/fake:$PATH" timeout 20 "$t" -m box hooks ls 2>&1; }
says ttb59; check "a machine with the old one" "$(far)" "ttb59 ran"; says ttb; check "with both" "$(far)" "ttb ran"; mv "$dir/far/ttb59" "$dir/far/away"; check "with the new one" "$(far)" "ttb ran"; mv "$dir/far/ttb" "$dir/far/away2"; check "with none" "$(far)" "not found"
r server stop >/dev/null
if [ -n "${BEFORE:-}" ]; then
    # From here on in another home, where only the old one ever was.
    HOME="$dir/two"; mkdir -p "$HOME"; conf="$HOME/.config"; state="$HOME/.local/state"; XDG_RUNTIME_DIR="$dir/run2"; mkdir -m 700 "$XDG_RUNTIME_DIR"; mkdir "$dir/old"; cp "$BEFORE" "$dir/old/ttb59"; o() { timeout 20 "$dir/old/ttb59" "$@" 2>&1; }
    trap 'r server stop >/dev/null; o server stop >/dev/null; rm -rf "$dir"' EXIT
    was=$(o version | cut -d' ' -f2); mkdir -p "$conf/ttb59"; echo '{"font_size": 18}' > "$conf/ttb59/config.json"; o new "$dir/repo" --name before >/dev/null; p=$(o pane ls --all --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2); srv=$(o server status --json | grep -o '"pid":[0-9]*')
    o send "%$p" 'mark=still-$((40+2))' --enter; check "the new one finds the old server" "$(r ls)" before; check "and starts none" "$(r server status --json | grep -o '"pid":[0-9]*') $(ls "$XDG_RUNTIME_DIR")" "$srv ttb59"; check "folders stay while it runs" "$(ls "$conf")" ttb59
    check "it becomes the new one" "$(r server restart; echo "code $?")" "code 0"; check "in place" "$(r server status --json)" "$srv,"; check "with the new name" "$(r server status --json)" '"name":"ttb"'
    r send "%$p" 'echo "$mark $TTB59_PANE"; ttb59 version' --enter; soon "its shells go on" "still-42 $p" r capture "%$p"; soon "and their old command is the new program" "ttb59 $now" r capture "%$p"
    check "the old one still gets in" "$(o ls)" before; r server restart >/dev/null; check "also after another restart" "$(o ls)$(r ls)" before
    r server stop >/dev/null; r server start; check "a fresh start moves the folders" "$(ls "$conf" "$state" | tr '\n' ' ') $(r ls)" "ttb"; check "with the workspace" "$(r ls)" before; check "the old one gets in now too" "$(o ls)" before; check "and starts none" "$(o server status --json | grep -o '"pid":[0-9]*')" "$(r server status --json | grep -o '"pid":[0-9]*')"
    r server stop >/dev/null; o server start; check "after it stopped, the old one works as before" "$(o ls) $(readlink "$conf/ttb59")" before; check "and is found" "$(r ls)" before; o server stop >/dev/null
    # `ttb59 update` with the archive under the old name, as package-before.sh makes it.
    mkdir -p "$dir/dist" "$dir/make/ttb-9.0.0"; f=ttb-9.0.0-linux-x86_64.tar.gz; printf '#!/bin/sh\n[ "$1" = version ] && { echo "${0##*/} 9.0.0"; exit; }\nexec "%s" "$@"\n' "$t" > "$dir/make/ttb-9.0.0/ttb"; chmod 755 "$dir/make/ttb-9.0.0/ttb"
    tar -C "$dir/make" -czf "$dir/dist/$f" ttb-9.0.0; (cd "$dir/dist"; sha256sum "$f" > SHA256SUMS); bash "$here/package-before.sh" "$dir/dist" 9.0.0 >/dev/null; check "both names are in the sums" "$(cd "$dir/dist"; sha256sum -c SHA256SUMS 2>&1 | tr '\n' ' ')" "$f: OK ttb59-9.0.0-linux-x86_64.tar.gz: OK"
    one() { printf '{"name":"%s","browser_download_url":"file://%s/%s"}' "$1" "$dir/dist" "$1"; }; echo "{\"tag_name\":\"v9.0.0\",\"assets\":[$(one "$f"),$(one "ttb59-${f#ttb-}"),$(one SHA256SUMS)]}" > "$dir/dist/latest"
    export TTB59_UPDATE_URL="file://$dir/dist"; check "the old one finds its next version" "$(o update)" "9.0.0 is installed"; check "under its own name" "$(o version) $(ls "$dir/old")" "ttb59 9.0.0"
    check "so does the new one" "$(TTB_UPDATE_URL="file://$dir/dist" "$t" update --check)" "9.0.0 is out"; unset TTB59_UPDATE_URL
    # The new program in the old one's file.
    cp "$t" "$dir/old/new"; mv "$dir/old/new" "$dir/old/ttb59"; o server start; check "it gets its new name beside it" "$(readlink "$dir/old/ttb") $("$dir/old/ttb" version)" "ttb59 ttb $now"; o server stop >/dev/null
fi
exit $bad
