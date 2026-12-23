# Packs a release build on Windows: a zip that runs from any folder, and its checksum. With the Linux
# program in it, distributions of WSL get it without a download.
# Usage: scripts/package-win.ps1 BIN-FOLDER OUT-FOLDER [linux program]
param([string]$bin, [string]$out, [string]$linux)
$ErrorActionPreference = 'Stop'
$v = (& "$bin/ttb59.exe" version).Split(' ')[1]; if (!$v) { throw 'it has no version' }
$work = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName()); $d = "$work/ttb59-$v"
New-Item -ItemType Directory -Force "$d/licenses", $out | Out-Null
Copy-Item "$bin/ttb59.exe", "$bin/ttb59w.exe", LICENSE, README.md, CHANGELOG.md $d; Copy-Item licenses/* "$d/licenses"
if ($linux) { New-Item -ItemType Directory "$d/linux" | Out-Null; Copy-Item $linux "$d/linux/ttb59" }
$zip = Join-Path (Resolve-Path $out) "ttb59-$v-windows-x86_64.zip"; Remove-Item $zip -ErrorAction Ignore
& "$env:SystemRoot/System32/tar.exe" -a -cf $zip -C $work "ttb59-$v"; if ($LASTEXITCODE) { throw 'packing failed' }
Remove-Item -Recurse $work
"$((Get-FileHash $zip -Algorithm SHA256).Hash.ToLower())  $(Split-Path -Leaf $zip)`n" | Set-Content -NoNewline (Join-Path $out SHA256SUMS)
Get-Content (Join-Path $out SHA256SUMS)
