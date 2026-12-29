#!/usr/bin/env bash
# The verbs scripts and agents use beyond the basics. Usage: scripts/verbs.sh bin/ttb
set -uo pipefail
t=$(realpath "$1"); dir=$(mktemp -d); chmod 700 "$dir"; mkdir "$dir/home"
export TTB_SOCKET="$dir/s.sock" SHELL=/bin/bash HOME="$dir/home" CLAUDE_CONFIG_DIR="$dir/claude"
trap 'r machine add mine me@box.test:2222 -- -J hop; check "a saved machine is listed" "$(r machine ls)" "me@box.test:2222"
check "and reached by its name" "$(r -m mine ls; tail -1 "$dir/reached")" me@box.test
check "and forgotten" "$(r machine rm mine; r machine ls | grep -c mine)" 0
TTB_SOCKET="$dir/far/s.sock" "$t" server stop >/dev/null 2>&1; "$t" server stop >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; port=$((20000 + $$ % 20000))
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2"; bad=1; fi; }
r() { timeout 20 "$t" "$@" 2>&1; }
id() { grep -o "\"$1\":[0-9]*" | head -1 | cut -d: -f2; }
check "doctor without a server" "$(r doctor)" "not running"
new=$(r new "$dir" --name one --json); p=%$(id pane <<<"$new"); tab=@$(id tab <<<"$new")
r wait $p --until free --timeout 5
mkdir "$dir/slow"; echo 'sleep 1.5' > "$dir/slow/.bashrc"; q=%$(HOME="$dir/slow" TTB_SOCKET="$dir/slow/run/s.sock" SHELL=/bin/bash r new "$dir" --json | id pane)
check "exec waits for the first prompt of a new shell" "$(TTB_SOCKET="$dir/slow/run/s.sock" r exec $q --timeout 5 -- 'echo late')" late; TTB_SOCKET="$dir/slow/run/s.sock" r server stop >/dev/null
check "exec prints the output" "$(r exec $p --timeout 10 -- 'printf "\033[31mred\033[0m\n"; echo two')" $'red\ntwo'
r exec $p --timeout 10 -- 'sh -c "exit 5"' >/dev/null; check "exec passes the code" "$?" 5
r exec $p --timeout 1 -- sleep 3 >/dev/null; check "exec times out with 124" "$?" 124
check "exec refuses a busy pane" "$(r exec $p -- true)" "is busy"
r wait $p --until free --changed --timeout 9; check "wait --changed" "$?" 0
check "the default wait is for agents" "$(r wait $p --timeout 1 --json)" '"timed_out":true'
check "a bare number is not typed" "$(r send 83 --enter)" "write %83"
printf 'echo from-%s' stdin | r send $p --stdin --enter; r wait $p --until free --changed --timeout 2 >/dev/null
check "send --stdin" "$(r capture $p)" from-stdin
r send $p --paste $'echo a1\necho b2'; sleep 0.3; check "a paste waits for Enter" "$(r pane state $p)" '"free":true'
r send $p --key C-c; sleep 0.2
check "run --keep" "$(r run --keep --ws one -- sh -c 'echo kept; exit 3')" kept
check "run --keep passes the code" "$(r run --keep --ws one --json -- sh -c 'exit 3' | tail -1)" '"exit":3,"exit_code_known":true,"kept":true'
check "tab ls" "$(r tab ls one --json)" '"label"'
check "three tabs" "$(r ls)" $'one\t3\t3'
r tab move $tab 2; check "tab move" "$(r tab ls one --json | grep -o '"id":[0-9]*' | tail -1)" "${tab#@}"
check "ws tree" "$(r ws tree one)" "$dir"
check "ws new is empty" "$(r ws new two >/dev/null; r ls)" $'two\t0\t0'
timeout 9 "$t" run -- sleep 60 & sleep 0.5; kill $!; wait $! 2>/dev/null; sleep 0.2
o=%$(r pane ls --all --json | grep -o '{[^{}]*"orphan":true[^{}]*}' | id pane)
check "an interrupted run leaves an orphan" "$(r pane ls --all --json)" '"orphans":1'
r tab new two --pane $o >/dev/null; check "an orphan goes back into a tab" "$(r ls)" $'two\t1\t1'
r exec $p -- true; r send $p "python3 -m http.server $port --bind 127.0.0.1" --enter
for _ in $(seq 30); do sleep 0.1; r procs $p --json | grep -q "\"port\":$port" && break; done
check "ports" "$(r procs $p)" "$port"
r send $p --key C-c
r wait $p --until free --timeout 3
r send $p '(exec -a ssh sleep 20)' --enter; sleep 0.3
check "exec refuses a blind ssh pane" "$(r exec $p -- true)" "no shell integration"
check "wait says it can't tell" "$(r wait $p --until free --timeout 5 --json)" free_unknown
r send $p --key C-c
w=$(r ws new three --json | id id); check "JSON from ws rename" "$(r ws rename three drei --json)" "{\"id\":$w,\"name\":\"drei\"}"; check "and from ws rm" "$(r ws rm drei --json)" "{\"removed\":$w}"
n=$(r tab new two --cwd "$dir" --json); u=$(id tab <<<"$n"); v=$(id pane <<<"$n"); check "JSON from tab rename" "$(r tab rename @$u bob --json)" "{\"tab\":$u,\"name\":\"bob\"}"
check "capture counts bytes" "$(r exec %$v --timeout 9 -- true; r send %$v clear --enter; sleep 0.4; r capture %$v --json)" '"bytes":'
check "closing goes on after one that fails" "$(r pane close %99999 %$v --json; echo "code $?")" "{\"closed\":[$v],\"failed\":[99999]}"$'\n'"code 1"
u=$(r tab new two --json | id tab); check "JSON from tab close" "$(r tab close @$u --json)" "{\"closed\":$u}"
check "a group that isn't there" "$(r tab new two --group 77)" "there is no group 77 in two"
check "a place without a display" "$(env -u DISPLAY -u WAYLAND_DISPLAY "$t" "$dir" --json 2>&1)" '"delivered":false,"launched":false'
check "quiet" "x$(r -q ls)x" xx
r skill install >/dev/null; check "skill install" "$(cat "$dir/claude/skills/ttb/SKILL.md")" "name: ttb"
check "agents can read what it is for" "$(sed -n 's/^description: //p' "$dir/claude/skills/ttb/SKILL.md" | grep -c ': ')" 0
mkdir -p "$dir/k/ttb"; check "skill respects a stranger" "$(r skill install --dir "$dir/k")" "--force"
check "the skill has more files" "$(r skill show commands; ls "$dir/claude/skills/ttb/references")" tasks.md
check "logs" "$(r server logs)" "server.log"
check "restart keeps the layout" "$(r server restart; r ls)" $'one\t3\t3'
cat > "$dir/ssh" <<S
#!/bin/bash
# A stand-in: runs the command here, with a server of its own.
while [[ \$1 == -* ]]; do [[ "\$1" =~ ^-[opJ]$ ]] && shift; shift; done
echo "\$1" >> "$dir/reached"
shift; export HOME="$dir/far" TTB_SOCKET="$dir/far/s.sock"; PATH="$dir/other:\$PATH" exec sh -c "\$*"
S
chmod +x "$dir/ssh"; mkdir -m 700 "$dir/far"; export PATH="$dir:$PATH"
check "a machine without ttb says so" "$(PATH="$dir:/usr/bin:/bin" r -m box ls)" "machine install"
r machine install box >/dev/null; check "installs over ssh" "$(ls "$dir/far/.local/bin")" ttb
# Another kind of machine gets the release for it.
v=$("$t" version | cut -d' ' -f2); f=ttb-$v-linux-arm64.tar.gz; mkdir -p "$dir/other" "$dir/feed/tags" "$dir/make/ttb-$v"; printf '#!/bin/sh\necho Linux aarch64\n' > "$dir/other/uname"; chmod +x "$dir/other/uname"
echo "for arm" > "$dir/make/ttb-$v/ttb"; tar -C "$dir/make" -czf "$dir/feed/$f" "ttb-$v"; (cd "$dir/feed" && sha256sum "$f" > SHA256SUMS)
printf '{"assets":[{"name":"%s","browser_download_url":"file://%s"},{"name":"SHA256SUMS","browser_download_url":"file://%s/SHA256SUMS"}]}' "$f" "$dir/feed/$f" "$dir/feed" > "$dir/feed/tags/v$v"
cp -r "$dir/far/.local" "$dir/kept"; TTB_UPDATE_URL="file://$dir/feed" r machine install box >/dev/null; check "another kind of machine gets its own build" "$(cat "$dir/far/.local/bin/ttb")" "for arm"
echo x >> "$dir/feed/$f"; check "but only if it is whole" "$(TTB_UPDATE_URL="file://$dir/feed" r machine install box)" "doesn't match its checksum"; rm -rf "$dir/other" "$dir/far/.local"; mv "$dir/kept" "$dir/far/.local"
r -m box new --name faraway >/dev/null; check "-m reaches the other server" "$(r -m box ls)" faraway
check "and not this one" "$(r ls | grep -c faraway)" 0
check "a group there, with a folder of that machine" "$(cd /usr; r -m box group new afar --folder "$dir/far" --color red >/dev/null; r -m box group ls)" $'\tafar\tred\t'"$dir/far"
check "run -m streams" "$(r -m box run -- sh -c 'echo far-$HOME')" "far-$dir/far"
r -m box run -- sh -c 'exit 4' >/dev/null; check "run -m passes the code" "$?" 4
TTB_SOCKET="$dir/far/s.sock" "$t" server stop
check "the server never crashed" "x$(r server logs | grep -A20 crash.log)x" xx
exit $bad
