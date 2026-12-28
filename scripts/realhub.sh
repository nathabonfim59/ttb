#!/usr/bin/env bash
# The GitHub tab against GitHub itself, signed in through its CLI. Only reads. Needs curl, gh, and a login in
# LOGIN, which goes into a folder of its own that is deleted again. Usage: LOGIN=… scripts/realhub.sh bin/ttb [owner/repository]
set -uo pipefail
here=$(realpath "$(dirname "$0")"); repo=${2:-cli/cli}; login=${LOGIN:?a token to sign in with}; unset LOGIN GH_TOKEN GITHUB_TOKEN; set -- "$1"
export GH_CONFIG_DIR; GH_CONFIG_DIR=$(mktemp -d); trap 'rm -rf "$GH_CONFIG_DIR"' EXIT
gh auth login --hostname github.com --with-token <<<"$login" || exit 1
unset login
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$GH_CONFIG_DIR"' EXIT
api() { gh api "repos/$repo/$1" -q "$2"; }
seen() { for _ in $(seq 40); do s=$(screen); grep -qE -- "$1" <<<"$s" && { echo "found"; return; }; sleep 0.5; done; echo "$s"; }
git init -q -b main . 2>/dev/null; git remote add origin "https://github.com/$repo"
pre G; n=$(api 'issues?state=open&sort=updated&direction=desc&per_page=20' '[.[]|select(.pull_request|not)][0].number'); check "its newest issue is listed" "$(seen "#$n ")" found
key p; n=$(api 'pulls?state=open&sort=updated&direction=desc&per_page=5' '.[0].number'); check "and its newest pull request" "$(seen "#$n ")" found
check "how pull requests are doing, which takes a login" "$(seen '(✓|●|✗)[0-9]')" found
# The list says "conflicts" as well, so only what the page itself says counts.
key --key down; key --enter; check "one opens, with whether it can be merged" "$(seen 'Can be merged|Has conflicts|an.t be merged yet|Behind the branch|A draft')" found
pre G; key o; n=$(api 'pulls?state=closed&sort=updated&direction=desc&per_page=5' '.[0].number'); check "closed ones" "$(seen "#$n ")" found
key o; sleep 1; git remote set-url origin "https://github.com/$repo-that-is-not-there"; key r; check "a repository one can't see is said, with every account tried" "$(seen 'ot Found|ot found|an.t see|no such|Retry')" found
if [ "$bad" != 0 ]; then screen; fi
exit $bad
