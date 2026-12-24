# The second half of a build for Windows: links what scripts/windows-objects.sh made. Needs LLVM and
# the C++ build tools. Usage: scripts/windows-link.ps1 OBJECTS-FOLDER OUT-FOLDER [arm64]
param([string]$objects, [string]$out, [string]$cpu = 'x86_64')
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $out | Out-Null
$list = Join-Path $objects 'objects.rsp'
$names = Get-ChildItem $objects -Filter *.obj | ForEach-Object { '"' + $_.FullName.Replace('\', '/') + '"' }
[System.IO.File]::WriteAllText((Join-Path (Get-Location) $list), ($names -join "`n"))
$libs = 'kernel32 synchronization bcrypt ws2_32 iphlpapi ntdll winmm user32 gdi32 shell32 imm32 dwmapi advapi32 ole32 oleaut32 uiautomationcore legacy_stdio_definitions libcmt libvcruntime ucrt'.Split(' ') | ForEach-Object { "-l$_" }
$flags = "--target=$(if ($cpu -eq 'arm64') { 'aarch64' } else { 'x86_64' })-pc-windows-msvc", '-fms-runtime-lib=static', '-fuse-ld=lld', '-Wl,/Brepro', '-Wl,/NODEFAULTLIB:libucrt', '-Wl,/NODEFAULTLIB:msvcrt', '-Wl,/STACK:8388608', '-Wl,/OPT:REF', '-Wl,/OPT:SAFEICF', '-Wl,/DEBUG:NONE', '-Wl,/MANIFEST:NO'
$res = Join-Path $objects 'ttb59.res'
# One for terminals, and one that opens the window without a console.
& clang @flags '-Wl,/SUBSYSTEM:CONSOLE' -o "$out/ttb59.exe" "@$list" $res @libs
if ($LASTEXITCODE) { throw 'linking ttb59.exe failed' }
& clang @flags '-Wl,/SUBSYSTEM:WINDOWS' '-Wl,/ENTRY:mainCRTStartup' -o "$out/ttb59w.exe" "@$list" $res @libs
if ($LASTEXITCODE) { throw 'linking ttb59w.exe failed' }
# The C library is part of Windows, but the compiler's own isn't, so it has to be inside.
$asks = & llvm-readobj --coff-imports "$out/ttb59.exe" | Select-String 'Name: .*\.dll' | ForEach-Object { $_.ToString().Trim().Substring(6) } | Sort-Object -Unique
"It uses $($asks -join ' ')"; if ($asks -match 'vcruntime|msvcp') { throw 'it needs the redistributable' }
Get-ChildItem $out
