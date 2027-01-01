# The page about worktrees in the window on Windows. Needs a desktop nobody uses meanwhile.
# Usage: scripts/win-trees.ps1 bin\ttb.exe pics
param($Exe, $Pics)
$home_ = Join-Path $HOME ("trees" + [IO.Path]::GetRandomFileName().Substring(0, 6)); $env:root = "$home_/repo".Replace('\', '/'); $env:far = "$home_/apart".Replace('\', '/')
foreach ($k in 'AUTHOR', 'COMMITTER') { Set-Item "env:GIT_${k}_NAME" t; Set-Item "env:GIT_${k}_EMAIL" t@localhost }
& "$env:ProgramFiles\Git\bin\bash.exe" -c ". '$("$PSScriptRoot/checkouts-scene.sh".Replace('\', '/'))'"
$far = $env:far; $Begin = $env:root
function Soon($what, $want) { foreach ($i in 1..50) { $got = Read-All; if ($got.Contains($want)) { break }; Start-Sleep -Milliseconds 400 }; Check $what $got $want }
# Names, and what is in texts.
function Read-All { $all = Told; "$(Say $all)`n$(($all | ForEach-Object { try { $_.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value } catch { } }) -join "`n")" }
function Act($name) { Keys $C $S 0x50; [U]::Type($name); Start-Sleep -Milliseconds 800; Keys 13; Start-Sleep 1 }
function There { (Get-ChildItem $far -Name | Sort-Object) -join ' ' }
function Until($what) { foreach ($i in 1..40) { if (& $what) { break }; Start-Sleep -Milliseconds 300 } }
try {
  . "$PSScriptRoot/win-hands.ps1"
  [U]::MoveWindow($w, 0, 0, 1024, 740, $true) | Out-Null; Told | Out-Null; Start-Sleep 1
  Soon "so many worktrees are worth a word" "Turn On Worktrees"; Shot trees-hint
  Set-Content "$dir\conf\config.json" '{"module_worktrees": true, "module_github": false}'; Start-Sleep 3
  foreach ($i in 1, 2) { T tab new --cwd "$far/busy" | Out-Null }; Start-Sleep 4
  Act 'right panel: worktrees'; Soon "the page has those that are done with" "Finished"; Soon "and says how they ended" "merged as #211"; Soon "with what isn't committed" "2 changed"; Shot trees
  [U]::Type('/bus'); Keys 13; Keys 0x20; Soon "a row opens in place" "b.txt, new.txt"; Shot trees-open
  Keys 13; Soon "Enter shows its history" "Not committed: b.txt, new.txt"; Start-Sleep 1; Shot trees-history; Check "without what only ttb needs" (Read-All).Contains("loose C:") False; Keys 0x28; Soon "and its commit" "busy one"; Keys 27
  Act 'clean up worktrees'; Soon "the box says what goes" "Remove 2"; Shot trees-clean; Keys 13
  Until { !(Test-Path "$far/squashed") -and !(Test-Path "$far/merged") }
  Check "both are gone" "$(There)." "busy quiet secret."; Soon "it can be undone" "Undo"; Shot trees-undo
  $at = Spot Undo; "Undo at $at"; [U]::SetCursorPos($at[0], $at[1]) | Out-Null; [U]::Mouse(1, 0); [U]::Mouse(2, 0); [U]::Mouse(4, 0)
  Until { (Test-Path "$far/squashed") -and (Test-Path "$far/merged") }; Start-Sleep 2; Shot trees-back
  Check "and is" "$(There)." "busy merged quiet secret squashed."; Check "on their branches" (git -C "$far/squashed" branch --show-current) squashed
  T tab select ([regex]::Match((T tab ls --json), '"id":(\d+)').Groups[1].Value) | Out-Null; Start-Sleep 2
  Act 'right panel: worktrees'; [U]::Type('d'); Soon "d shows all that one has" "busy: All Changes"; Shot trees-diff; Keys 27
  Act 'right panel: worktrees'; [U]::Type('m'); Start-Sleep 1; [U]::Type('bring'); Start-Sleep -Milliseconds 500; Shot trees-bring; Keys 13; $from = Get-Date; foreach ($i in 1..50) { if ((Say (Told)) -and (git -C $env:root status --porcelain | Measure-Object).Count -eq 2) { break }; Start-Sleep -Milliseconds 500 }; "brought after $((Get-Date) - $from)"; Start-Sleep 1; Shot trees-brought
  Check "its changes can be brought here, all of them" "[$((git -C $env:root status --porcelain) -join ' ')]" "[ M b.txt ?? new.txt]"
} catch { "FAIL $_"; $script:bad = 1 } finally {
  Get-Content "$dir\err", "$dir\out" -ErrorAction Ignore | Select-Object -First 30
  Get-ChildItem "$dir\state" -Filter crash* -ErrorAction Ignore | Get-Content | Select-Object -First 30
  if ($p -and !$p.HasExited) { Stop-Process $p }
  T server stop | Out-Null
}
exit $script:bad
