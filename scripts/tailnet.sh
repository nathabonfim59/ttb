#!/usr/bin/env bash
# The modules: GitHub can be put away, and Tailscale is there once it is turned on, with its page, the code
# for a phone and the other machines. `tailscale` and `ssh` are stand-ins. Usage: scripts/tailnet.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); fake=$(mktemp -d); mkdir "$fake/bin"
cat > "$fake/bin/tailscale" <<J
#!/bin/sh
[ "\$1" = status ] || exit 0
echo asked >> "$fake/asked"; cat "$fake/state"
J
printf '#!/bin/sh\necho "$*" >> "%s/ssh"; exit 255\n' "$fake" > "$fake/bin/ssh"; chmod +x "$fake/bin/"*
near() { echo "\"$1\":{\"DNSName\":\"$1.tail1.ts.net.\",\"OS\":\"$2\",\"Online\":$3,\"TailscaleIPs\":[\"$4\"]}"; }
on() { echo "{\"BackendState\":\"Running\",\"Self\":{\"TailscaleIPs\":[\"127.0.0.1\"]},\"Peer\":{$(near gamebox linux true 127.0.0.2),$(near attic linux false 127.0.0.3),$(near pocket android true 127.0.0.4),$(near quiet windows true 240.0.0.1)}}" > "$fake/state"; }
echo '{"BackendState":"NeedsLogin","Self":{"TailscaleIPs":null}}' > "$fake/state"
export PATH="$fake/bin:$PATH"
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
seen() { for _ in $(seq 40); do s=$(screen); [[ "$s" == *"$1"* ]] && break; sleep 0.2; done; echo "$s"; }
none() { check "$1" "[$(grep -c -- "$3" <<<"$2")]" "[0]"; }
pick() { pre s; key "$1"; key --key enter; }
pre i; check "GitHub is there to begin with" "$(seen GitHub | head -1)" "GitHub"
pick module_github; key --key escape; s=$(screen | head -1); check "the panel stays" "$s" "Changes"; none "without GitHub, once that is off" "$s" GitHub; pre i; pre i
[ -e "$fake/asked" ] && s=asked || s=left; check "Tailscale isn't asked before it is wanted" "$s" left
pre s; key 'tailscale'; none "and has no page" "$(screen)" 'Tailscale…'; key --key escape; key --key escape
pick module_tailscale; key --key escape; pick 'Tailscale…'; s=$(seen "Log In"); check "signed out, there is a way in" "$s" "Log In…"; none "and nothing else yet" "$s" "Connect a Phone"
on; s=$(seen "Connect a Phone"); check "signing in is noticed" "$s" "Connect a Phone…"; check "the machines are listed" "$s" gamebox; check "one that is away says so" "$(grep attic <<<"$s")" offline; none "phones are no machines" "$s" pocket
check "one without ssh too" "$(grep quiet <<<"$s")" "ssh"
key 'phone' --enter; s=$(seen "http://127.0.0.1:5959"); if [[ "$s" == *"5959 is taken"* ]]; then echo "skip the code: port 5959 is taken"; else
    check "the code shows" "$s" "Works once"; check "drawn" "$s" "▀"; code=$(grep -oE '[A-Z0-9]{4}-[A-Z0-9]{4}' <<<"$s" | head -1)
    check "a phone gets in with it" "$(curl -s -m 9 -X POST "http://127.0.0.1:5959/pair?code=$code&name=Pocket")" token; check "which is said" "$(seen 'Paired with')" "Paired with Pocket"
    key n; s=$(seen "Works once"); check "there is another for the next" "$s" "Works once"; none "not the same" "$s" "$code"
    key --key escape; s=$(seen Paired); check "one step back is the page" "$s" "Turn Off Phone Access"; check "with the phone" "$s" "Pocket"
    kept="$dir/in/state/phones.json"; check "it is kept" "$(cat "$kept")" Pocket; key 'Pocket' --enter; check "forgetting asks first" "$(seen "Forget Pocket")" "Keep"; key --key right; key --key enter; sleep 0.5; none "it can be forgotten" "$(cat "$kept")" Pocket
    key 'turn off' --enter; sleep 0.6; check "and turned off" "$(curl -s -m 3 http://127.0.0.1:5959/ -o /dev/null -w '%{http_code}')" 000
fi
key --key escape; key --key escape
if timeout 1 bash -c '</dev/tcp/127.0.0.2/22' 2>/dev/null; then
    pre :; key "New Tab With" --enter; check "a new tab can be on one of them" "$(seen gamebox)" "Tailscale: gamebox"; none "but not on one without ssh" "$(screen)" "Tailscale: quiet"
    key gamebox --enter; s=$(seen "User name on"); check "it asks who you are there" "$s" "User name on gamebox"; key --key C-u; key 'me' --enter; sleep 1
    check "it connects by its address" "$(cat "$fake/ssh" 2>/dev/null)" "me@127.0.0.2"; check "and is kept" "$(cat "$dir/conf/servers.json" 2>/dev/null)" "gamebox"
else echo "skip the machines: no ssh server here"; fi
if [ "$bad" != 0 ]; then screen; fi
exit $bad
