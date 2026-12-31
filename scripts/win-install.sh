#!/usr/bin/env bash
# Setting ttb up on Windows, updating it, and Linux machines from there: one inside WSL, and the same
# over ssh. Changes this user's registry and adds a distribution, so it is for a throwaway machine.
# Run from Git's bash. Usage: scripts/win-install.sh FOLDER-WITH-THE-ZIP [root file system for WSL]
set -uo pipefail
dir=$(mktemp -d); w=$(cygpath -m "$dir"); zip=$(ls "$1"/ttb-*-windows-*.zip); cpu=${zip##*-windows-}; cpu=${cpu%.zip}; rootfs=${2:-}
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' TTB_CONFIG_DIR="$w/conf" TTB_SOCKET="$w/s.sock" TTB_UPDATE_URL="file:///$w/feed"
mkdir -p "$dir/conf" "$dir/feed" "$dir/work"; wtar="$SYSTEMROOT/System32/tar.exe"
trap 'timeout 10 "$t" server stop >/dev/null 2>&1; [ -z "$rootfs" ] || wsl.exe --unregister ttb >/dev/null 2>&1; rm -rf "$dir"' EXIT
bad=0; check() { if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; echo "$2" | head -20; bad=1; fi; }
"$wtar" -xf "$(cygpath -m "$zip")" -C "$w"; home=$(ls -d "$dir"/ttb-*); t=$home/ttb.exe; v=${home##*-}
r() { timeout ${T:-60} "$t" "$@" 2>&1; }
check "the zip has it all" "$(ls "$home")" ttbw.exe
menu="$APPDATA/Microsoft/Windows/Start Menu/Programs/ttb.lnk"
was=$(reg query 'HKCU\Environment' /v Path 2>&1)
# Without PowerShell in reach: a busy machine can take minutes to start it.
said=$(PATH="/usr/bin:$(cygpath "$SYSTEMROOT")/System32" r setup --explorer); check "setup" "$? $said" "0 "
check "an entry in the Start menu" "$([ -f "$menu" ] && echo there)" there
# Windows writes out the short names of folders above it.
check "which starts ttb at home" "$(TTB_LINK=$(cygpath -w "$menu") powershell.exe -NoProfile -NonInteractive -Command '$s = (New-Object -ComObject WScript.Shell).CreateShortcut($env:TTB_LINK); "$($s.TargetPath)|$($s.WorkingDirectory)"' 2>&1)" "\\$(basename "$dir")\\$(basename "$home")\\ttbw.exe|$USERPROFILE"
check "on PATH" "$(reg query 'HKCU\Environment' /v Path)" "$(cygpath -w "$home")"
check "Explorer's menu" "$(reg query 'HKCU\Software\Classes\Directory\Background\shell\ttb\command' /ve)" 'ttbw.exe" "%V\."'
check "among the apps" "$(reg query 'HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\ttb' /v DisplayVersion)" "$v"
r setup --remove >/dev/null
check "and all of it goes" "$([ -f "$menu" ] && echo there; reg query 'HKCU\Software\Classes\Directory\shell\ttb' 2>&1; reg query 'HKCU\Environment' /v Path 2>&1 | grep -c ttb)" $'unable to find the specified registry key or value.\r\n0'
# The setup program: into a folder of its own, over itself while its server runs, and away again.
s=$(ls "$1"/ttb-*-setup.exe); to="$w/set up/ttb"; I() { timeout 100 "$to/ttb.exe" "$@" 2>&1; }
timeout 200 "$s" --quiet --to "$(cygpath -w "$to")"; check "the setup program installs" "$? $(I version)" "0 ttb $v"
check "all of it" "$(ls "$to" "$to/licenses")" LICENSE; check "in the Start menu" "$([ -f "$menu" ] && echo there)" there
I new "$w/work" --name kept >/dev/null; timeout 200 "$s" --quiet --to "$(cygpath -w "$to")"; check "again while it runs" "$? $(I ls)" kept
check "Windows knows how it goes" "$(reg query 'HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\ttb' /v UninstallString)" 'setup --remove --files'
I setup --remove --files >/dev/null; for _ in $(seq 80); do [ -e "$to" ] || break; sleep 0.5; done
check "and away" "$(ls -A "$to" 2>&1; [ -f "$menu" ] && echo there)" "No such file"
# Passwords of many lengths and numbers, of before too, are all forgotten, and nothing past them is read.
cat > "$dir/many.ps1" <<'P'
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public static class Many {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Cred { public uint Flags, Type; public string Target, Comment; public long Written; public uint Size; public IntPtr Blob; public uint Persist, Count; public IntPtr Attributes; public string Alias, User; }
    [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool CredWriteW(ref Cred c, uint how);
    public static string Keep() {
        int kept = 0, last = 0; IntPtr b = Marshal.StringToHGlobalAnsi("none");
        for (int n = 1; n <= 12; n++) for (int i = 1; i <= n; i++) foreach (string name in new[] { "ttb", "ttb59" }) {
            Cred c = new Cred { Type = 1, Target = name + ": many" + n + ": " + new string('x', i * 13 + n), Size = 4, Blob = b, Persist = 2, User = "many" };
            if (CredWriteW(ref c, 0)) kept++; else last = Marshal.GetLastWin32Error();
        }
        return "kept " + kept + ", error " + last;
    }
}
'@
[Many]::Keep()
P
check "many passwords are kept" "$(powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "$w/many.ps1" 2>&1)" "kept 156, error 0"
said=; want=; for n in $(seq 12); do said="$said$(r machine forget many$n | head -2 | tr -d '\r') "; want="${want}forgot $((n * 2)) for many$n "; done; check "and all of them forgotten" "$said" "$want"
# A folder named data beside the program keeps everything there.
mkdir "$home/data"; (unset TTB_CONFIG_DIR TTB_SOCKET; r new "$w/work" --name kept >/dev/null; check "a portable folder" "$(r ls; ls "$home/data")" kept; r server stop >/dev/null); rm -rf "$home/data"
# A worktree with a script and a task, at PowerShell.
export GIT_AUTHOR_NAME=me GIT_AUTHOR_EMAIL=me@example.org GIT_COMMITTER_NAME=me GIT_COMMITTER_EMAIL=me@example.org
(cd "$dir/work" && git init -q -b main . && mkdir .ttb && printf '#!/bin/sh\necho "set up $TTB_WORKTREE_NAME in $(basename "$PWD")" | tee made\n' > .ttb/setup && chmod +x .ttb/setup && printf 'local.env\n' > .gitignore && cp .gitignore .worktreeinclude && echo x > local.env && git add -A && git commit -qm one)
r new "$w/work" --name git >/dev/null
check "a worktree" "$(cd "$dir/work" && r worktree new one --setup 'echo "then this"')" "branch"
sleep 6; check "its script ran" "$(cat "$dir/work/.ttb/worktrees/one/made")" "set up one in one"; check "ignored files come along" "$(cat "$dir/work/.ttb/worktrees/one/local.env")" x
p=%$(r pane ls --all --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2); check "and what was asked for after it" "$(r capture "$p")" $'\nthen this'
r server stop >/dev/null
# The same program under another version, one of the same length.
other=9${v:1}; mkdir -p "$dir/make/ttb-$other/linux"
for f in ttb.exe ttbw.exe; do LC_ALL=C sed -b "s/${v//./\\.}/$other/g" "$home/$f" > "$dir/make/ttb-$other/$f"; done
f=ttb-$other-windows-$cpu.zip; "$wtar" -a -cf "$w/feed/$f" -C "$w/make" "ttb-$other"; (cd "$dir/feed" && sha256sum "$f" | sed 's/ \*/  /' > SHA256SUMS)
printf '{"assets":[{"name":"%s","browser_download_url":"file:///%s"},{"name":"SHA256SUMS","browser_download_url":"file:///%s"}]}' "$f" "$w/feed/$f" "$w/feed/SHA256SUMS" > "$dir/feed/latest"
r new "$w/work" --name before >/dev/null
check "a new version is out" "$(r update --check)" "$other is out"
check "it is put in place while the old one runs" "$(r update)" "$other is installed"
check "and is the one there" "$(r version)" "$other"
check "the server kept running" "$(r server status; r ls)" before
r server restart >/dev/null; check "and starts anew as the new one" "$(r server status --json)" "$other"
r update >/dev/null; "$wtar" -xf "$(cygpath -m "$zip")" -C "$w"
# A machine behind an ssh that hangs at every other call, as Git's does now and then. This computer is the machine.
mkdir -p "$dir/usr/bin"; cat > "$dir/hang.cs" <<'C'
using System; using System.Diagnostics; using System.IO; using System.Threading;
class P { static int Main() {
    string count = Environment.GetEnvironmentVariable("CALLS"), line = Environment.CommandLine;
    File.AppendAllText(count, "call\n"); if (File.ReadAllLines(count).Length % 2 == 1) Thread.Sleep(90000);
    if (line.Contains("uname -sm")) { Console.Write(Environment.GetEnvironmentVariable("THERE") + "\n"); return 0; }
    if (line.Contains("cat >")) { Console.Write("go\n"); Console.Out.Flush(); using (var f = File.Create(count + ".got")) Console.OpenStandardInput().CopyTo(f); return 0; }
    var i = new ProcessStartInfo(Environment.GetEnvironmentVariable("OURS"), "server bridge") { UseShellExecute = false }; i.EnvironmentVariables.Remove("TTB_MACHINE");
    var p = Process.Start(i); p.WaitForExit(); return p.ExitCode; } }
C
powershell.exe -NoProfile -Command "Add-Type -Path '$w/hang.cs' -OutputAssembly '$w/usr/bin/ssh.exe' -OutputType ConsoleApplication" 2>&1
r new "$w/work" --name here >/dev/null; r machine add stuck me@stuck.example >/dev/null
hung() { (export CALLS="$w/calls" OURS="$(cygpath -m "$t")" THERE="Linux $([ "$cpu" = arm64 ] && echo aarch64 || echo x86_64)" SSH_AUTH_SOCK=/tmp/none PATH="$dir/usr/bin:$PATH"; T=150 r "$@"; echo "code $?"); }
got=$(hung machine install stuck); check "an ssh that hangs is started again" "$(grep -c 'trying again' <<< "$got") $(tail -1 <<< "$got") $(wc -l < "$dir/calls" | tr -d ' ') calls" "2 code 0 4 calls"
check "and the whole program goes there" "$(cmp "$dir/calls.got" "$home/linux/ttb" && echo same)" same
got=$(hung -m stuck ls); check "commands get through too" "$got" here; check "after one that hung" "$got" "trying again"
r machine rm stuck >/dev/null; r server stop >/dev/null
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
    check "ttb goes there" "$(r machine install wsl:ttb; echo "code $?")" "code 0"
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
    # More than once: with the ssh of Git it now and then hung.
    # With keys in Git's own agent that one is still used, and started again when it hangs.
    if [ -n "${GIT_AGENT:-}" ]; then eval "$(ssh-agent)" >/dev/null; ssh-add "$dir/key" 2>&1; echo "with $SSH_AUTH_SOCK"; fi
    for i in $(seq ${INSTALLS:-6}); do
        from=$EPOCHREALTIME; got=$(T=${GIT_AGENT:+1}25 r machine install box; echo "code $?"); check "installing over ssh, $i" "$got" "code 0"; [[ "$got" == *"trying again"* ]] && echo "     $i was started again"
        if [[ "$got" != *"code 0"* ]]; then echo "from $from to $EPOCHREALTIME"; L 'ls -l ~/.local/bin; ps axo pid,ppid,etimes,stat,args'; tasklist.exe | grep -i ssh; ls -l "$home/linux"; fi
    done
    [ -n "${GIT_AGENT:-}" ] && { ssh-agent -k >/dev/null; unset SSH_AUTH_SOCK SSH_AGENT_PID; }
    # A password: asked for in a pane, kept, used without a terminal, and forgotten.
    r machine add pw root@127.0.0.1:2222 -- -o PubkeyAuthentication=no -o StrictHostKeyChecking=no -o "UserKnownHostsFile=$w/known" >/dev/null
    r new "$w/work" --name local >/dev/null; sleep 4; q=%$(r pane ls --all --json | grep -o '"pane":[0-9]*' | tail -1 | cut -d: -f2)
    r send "$q" "& '$(cygpath -m "$t")' -m pw ls" --enter; sleep 5; check "a password is asked for" "$(r capture "$q")" "password:"
    r send "$q" letmein --enter; sleep 1; check "and offered to be kept" "$(r capture "$q")" "Keep it in the keychain"
    r send "$q" y --enter; sleep 4; check "it lets one in" "$(r capture "$q")" WORKSPACE
    check "it was kept" "$(r -m pw ls)" WORKSPACE; check "and is forgotten" "$(r machine forget pw)" "forgot 1"
    # Ports kept for a machine, each with an ssh of its own here. WSL has the same network, so both ends can be asked from here.
    until_shown() { for _ in $(seq 80); do s=$(r capture "$q"); [[ "$s" == *"$1"* ]] && break; sleep 0.25; done; echo "$s"; }
    page() { curl -s -m 3 "http://127.0.0.1:$1/page.txt" | tr -d '\r\n'; }
    opens() { local got; for _ in $(seq $3); do got=$(page $2); [ "$got" = kept-page ] && break; sleep 0.5; done; check "$1" "$got" kept-page; }
    closes() { local got; for _ in $(seq 40); do got=$(page $2); [ -z "$got" ] && break; sleep 0.5; done; check "$1" "[$got]" "[]"; }
    serve() { python -m http.server "$1" --bind 127.0.0.1 --directory "$w/work" >/dev/null 2>&1 & }
    echo kept-page > "$dir/work/page.txt"; serve 28102; web=$!; opens "a program of this computer" 28102 40
    r machine ports box add R 28101:28102 >/dev/null; r machine ports box add 28103:28102 >/dev/null; r -m box new /srv --name ported >/dev/null
    r send "$q" "clear; & '$(cygpath -m "$t")' -m box attach ported" --enter; check "a workspace with ports" "$(until_shown ' ported ')" " ported "
    opens "a port of this computer is there" 28101 60; opens "one from there is here" 28103 60; check "the command line knows it" "$(r machine ports box | grep -c open)" 2
    r machine ports box off R 28101:28102 >/dev/null; closes "switched off it closes" 28101; r machine ports box on R 28101:28102 >/dev/null; opens "and opens again" 28101 60
    serve 28104; held=$!; opens "something has that port" 28104 40
    # The line at the bottom says it.
    r machine ports box add 28104:28102 >/dev/null
    check "a taken port says so" "$(until_shown 'port 28104 is taken')" "port 28104 is taken"; kill $held; wait $held 2>/dev/null
    opens "and it opens once it is free" 28104 90
    # One that listens on ::1 alone, and starts after the port was opened.
    echo six-page > "$dir/six.txt"; r machine ports box add R 28106:28107 >/dev/null; sleep 6
    python -m http.server 28107 --bind ::1 --directory "$w" >/dev/null 2>&1 & six=$!
    for _ in $(seq 60); do got=$(curl -s -m 3 http://127.0.0.1:28106/six.txt | tr -d '\r\n'); [ "$got" = six-page ] && break; sleep 0.5; done; check "a program on ::1 that starts later is there too" "$got" six-page
    kill $six 2>/dev/null; r machine ports box rm R 28106:28107 >/dev/null
    r send "$q" --key C-b; r send "$q" d; closes "they end with the window" 28101; closes "in both directions" 28103
    kill $web 2>/dev/null; tasklist.exe | grep -ci 'ssh.exe'; r machine ports box rm R 28101:28102 >/dev/null; r machine ports box rm 28103 >/dev/null; r machine ports box rm 28104 >/dev/null
    # Its key changes, and its server starts anew: Windows' own ssh says so, and the known one is replaced.
    mkdir -p "$dir/my keys"; L 'rm -f /root/hk*; ssh-keygen -qt ed25519 -N "" -f /root/hk1; ssh-keygen -qt ed25519 -N "" -f /root/hk2' >/dev/null
    hk() { wsl.exe -d ttb -- sh -c "/usr/sbin/sshd -D -p 2223 -h /root/hk$1 -o UsePAM=no -o PermitRootLogin=yes -o PidFile=/root/hk.pid" >>"$dir/sshd" 2>&1 & held=$!; sleep 2; }
    # What a pane shows, once it has this.
    until_shown() { for _ in $(seq 80); do s=$(r capture "$q"); [[ "$s" == *"$1"* ]] && break; sleep 0.25; done; echo "$s"; }
    hk 1; r machine add moved root@127.0.0.1:2223 -- -i "$w/key" -o StrictHostKeyChecking=accept-new -o "UserKnownHostsFile=\"$w/my keys/known\"" >/dev/null
    r -m moved new /srv --name kept >/dev/null; check "a machine with a key of its own" "$(r -m moved ls)" kept
    r send "$q" "clear; & '$(cygpath -m "$t")' -m moved attach kept" --enter; check "it is shown" "$(until_shown ' kept ')" " kept "
    r machine add moved root@127.0.0.1:2223 -- -i "$w/key" -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=\"$w/my keys/known\"" >/dev/null
    old=$(L 'cut -d" " -f2 /root/hk1.pub' | tr -d '\r\0\n'); new=$(L 'cut -d" " -f2 /root/hk2.pub' | tr -d '\r\0\n')
    L 'kill $(cat /root/hk.pid)' >/dev/null; kill $held 2>/dev/null; hk 2
    echo "== what ssh says"; "$SYSTEMROOT/System32/OpenSSH/ssh.exe" -oBatchMode=yes -oStrictHostKeyChecking=yes -o "UserKnownHostsFile=\"$w/my keys/known\"" -p 2223 root@127.0.0.1 true 2>&1 | tail -8
    check "the server there starts anew" "$(L 'cd /root; /root/.local/bin/ttb server restart; echo "code $?"; /root/.local/bin/ttb server status; /root/.local/bin/ttb ls' | tr -d '\0' | tee "$dir/restart")" "code 0"; check "with its workspaces" "$(cat "$dir/restart")" kept
    check "another key is said to be the reason" "$(until_shown 'Replace Key')" "has changed"
    r send "$q" --key enter; check "the new one is shown" "$(until_shown 'New: ED25519')" "New: ED25519"; check "and the known one" "$(r capture "$q")" "Known: ED25519"
    r send "$q" --key right; r send "$q" --key enter
    for _ in $(seq 80); do s=$(r capture "$q"); [[ "$s" != *"Lost the connection"* && "$s" != *"Connecting to"* && "$s" != *"New: "* ]] && break; sleep 0.25; done
    check "it is back" "$(until_shown ' kept ')" " kept "; [[ "$s" == *"Lost the connection"* ]] && { echo "FAIL the box is still there: $s"; bad=1; }
    check "with the new key" "$(cat "$dir/my keys/known")" "$new"; [[ "$(cat "$dir/my keys/known")" == *"$old"* ]] && { echo "FAIL the old key is still known"; bad=1; }
    L 'kill $(cat /root/hk.pid)' >/dev/null; kill $held 2>/dev/null
    kill $sshd 2>/dev/null; cat "$dir/sshd"
fi
exit $bad
