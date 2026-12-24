#!/usr/bin/env bash
# Setting ttb59 up on Windows, updating it, and Linux machines from there: one inside WSL, and the same
# over ssh. Changes this user's registry and adds a distribution, so it is for a throwaway machine.
# Run from Git's bash. Usage: scripts/win-install.sh FOLDER-WITH-THE-ZIP [root file system for WSL]
set -uo pipefail
dir=$(mktemp -d); w=$(cygpath -m "$dir"); zip=$(ls "$1"/ttb59-*-windows-*.zip); cpu=${zip##*-windows-}; cpu=${cpu%.zip}; rootfs=${2:-}
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' TTB59_CONFIG_DIR="$w/conf" TTB59_SOCKET="$w/s.sock" TTB59_UPDATE_URL="file:///$w/feed"
mkdir -p "$dir/conf" "$dir/feed" "$dir/work"; wtar="$SYSTEMROOT/System32/tar.exe"
trap 'timeout 10 "$t" server stop >/dev/null 2>&1; [ -z "$rootfs" ] || wsl.exe --unregister ttb >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2" | head -20; bad=1; fi; }
"$wtar" -xf "$(cygpath -m "$zip")" -C "$w"; home=$(ls -d "$dir"/ttb59-*); t=$home/ttb59.exe; v=${home##*-}
r() { timeout ${T:-60} "$t" "$@" 2>&1; }
check "the zip has it all" "$(ls "$home")" ttb59w.exe
menu="$APPDATA/Microsoft/Windows/Start Menu/Programs/ttb59.lnk"
was=$(reg query 'HKCU\Environment' /v Path 2>&1)
check "setup" "$(T=130 r setup --explorer)" "Start menu"
check "an entry in the Start menu" "$([ -f "$menu" ] && echo there)" there
check "on PATH" "$(reg query 'HKCU\Environment' /v Path)" "$(cygpath -w "$home")"
check "Explorer's menu" "$(reg query 'HKCU\Software\Classes\Directory\Background\shell\ttb59\command' /ve)" 'ttb59w.exe" "%V\."'
check "among the apps" "$(reg query 'HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\ttb59' /v DisplayVersion)" "$v"
r setup --remove >/dev/null
check "and all of it goes" "$([ -f "$menu" ] && echo there; reg query 'HKCU\Software\Classes\Directory\shell\ttb59' 2>&1; reg query 'HKCU\Environment' /v Path 2>&1 | grep -c ttb59)" $'unable to find the specified registry key or value.\r\n0'
# The setup program: into a folder of its own, over itself while its server runs, and away again.
s=$(ls "$1"/ttb59-*-setup.exe); to="$w/set up/ttb59"; I() { timeout 100 "$to/ttb59.exe" "$@" 2>&1; }
timeout 200 "$s" --quiet --to "$(cygpath -w "$to")"; check "the setup program installs" "$? $(I version)" "0 ttb59 $v"
check "all of it" "$(ls "$to" "$to/licenses")" LICENSE; check "in the Start menu" "$([ -f "$menu" ] && echo there)" there
I new "$w/work" --name kept >/dev/null; timeout 200 "$s" --quiet --to "$(cygpath -w "$to")"; check "again while it runs" "$? $(I ls)" kept
check "Windows knows how it goes" "$(reg query 'HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\ttb59' /v UninstallString)" 'setup --remove --files'
I setup --remove --files >/dev/null; for _ in $(seq 80); do [ -e "$to" ] || break; sleep 0.5; done
check "and away" "$(ls -A "$to" 2>&1; [ -f "$menu" ] && echo there)" "No such file"
# A folder named data beside the program keeps everything there.
mkdir "$home/data"; (unset TTB59_CONFIG_DIR TTB59_SOCKET; r new "$w/work" --name kept >/dev/null; check "a portable folder" "$(r ls; ls "$home/data")" kept; r server stop >/dev/null); rm -rf "$home/data"
# A worktree with a script and a task, at PowerShell.
export GIT_AUTHOR_NAME=me GIT_AUTHOR_EMAIL=me@example.org GIT_COMMITTER_NAME=me GIT_COMMITTER_EMAIL=me@example.org
(cd "$dir/work" && git init -q -b main . && mkdir .ttb59 && printf '#!/bin/sh\necho "set up $TTB59_WORKTREE_NAME in $(basename "$PWD")" | tee made\n' > .ttb59/setup && chmod +x .ttb59/setup && printf 'local.env\n' > .gitignore && cp .gitignore .worktreeinclude && echo x > local.env && git add -A && git commit -qm one)
r new "$w/work" --name git >/dev/null
check "a worktree" "$(cd "$dir/work" && r worktree new one --setup 'echo "then this"')" "branch"
sleep 6; check "its script ran" "$(cat "$dir/work/.ttb59/worktrees/one/made")" "set up one in one"; check "ignored files come along" "$(cat "$dir/work/.ttb59/worktrees/one/local.env")" x
p=%$(r pane ls --all --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); check "and what was asked for after it" "$(r capture "$p")" $'\nthen this'
r server stop >/dev/null
# The same program under another version, one of the same length.
other=9${v:1}; mkdir -p "$dir/make/ttb59-$other/linux"
for f in ttb59.exe ttb59w.exe; do LC_ALL=C sed -b "s/${v//./\\.}/$other/g" "$home/$f" > "$dir/make/ttb59-$other/$f"; done
f=ttb59-$other-windows-$cpu.zip; "$wtar" -a -cf "$w/feed/$f" -C "$w/make" "ttb59-$other"; (cd "$dir/feed" && sha256sum "$f" | sed 's/ \*/  /' > SHA256SUMS)
printf '{"assets":[{"name":"%s","browser_download_url":"file:///%s"},{"name":"SHA256SUMS","browser_download_url":"file:///%s"}]}' "$f" "$w/feed/$f" "$w/feed/SHA256SUMS" > "$dir/feed/latest"
r new "$w/work" --name before >/dev/null
check "a new version is out" "$(r update --check)" "$other is out"
check "it is put in place while the old one runs" "$(r update)" "$other is installed"
check "and is the one there" "$(r version)" "$other"
check "the server kept running" "$(r server status; r ls)" before
r server restart >/dev/null; check "and starts anew as the new one" "$(r server status --json)" "$other"
r update >/dev/null; "$wtar" -xf "$(cygpath -m "$zip")" -C "$w"
# Linux, inside and over ssh.
if [ -n "$rootfs" ]; then
    r server stop >/dev/null
    wsl.exe --import ttb "$w/wsl" "$(cygpath -m "$rootfs")" --version 1 2>&1 | tr -d '\0'
    L() { timeout 200 wsl.exe -d ttb -- sh -c "$1" 2>&1; }
    has=$(L 'echo "$(uname -s)-$((40+2))"' | tr -d '\0'); if [[ "$has" == *"is not installed"* ]]; then echo "skip Linux: this Windows has no WSL"; rootfs=; fi
fi
if [ -n "$rootfs" ]; then
    check "WSL runs" "$has" Linux-42
    check "it is among the machines" "$(r machine ls)" "wsl:ttb"
    check "ttb59 goes there" "$(r machine install wsl:ttb; echo "code $?")" "code 0"
    r -m wsl:ttb new /tmp --name inside >/dev/null; check "a workspace there" "$(r -m wsl:ttb ls)" inside
    p=%$(r -m wsl:ttb pane ls --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
    r -m wsl:ttb send "$p" 'echo $((40+2)) $(uname -s)' --enter; sleep 1; check "with a Linux shell" "$(r -m wsl:ttb capture "$p")" "42 Linux"
    L 'apt-get update -q >/dev/null 2>&1; DEBIAN_FRONTEND=noninteractive apt-get install -qy --no-install-recommends openssh-server >/dev/null 2>&1; mkdir -p /run/sshd /root/.ssh; echo root:letmein | chpasswd; ls /usr/sbin/sshd'
    ssh-keygen -qt ed25519 -N '' -f "$dir/key"; L "echo '$(cat "$dir/key.pub")' > /root/.ssh/authorized_keys; chmod 700 /root/.ssh; chmod 600 /root/.ssh/authorized_keys; mkdir -p /srv/www; echo served > /srv/www/file"
    # Only you may read a key.
    icacls "$(cygpath -w "$dir/key")" /inheritance:r /grant:r "$USERNAME:F" >/dev/null
    wsl.exe -d ttb -- sh -c '/usr/sbin/sshd -D -p 2222 -o UsePAM=no -o PermitRootLogin=yes' >"$dir/sshd" 2>&1 & sshd=$!
    sleep 2
    r machine add box root@127.0.0.1:2222 -- -v -i "$w/key" -o StrictHostKeyChecking=no -o "UserKnownHostsFile=$w/known" >/dev/null
    check "over ssh" "$(r -m box ls)" inside
    r -m box send "$p" 'exit' --enter; r -m box new /srv --name far >/dev/null; check "another workspace" "$(r -m box ls)" far
    r -m box server stop >/dev/null
    # More than once: it has been seen to hang.
    for i in $(seq ${INSTALLS:-6}); do
        from=$EPOCHREALTIME; got=$(T=25 r machine install box; echo "code $?"); check "installing over ssh, $i" "$got" "code 0"
        if [[ "$got" != *"code 0"* ]]; then echo "from $from to $EPOCHREALTIME"; L 'ls -l ~/.local/bin; ps axo pid,ppid,etimes,stat,args'; tasklist.exe | grep -i ssh; ls -l "$home/linux"; fi
    done
    # CONTROL, for once: whose hang is it?
    cat > "$dir/control.ps1" <<'P'
param($Ssh, $Key, $Known, $Times)
$bad = 0
foreach ($i in 1..$Times) {
  $s = [Diagnostics.ProcessStartInfo]::new($Ssh); $s.UseShellExecute = $false; $s.CreateNoWindow = $true
  $s.RedirectStandardInput = $true; $s.RedirectStandardOutput = $true; $s.RedirectStandardError = $true
  foreach ($a in '-T', '-v', '-p', '2222', '-i', $Key, '-o', 'StrictHostKeyChecking=no', '-o', "UserKnownHostsFile=$Known", 'root@127.0.0.1', 'uname -sm') { $s.ArgumentList.Add($a) }
  $p = [Diagnostics.Process]::Start($s); $p.StandardInput.Close(); $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync()
  if (!$p.WaitForExit(12000)) { $bad++; $p.Kill($true); "  hung at: $(($e.Result.Trim() -split "`n")[-1])" }
}
"control $Ssh without ttb59: $bad of $Times hung"
P
    gits=$(cygpath -w "$(command -v ssh)"); wins='C:\Windows\System32\OpenSSH\ssh.exe'; echo "git's: $gits"; ls -l /c/Windows/System32/OpenSSH/ssh.exe
    for x in "$gits" "$wins"; do timeout 200 pwsh -NoProfile -File "$(cygpath -w "$dir/control.ps1")" "$x" "$w/key" "$w/known" 200; done
    n=0; for i in $(seq 200); do timeout 12 ssh -T -v -p 2222 -i "$w/key" -o StrictHostKeyChecking=no -o "UserKnownHostsFile=$w/known" root@127.0.0.1 'uname -sm' >"$dir/o" 2>"$dir/e" </dev/null || { n=$((n + 1)); echo "  hung at: $(tail -1 "$dir/e")"; }; done; echo "control git's from bash: $n of 200 hung"
    n=0; for i in $(seq 100); do PATH="/c/Windows/System32/OpenSSH:$PATH" timeout 12 "$t" machine install box >"$dir/o" 2>&1 || { n=$((n + 1)); echo "  hung at: $(tail -1 "$dir/o")"; }; done; echo "control ttb59 with Windows' ssh: $n of 100 hung"; head -c 300 "$dir/o"
    n=0; for i in $(seq 100); do timeout 12 "$t" machine install box >"$dir/o" 2>&1 || { n=$((n + 1)); echo "  hung at: $(tail -1 "$dir/o")"; }; done; echo "control ttb59 with git's ssh: $n of 100 hung"
    # A password: asked for in a pane, kept, used without a terminal, and forgotten.
    r machine add pw root@127.0.0.1:2222 -- -o PubkeyAuthentication=no -o StrictHostKeyChecking=no -o "UserKnownHostsFile=$w/known" >/dev/null
    r new "$w/work" --name local >/dev/null; sleep 4; q=%$(r pane ls --all --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
    r send "$q" "& '$(cygpath -m "$t")' -m pw ls" --enter; sleep 5; check "a password is asked for" "$(r capture "$q")" "password:"
    r send "$q" letmein --enter; sleep 1; check "and offered to be kept" "$(r capture "$q")" "Keep it in the keychain"
    r send "$q" y --enter; sleep 4; check "it lets one in" "$(r capture "$q")" WORKSPACE
    check "it was kept" "$(r -m pw ls)" WORKSPACE; check "and is forgotten" "$(r machine forget pw)" "forgot 1"
    kill $sshd 2>/dev/null; cat "$dir/sshd"
fi
exit $bad
