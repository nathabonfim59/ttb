# On Windows

ttb runs on 64-bit Windows 10 (1809 or newer) and Windows 11, on an x86-64-v3 processor (AVX2, most since 2013) or on
arm64, in a window of its own or in any terminal.

## Install

A release has `ttb-VERSION-windows-x86_64-setup.exe`. It installs ttb for your account in `%LOCALAPPDATA%\Programs\ttb`,
with an entry in the Start menu, and *Installed apps* removes it again. `--to FOLDER` picks another folder and `--quiet`
asks nothing. It isn't signed, so Windows asks before it runs one that a browser fetched.

On arm64, take the files with `windows-arm64` in their names instead of `windows-x86_64`.

Or take `ttb-VERSION-windows-x86_64.zip`, unpack it where it should stay and run `setup` once, in PowerShell:

```powershell
$v = 'VERSION'; $f = "ttb-$v-windows-x86_64.zip"; $to = "$env:LOCALAPPDATA\Programs"
curl.exe -fLO "https://github.com/nathabonfim59/ttb/releases/download/v$v/$f"
curl.exe -fLO "https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS"
(Get-FileHash $f).Hash.ToLower() + "  $f"; Select-String $f SHA256SUMS     # both have to show the same
mkdir -Force $to; tar.exe -xf $f -C $to
Rename-Item "$to\ttb-$v" ttb
& "$to\ttb\ttb.exe" setup
```

`setup` adds ttb to the Start menu, to the installed apps and to your `PATH`, for your account only. With `--explorer`
folders also get *Open in ttb* in their menu; `ttb --register-explorer-menu` and `--unregister-explorer-menu` do only
that. The programs aren't signed, so Windows may ask before it runs a zip that a browser fetched.

There are two programs: `ttb.exe` for terminals, and `ttbw.exe`, which opens the window without a console.

**Portable.** With a folder named `data` beside `ttb.exe`, settings, layout and logs stay in it.

[Git for Windows](https://gitforwindows.org) is worth having: changes, branches, worktrees, searching files, and copying
files to and from other machines use its programs.

## Shells

New panes start PowerShell 7 when it is there, else Windows PowerShell. *New Tab* with another shell, in Search
Everywhere, also has the Command Prompt, Git Bash, nushell and each distribution of WSL. To always start another:

```json
{ "shell": { "program": "cmd" } }
```

Prompts, folders, suggestions and completion work as elsewhere in PowerShell, in Git Bash and inside WSL. The Command
Prompt only tells its folder.

## Linux inside Windows

Each WSL distribution is a machine by the name `wsl:NAME`, without `ssh`. After

```powershell
ttb machine install wsl:Ubuntu
```

*New Workspace on wsl:Ubuntu* keeps shells running in there, with files, changes and agents of that side.
`ttb -m wsl:Ubuntu ls` and the other commands work too. The program for it comes in the zip.

## What is different

- Keys are those of the [table](keys.md), except *New Agent Tab* on Ctrl-Alt-Shift-Insert and *Copy as Shown* on
  Ctrl-Alt-Insert: with AltGr, letters under Ctrl-Alt type signs on many keyboards.
- `window_backdrop` says what shows through a window that is [not opaque](all-settings.md): `mica`, `mica-alt`, `acrylic`,
  `blur` or `off`. The first three need Windows 11.
- Passwords go to the Credential Manager.
- ttb uses Windows' own `ssh`, also when it is started from Git's shell, where the one Git brings comes first and now
  and then hangs. Only when `SSH_AUTH_SOCK` names an agent of Git's does it keep that one, and ttb starts it again when
  it stops answering.
- Windows' `ssh` can't share a connection, so a tab, its files and each forwarded port sign in on their own. Keys, the
  agent and passwords that ttb keeps make that unnoticeable. In an `ssh` tab, saved ports open with the tab's own `ssh`, so
  one that is changed holds from the next connection on.
- Setup scripts of worktrees run in Git's `sh`.
- Settings are in `%APPDATA%\ttb`; layout, saved screens and logs in `%LOCALAPPDATA%\ttb`.
- It uses Cascadia Mono, or Consolas, unless the settings name a font. Windows' emoji font has no flags.

## Update

As [elsewhere](update.md). Windows doesn't let go of a program that runs, so the old ones stay beside the new ones as
`.ttb-old-…` until a later update.

## Remove

`ttb hooks remove all`, `ttb server stop`, `ttb setup --remove`, then delete the folder and the two above. With the
setup program it is *Installed apps* in the settings of Windows, which leaves those two.

## Build

Blood compiles on Linux and the result is linked on Windows. With Blood 0.0.23 and LLVM 19 on Linux:

```sh
BLOOD_CC=clang-19 scripts/windows-objects.sh objects
```

Then on Windows, with LLVM and the C++ build tools, `scripts/windows-link.ps1 objects bin`.
