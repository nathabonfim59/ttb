#!/usr/bin/env bash
# Hooks with the real agents, against a stand-in model. Not part of check.sh: they have to be
# installed first, in FOLDER/node_modules/.bin (links do: jcode, prime-agent 0.9, empryo, muse). Usage: scripts/realagents.sh bin/ttb59 FOLDER [agent...]
set -uo pipefail
t=$(realpath "$1"); here=$(dirname "$(realpath "$0")"); there=$(realpath "$2")/node_modules/.bin; shift 2
dir=$(mktemp -d); chmod 700 "$dir"; mkdir -p "$dir/home" "$dir/bin" "$dir/work"; model=
# Some agents leave a server of their own running; those of this run have its home.
ours() { grep -lzxF "HOME=$dir/home" /proc/[0-9]*/environ 2>/dev/null | cut -d/ -f3 | grep -vx "$$"; }
trap '"$t" server stop >/dev/null 2>&1; kill $model 2>/dev/null; HOME=/; kill $(ours) 2>/dev/null; sleep 1; kill -9 $(ours) 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
mkdir -m 700 "$dir/run" "$dir/tmp"; export XDG_RUNTIME_DIR="$dir/run" TMPDIR="$dir/tmp"
export TTB59_SOCKET="$dir/s.sock" SHELL=/bin/bash HOME="$dir/home"; export PATH="$dir/bin:$there:$PATH"; ln -s "$t" "$dir/bin/ttb59"
port=$((20000 + RANDOM % 20000)); python3 -I "$here/model.py" $port & model=$!
url="http://127.0.0.1:$port/v1"; h=$HOME; bad=0
check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2" | grep -v '^ *$'; bad=1; fi; }
mkdir -p $h/.config/opencode $h/.config/crush $h/.pi/agent $h/.omp/agent; git init -q "$dir/work"
echo '{"provider":{"mock":{"npm":"@ai-sdk/openai-compatible","options":{"baseURL":"'$url'","apiKey":"x"},"models":{"m":{}}}},"model":"mock/m","small_model":"mock/m","autoupdate":false}' > $h/.config/opencode/opencode.json
echo '{"providers":{"mock":{"type":"openai-compat","base_url":"'$url'","api_key":"x","models":[{"id":"m","name":"m","context_window":32000,"default_max_tokens":1000}]}},"models":{"large":{"provider":"mock","model":"m"},"small":{"provider":"mock","model":"m"}},"options":{"disable_provider_auto_update":true}}' > $h/.config/crush/crush.json
echo '{"providers":{"mock":{"baseUrl":"'$url'","api":"openai-completions","apiKey":"x","models":[{"id":"m"}]}}}' > $h/.pi/agent/models.json
printf 'providers:\n  mock:\n    baseUrl: %s\n    api: openai-completions\n    apiKey: x\n    models:\n      - id: m\n        name: m\n        contextWindow: 32000\n        maxTokens: 1000\n' $url > $h/.omp/agent/models.yml
mkdir -p $h/.prime/agent $h/.empryo $h/.config/muse; cp $h/.pi/agent/models.json $h/.prime/agent/
echo '{"providers":[{"id":"mock","name":"mock","baseURL":"'$url'","envVar":"MOCK_KEY","models":["m"]}],"defaultModel":"mock/m"}' > $h/.empryo/config.json; export MOCK_KEY=x
echo '{"schema_version":1,"provider":"meta","model":"m","endpoint_transport":{"base_url":"'$url'","auth":"command","bearer_command":["echo","x"]},"model_catalog":[{"provider_id":"meta","profile_id":"muse","model_id":"m","context_limit":100000,"is_default":true,"display_label":"m"}]}' > $h/.config/muse/settings.json
[[ "$*" != *jcode* ]] || printf x | timeout 20 jcode provider add mock --base-url $url --model m --api-key-stdin --set-default >/dev/null 2>&1
# What a first start asks before it takes a prompt.
greeted() { case $1 in muse) sleep 6; "$t" send $2 --enter; sleep 4; "$t" send $2 --enter; sleep 2;; empryo) sleep 6; "$t" send $2 --key Escape; sleep 2;; jcode) sleep 10; "$t" send $2 --key Down; "$t" send $2 --enter; sleep 5;; esac; }
# With a plugin around, OpenCode installs this first, which can take minutes.
if [[ "${*:-opencode}" == *opencode* ]]; then (cd $h/.config/opencode && timeout 60 npm i --no-fund --no-audit "@opencode-ai/plugin@$(opencode --version)" >/dev/null 2>&1); fi
for a in "${@:-opencode crush pi omp}"; do for a in $a; do
  "$t" hooks install $a >/dev/null || bad=1
  case $a in pi | omp | prime-agent) line="$a --provider mock --model m";; *) line=$a;; esac
  p=%$("$t" new "$dir/work" >/dev/null; "$t" pane ls --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
  "$t" wait $p --until free --timeout 5 >/dev/null; "$t" send $p "$line" --enter; greeted $a $p
  # The first start downloads things and can take long.
  case $a in opencode) sign='Ask anything';; *) sign=;; esac
  for _ in $(seq ${TRIES:-60}); do sleep 1; s=$("$t" capture $p); [[ -n $sign && $s == *"$sign"* ]] && break; [[ $a == jcode || $a == muse ]] && break; [[ -z $sign && $("$t" agents --json) == *'"status":"idle"'*'"session_id":"'[^\"]* ]] && break; done; sleep 1
  "$t" send $p 'hello there'; sleep 0.5; "$t" send $p --enter
  check "$a works" "$("$t" wait $p --until working --timeout 8 --json)" '"matched":true'
  r=$("$t" wait $p --until done --timeout 12 --json); check "$a is done" "$r" '"matched":true'
  check "$a's hooks said so, with the session" "$(echo "$r" | grep -c '"session_id":"[^"]')" 1
  [ $bad = 0 ] || "$t" capture $p | grep -v '^ *$' | tail -25
done; done
# Each goes on with its conversation in a new server.
"$t" pane ls --json > "$dir/before"; "$t" server stop >/dev/null; sleep 3; "$t" ls >/dev/null
late=0; for _ in $(seq 40); do sleep 1; n=0; for p in $("$t" pane ls --json | grep -o '"pane":[0-9]*' | cut -d: -f2); do [[ $("$t" capture %$p) == *"all good"* ]] && n=$((n + 1)) || { [ $((++late % 12)) = 0 ] && "$t" send %$p --key Escape; }; done; [ $n = $(grep -o '"pane":' "$dir/before" | wc -l) ] && break; done
check "after a restart each is back in its conversation" "$n" "$(grep -o '"pane":' "$dir/before" | wc -l)"
check "and running" "$("$t" agents --json | grep -o '"agent":"[a-z-]*"' | wc -l)" "$(grep -o '"pane":' "$dir/before" | wc -l)"
[ $bad = 0 ] || for p in $("$t" pane ls --json | grep -o '"pane":[0-9]*' | cut -d: -f2); do "$t" capture %$p | grep -v '^ *$' | tail -12; done
for p in $("$t" pane ls --json | grep -o '"pane":[0-9]*' | cut -d: -f2); do "$t" send %$p --key C-c; "$t" send %$p --key C-c; "$t" send %$p --key C-d; done; sleep 1
exit $bad
