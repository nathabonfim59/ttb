# Packs a release build on Windows: a zip that runs from any folder, a setup program, which is ttb59
# with that zip at its end, and their checksums. With the Linux
# program in it, distributions of WSL get it without a download.
# Usage: scripts/package-win.ps1 BIN-FOLDER OUT-FOLDER [linux program] [arm64]
param([string]$bin, [string]$out, [string]$linux, [string]$cpu = 'x86_64')
$ErrorActionPreference = 'Stop'
$v = (& "$bin/ttb59.exe" version).Split(' ')[1]; if (!$v) { throw 'it has no version' }
$work = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName()); $d = "$work/ttb59-$v"
New-Item -ItemType Directory -Force "$d/licenses", $out | Out-Null
Copy-Item "$bin/ttb59.exe", "$bin/ttb59w.exe", LICENSE, README.md, CHANGELOG.md $d; Copy-Item licenses/* "$d/licenses"
if ($linux) { New-Item -ItemType Directory "$d/linux" | Out-Null; Copy-Item $linux "$d/linux/ttb59" }
$zip = Join-Path (Resolve-Path $out) "ttb59-$v-windows-$cpu.zip"; Remove-Item $zip -ErrorAction Ignore
& "$env:SystemRoot/System32/tar.exe" -a -cf $zip -C $work "ttb59-$v"; if ($LASTEXITCODE) { throw 'packing failed' }
Remove-Item -Recurse $work
$setup = Join-Path (Resolve-Path $out) "ttb59-$v-windows-$cpu-setup.exe"; $n = (Get-Item $zip).Length
$to = [IO.File]::Create($setup)
try {
    foreach ($f in (Resolve-Path "$bin/ttb59w.exe").Path, $zip) { $from = [IO.File]::OpenRead($f); try { $from.CopyTo($to) } finally { $from.Dispose() } }
    $to.Write([BitConverter]::GetBytes([uint64]$n), 0, 8); $to.Write([Text.Encoding]::ASCII.GetBytes('TTB59ZIP'), 0, 8)
} finally { $to.Dispose() }
(($zip, $setup | ForEach-Object { "$((Get-FileHash $_ -Algorithm SHA256).Hash.ToLower())  $(Split-Path -Leaf $_)`n" }) -join '') | Set-Content -NoNewline (Join-Path $out SHA256SUMS)
Get-Content (Join-Path $out SHA256SUMS)
