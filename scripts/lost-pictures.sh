#!/usr/bin/env bash
# Pictures of the window when another machine can't be reached any more, or shows another key. "devbox" is a real sshd of
# this user. Usage: SCENE=scripts/lost-pictures.sh scripts/looks.sh bin/ttb PICTURES-FOLDER [dark|light] [WIDTHxHEIGHT]
far="$dir/devbox"; mkdir -m 700 -p "$far/bin" "$far/conf" "$far/run"; mkdir -p "$far/api"; port=$((20000 + RANDOM % 20000))
for n in one two key; do ssh-keygen -qt ed25519 -N '' -f "$far/$n"; done; cp "$far/key.pub" "$far/allowed"; ln -s "$t" "$far/bin/ttb"
serve() {
    if [ -s "$far/sshd.pid" ]; then kill "$(cat "$far/sshd.pid")"; sleep 0.5; fi
    printf 'Port %s\nListenAddress 127.0.0.1\nHostKey %s\nPidFile %s\nAuthorizedKeysFile %s\nStrictModes no\nUsePAM no\nSetEnv TTB_SOCKET=%s TTB_CONFIG_DIR=%s PATH=%s\n' $port "$far/$1" "$far/sshd.pid" "$far/allowed" "$far/run/s.sock" "$far/conf" "$far/bin:/usr/bin:/bin" > "$far/sshd.conf"
    /usr/sbin/sshd -f "$far/sshd.conf" -E "$far/log"
}
there() { HOME="$far" TTB_CONFIG_DIR="$far/conf" TTB_SOCKET="$far/run/s.sock" "$t" "$@"; }
trap 'there server stop >/dev/null 2>&1; kill "$(cat "$far/sshd.pid")" 2>/dev/null; "$t" server stop >/dev/null 2>&1; kill $win $wm $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
# Ends the server's connections, and the login that stays for a moment, which would need no key.
cut_off() { there server restart >/dev/null; for s in "$dir"/by-*; do ssh -S "$s" -O exit x 2>/dev/null; done; }
says_so() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: $2, not $3"; fi; }
serve one; echo "devbox $(cut -d' ' -f1,2 "$far/one.pub")" > "$far/known"
"$t" machine rm build >/dev/null; "$t" machine add devbox devbox -- -o HostName=127.0.0.1 -o Port=$port -o User="$(id -un)" -o HostKeyAlias=devbox -o IdentityFile="$far/key" -o IdentitiesOnly=yes -o UserKnownHostsFile="$far/known" -o StrictHostKeyChecking=yes >/dev/null
printf 'PS1="\\[\\e[32m\\]sam@devbox\\[\\e[0m\\]:\\[\\e[34m\\]~/\\W\\[\\e[0m\\]\\$ "\n' > "$far/.bashrc"
there new "$far/api" --name api >/dev/null; there tab rename 1 "Migration" >/dev/null 2>&1; sleep 0.5
there send "%$(there pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)" "clear; printf 'Migrating orders\\n\\n  2024   done\\n  2025   done\\n  2026   running\\n\\n'" --enter
k ctrl+shift+o; w '@devbox '; sleep 1; k Return; sleep 3; w 'api'; sleep 1; k Return; sleep 2; shot lost-before
says_so "the window is there" "$(there ls | grep -c window)" 1
kill "$(cat "$far/sshd.pid")"; sleep 0.5; rm -f "$far/sshd.pid"; cut_off; sleep 2.5; shot lost
serve two; k Return; sleep 2.5; shot lost-key
k Return; sleep 0.8; shot lost-replace
k Right; k Return; sleep 3; shot lost-back
says_so "the new key is known" "$(grep -c "$(cut -d' ' -f2 "$far/two.pub")" "$far/known")" 1
says_so "and the window is there again" "$(there ls | grep -c window)" 1
if [ -n "${CLICK:-}" ]; then # The place of "Back to This Computer", from the picture `lost`, in its pixels over Z.
    kill "$(cat "$far/sshd.pid")"; sleep 0.5; rm -f "$far/sshd.pid"; cut_off; sleep 2.5; at 300 400; shot lost-again
    at ${CLICK/,/ } 1; sleep 1.5; shot lost-home; says_so "a click goes back to this computer" "$("$t" ls | grep -c window)" 1
fi
echo "$(ls "$pics" | grep -c "^$theme-lost") pictures"; tail -5 "$dir/win.log"
