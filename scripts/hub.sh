#!/usr/bin/env bash
# The GitHub tab: lists, labels, more than a page, stacks, files of a pull request, remotes and
# trouble. A stand-in for curl answers, so nothing leaves the computer. Usage: scripts/hub.sh bin/ttb
set -uo pipefail
here=$(realpath "$(dirname "$0")"); fake=$(mktemp -d); mkdir "$fake/bin"
cat > "$fake/bin/curl" <<'P'
#!/usr/bin/env python3
import json, os, re, sys, urllib.parse
conf = sys.stdin.read(); d = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
open(d + "/asked", "a").write(conf); open(d + "/argv", "a").write(" ".join(sys.argv) + "\n")
def item(n, title, **k): return dict({"number": n, "title": title, "state": "open", "updated_at": "2026-01-01T00:00:00Z", "user": {"login": "someone"}, "labels": []}, **k)
def pull(n, title, head, base): return item(n, title, head={"ref": head, "label": "them:" + head, "repo": {"full_name": "them/thing"}}, base={"ref": base, "repo": {"full_name": "them/thing"}}, labels=[{"name": "ready"}] if n == 22 else [])
if "user-attachments" in conf:
    import base64; sys.stdout.buffer.write(base64.b64decode("iVBORw0KGgoAAAANSUhEUgAAAHgAAABQCAIAAABd+SbeAAAAqElEQVR4nO3QAQkAIADAMKMYxf6ltIXCHTzA2dhr6kLj+cEngQbdCjToVqBBtwINuhVo0K1Ag24FGnQr0KBbgQbdCjToVqBBtwINuhVo0K1Ag24FGnQr0KBbgQbdCjToVqBBtwINuhVo0K1Ag24FGnQr0KBbgQbdCjToVqBBtwINuhVo0K1Ag24FGnQr0KBbgQbdCjToVqBBtwINuhVo0K1Ag24FGnSrA1n2bX77uA12AAAAAElFTkSuQmCC") + b"\nttb-status 200\n")
if "/graphql" in conf:
    b = {"nodes": [{"commit": {"statusCheckRollup": {"contexts": {"checkRunCountsByState": [{"state": "SUCCESS", "count": 4}, {"state": "FAILURE", "count": 1}], "statusContextCountsByState": []}}}}]}
    json.loads(json.loads(re.search(r'data = ("(?:[^"\\]|\\.)*")', conf).group(1))); print(json.dumps({"data": {"repository": {"p21": {"number": 21, "reviewDecision": "CHANGES_REQUESTED", "mergeable": "MERGEABLE", "commits": b}}}})); print("ttb-status 200"); sys.exit()
said = d + "/said"  # Comments that were sent.
if '/comments"\ndata = ' in conf:
    if os.path.exists(d + "/down"): print('{"message": "Resource not accessible"}\nttb-status 403'); sys.exit()
    raw = re.search(r'data = "((?:[^"\\]|\\.)*)"', conf).group(1); open(said, "a").write(json.dumps(json.loads(re.sub(r"\\(.)", r"\1", raw))["body"]) + "\n")
    print("{}\nttb-status 201"); sys.exit()
for url in re.findall(r'url = "https://api.github.com/([^"]*)"', conf):
    code, out = 200, []
    if os.path.exists(d + "/down"): code, out = 403, {"message": "API rate limit exceeded"}
    elif "repos/secret/" in url and "second-secret" not in conf: code, out = 404, {"message": "Not Found"}
    elif "/reviews" in url: out = [{"state": "APPROVED", "user": {"login": "ann"}}]
    elif "/check-runs" in url: out = {"check_runs": [{"name": "unit tests", "status": "completed", "conclusion": "failure"}]}
    elif "/status?" in url: out = {"statuses": []}
    elif "search/issues" in url:
        q = urllib.parse.unquote(re.search(r"q=([^&]*)", url).group(1)); open(d + "/searched", "a").write(q + "\n")
        out = {"total_count": 1, "items": [item(9, "Broken in its text", comments=2)] if "body" in q else [item(7, "Broken thing", comments=1, labels=[{"name": "bug"}])] if "roken" in q else []}
    elif "labels=" in url: out = [item(7, "Broken thing", labels=[{"name": "bug"}])] if "labels=bug" in url else [item(22, "Upper", pull_request={})]
    elif "/issues?" in url and "page=2" in url: out = [item(60, "From long ago")]
    elif "/issues?" in url: out = [item(7, "Broken thing", comments=1, labels=[{"name": "bug"}])] + [item(100 + i, "Filler") for i in range(49)]
    elif "/pulls?" in url: out = [pull(21, "Lower", "low", "main"), pull(22, "Upper", "up", "low")]
    elif url.endswith("/files?per_page=100"): out = [{"filename": "src/a.txt", "status": "modified", "additions": 1, "deletions": 1, "patch": "@@ -1 +1 @@\n-was here\n+is here"}]
    elif "/comments" in url: out = [{"user": {"login": "other"}, "created_at": "2026-01-02T00:00:00Z", "body": "I see it *too*"}] + ([{"user": {"login": "me"}, "body": json.loads(x)} for x in open(said)] if os.path.exists(said) else [])
    elif "/pulls/" in url and "diff" in " ".join(sys.argv): out = None; print("diff --git a/z b/z\n--- a/z\n+++ b/z\n@@ -1 +1 @@\n-whole\n+all of it")
    elif "/pulls/" in url: out = dict(pull(22, "Upper", "up", "low"), additions=1, deletions=1, mergeable_state="unstable")
    else: out = item(int(url.split("/")[-1]), "Broken thing", body="- step **one**\n\n![a shot](https://github.com/user-attachments/assets/1)\n\n![elsewhere](https://example.org/x.png)\n\nafter it")
    if out is not None: sys.stdout.write(json.dumps(out))
    sys.stdout.write("\nttb-status %d\n" % code)
P
cat > "$fake/bin/gh" <<'P'
#!/bin/sh
case "$*" in
  "auth status"*) echo "  ✓ Logged in to github.com account first (x)" >&2; echo "  ✓ Logged in to github.com account second (x)" >&2 ;;
  *"--user second") echo second-secret ;;
  "auth token"*) echo gh-secret ;;
esac
P
chmod +x "$fake/bin/gh"; chmod +x "$fake/bin/"*
export PATH="$fake/bin:$PATH"; unset GH_TOKEN GITHUB_TOKEN
. "$here/inside.sh"
trap 'outer server stop >/dev/null 2>&1; inner server stop >/dev/null 2>&1; rm -rf "$dir" "$fake"' EXIT
git init -q -b main . 2>/dev/null; git remote add origin git@github.com:me/thing.git; git remote add upstream https://github.com/them/thing
pre G; sleep 0.8; s=$(screen); check "the project a fork is of" "$s" "them/thing"; check "issues are listed" "$s" "#7 Broken thing"; check "with their labels" "$s" "bug"
check "the login isn't on the command line" "$(cat "$fake/argv" | grep -c gh-secret)" 0; check "but is used" "$(cat "$fake/asked")" "Bearer gh-secret"
key f; sleep 0.3; check "the filters are asked for" "$(screen)" "Show Open"; key --enter; sleep 0.8; s=$(screen); check "and switch to what is closed" "$s" "Show Closed"
key f; sleep 0.3; check "which is said when they are folded" "$(screen)" "× Closed only"; key o; sleep 0.8; check "and gone with it" "$(screen | grep -c "Closed only")" 0
key l; key 'bug' --enter; sleep 0.6; s=$(screen); check "one label" "$s" "× bug"; check "and only that" "$(echo "$s" | grep -c Filler)" 0; key l; sleep 0.3
outer send $p "$(printf '\e[B%.0s' $(seq 110))"; sleep 0.4; check "there is more" "$(screen)" "Load More"; key --enter; sleep 0.8; key --key up; check "and it comes" "$(screen)" "#60 From long ago"
key o; sleep 0.6; key o; sleep 0.3; key --key down --key down; key --enter; sleep 0.8; s=$(screen); check "an issue opens" "$s" "• step one"; check "with what was said" "$s" "I see it too"; check "its picture is shown" "$(echo "$s" | grep -c "a shot") $(grep -c "user-attachments/assets/1\"" "$fake/asked")" "0 1"; check "but none from elsewhere" "$(echo "$s" | grep -c elsewhere) $(grep -c example.org "$fake/asked")" "1 0"; key --key escape
pre G; key p; sleep 0.7; s=$(screen | grep -o '#2[12]' | tr -d '\n'); check "one that builds on another is above it" "$s" "#22#21"
s=$(screen); check "with its checks and reviews" "$s" "✗1/5 changes wanted"; key --key down --key down; key --enter; sleep 0.8; s=$(screen); check "a pull request opens" "$s" "them:up → low"; check "with whether it can be merged" "$s" "Can be merged"; check "who said what" "$s" "ann: ✓ approved"; check "and its checks" "$s" "✗ unit tests: failure"; key --key escape; pre G; key --key down --key down --key down; check "its files are listed" "$(screen)" "src/a.txt"; key --enter; sleep 0.3; check "a file opens as a patch" "$(screen)" "is here"; key --key escape
pre G; key --key up --key up --key up --key up; key --key down --key down; key d; sleep 0.7; check "d shows all of it" "$(screen)" "all of it"; key --key escape
pre G; key u; check "the remotes" "$(screen)" "me/thing"; key 'me/' --enter; sleep 0.7; check "another remote" "$(grep -c "repos/me/thing/pulls" "$fake/asked")" 1
touch "$fake/down"; key --key down; key r; sleep 0.8; s=$(screen); check "trouble is said" "$s" "limit for now"; check "and can be tried again" "$s" "Retry"
pre i; sleep 0.3; check "info names it" "$(screen)" "GitHub them/thing"
rm "$fake/down"; git remote set-url upstream https://github.com/secret/thing; pre G; key r; sleep 1.2; check "a second account is tried where the first sees nothing" "$(screen)" "#22"
git remote set-url upstream https://github.com/them/thing; git checkout -q -b low 2>/dev/null; key r; sleep 1; check "the pull request of this branch is on top" "$(screen)" "This Branch"
exit $bad
