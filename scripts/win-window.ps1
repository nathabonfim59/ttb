# The window on Windows: it opens, takes keys, shortcuts, the mouse and the clipboard, and shows them.
# Needs a desktop nobody uses meanwhile. Usage: scripts/win-window.ps1 bin\ttb.exe pics
param($Exe, $Pics)
$t = (Resolve-Path $Exe).Path; $dir = Join-Path ([IO.Path]::GetTempPath()) ("w" + [IO.Path]::GetRandomFileName().Substring(0, 6))
New-Item -Type Directory -Force "$dir\conf", "$dir\work", $Pics | Out-Null; $Pics = (Resolve-Path $Pics).Path
$env:TTB_CONFIG_DIR = "$dir\conf"; $env:TTB_SOCKET = "$dir\s.sock"; $env:TTB_UPDATE_URL = "file:///nowhere"
[Console]::OutputEncoding = [Text.UTF8Encoding]::new(); $script:bad = 0
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class U {
  [StructLayout(LayoutKind.Sequential)] public struct K { public ushort vk, scan; public uint flags, time; public IntPtr extra; }
  [StructLayout(LayoutKind.Sequential)] public struct M { public int x, y; public int data; public uint flags, time; public IntPtr extra; }
  [StructLayout(LayoutKind.Explicit, Size = 40)] public struct I { [FieldOffset(0)] public uint type; [FieldOffset(8)] public K k; [FieldOffset(8)] public M m; }
  [StructLayout(LayoutKind.Sequential)] public struct R { public int l, t, r, b; }
  [DllImport("user32")] static extern uint SendInput(uint n, I[] i, int size);
  [DllImport("user32")] static extern uint MapVirtualKeyW(uint c, uint how);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern short VkKeyScanW(char c);
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string c, string t);
  [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int cx, int cy, bool p);
  [DllImport("user32")] public static extern bool GetWindowRect(IntPtr w, out R r);
  [DllImport("user32")] public static extern bool GetClientRect(IntPtr w, out R r);
  [DllImport("user32")] public static extern bool ClientToScreen(IntPtr w, ref long p);
  [DllImport("user32")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32")] static extern IntPtr WindowFromPoint(long at);
  [DllImport("user32")] static extern IntPtr GetAncestor(IntPtr w, uint how);
  [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr w, out int id);
  public static int FrontOwner() { int id; GetWindowThreadProcessId(GetForegroundWindow(), out id); return id; }
  public static int OwnerAt(int x, int y) { int id; GetWindowThreadProcessId(GetAncestor(WindowFromPoint(((long)y << 32) | (uint)x), 2), out id); return id; }
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr LoadKeyboardLayoutW(string id, uint f);
  [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how);
  [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w);
  [DllImport("user32")] public static extern bool PostMessageW(IntPtr w, uint m, IntPtr a, IntPtr b);
  public static void Key(int vk, bool up) {
    uint e = (vk >= 0x21 && vk <= 0x2e) || vk == 0x5b ? 1u : 0u;
    var i = new I { type = 1, k = new K { vk = (ushort)vk, scan = (ushort)MapVirtualKeyW((uint)vk, 0), flags = e | (up ? 2u : 0u) } };
    SendInput(1, new[] { i }, 40); Thread.Sleep(12);
  }
  public static void Chord(int[] ks) { foreach (var k in ks) Key(k, false); Array.Reverse(ks); foreach (var k in ks) Key(k, true); }
  public static void Type(string s) { foreach (char c in s) { short v = VkKeyScanW(c); if (v == -1) { Uni(c); continue; }
    if ((v & 0x100) != 0) Key(0x10, false); Chord(new[] { v & 255 }); if ((v & 0x100) != 0) Key(0x10, true); } }
  public static void Uni(char c) { foreach (uint f in new[] { 4u, 6u }) SendInput(1, new[] { new I { type = 1, k = new K { scan = c, flags = f } } }, 40); Thread.Sleep(12); }
  public static void Mouse(uint f, int data) { SendInput(1, new[] { new I { type = 0, m = new M { flags = f, data = data } } }, 40); Thread.Sleep(60); }
}
'@
function T { $o = & $t @args 2>&1 | Out-String; $o }
function Check($what, $got, $want) { if ("$got".Contains("$want")) { "ok   $what" } else { "FAIL ${what}: wanted '$want' in:"; ("$got" -split "`n" | Select-Object -First 30) -join "`n"; $script:bad = 1 } }
function Panes { [regex]::Matches((T pane ls --json), '"pane":(\d+)') | ForEach-Object { $_.Groups[1].Value } | Sort-Object { [int]$_ } }
function All { Panes | ForEach-Object { T capture "%$_" } | Out-String }
function Shot($name) {
  $b = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = [Drawing.Bitmap]::new($b.Width, $b.Height)
  $g = [Drawing.Graphics]::FromImage($i); $g.CopyFromScreen(0, 0, 0, 0, $i.Size); $i.Save("$Pics\$name.png"); $g.Dispose(); $i.Dispose()
}
# The machine's own offer to install WSL opens at any time and takes the keys: any key accepts it.
function Ours {
  foreach ($n in 1..5) {
    $o = (Get-Process -Id ([U]::FrontOwner()) -ErrorAction Ignore).Name
    if ($o -notin 'WindowsTerminal', 'OpenConsole', 'conhost', 'wsl') { return }
    "putting away $o"; [U]::ShowWindow([U]::GetForegroundWindow(), 6) | Out-Null; Start-Sleep 1; [U]::SetForegroundWindow($w) | Out-Null; Start-Sleep 1
  }
}
# Another window may come up in the middle of a line. Then it is typed anew; Esc takes back what arrived.
function Line($s, $ms = 700) {
  foreach ($n in 1..3) { Ours; $was = [U]::GetForegroundWindow(); [U]::Type($s); if ([U]::GetForegroundWindow() -eq $was) { break }; "another window took a part of a line, $n"; Ours; [U]::Chord(@(27)); Start-Sleep -Milliseconds 300 }
  [U]::Chord(@(13)); Start-Sleep -Milliseconds $ms
}
function Keys { Ours; [U]::Chord($args); Start-Sleep -Milliseconds 700 }
# A place inside the window.
function At($x, $y) { $p = [long]0; [U]::ClientToScreen($w, [ref]$p) | Out-Null; [U]::SetCursorPos(($p -band 4294967295L) + $x, ($p -shr 32) + $y) | Out-Null; Start-Sleep -Milliseconds 80 }
$C = 0x11; $S = 0x10; $A = 0x12
$p = Start-Process $t -ArgumentList window -WorkingDirectory "$dir\work" -PassThru -RedirectStandardError "$dir\err" -RedirectStandardOutput "$dir\out" -WindowStyle Normal
try {
  foreach ($i in 1..40) { Start-Sleep -Milliseconds 250; $w = [U]::FindWindowW("ttb", [NullString]::Value); if ($w -ne 0) { break } }
  Start-Sleep 3
  Check "the window stays open" "$(if ($p.HasExited) { "ended $($p.ExitCode)" } else { "up" }) $(Get-Content -Raw "$dir\err")" up
  if ($w -eq 0) { Shot none; throw "no window" }
  [U]::MoveWindow($w, 0, 0, 1000, 700, $true) | Out-Null; [U]::SetForegroundWindow($w) | Out-Null; Start-Sleep 1
  # Whatever else opened meanwhile goes away.
  foreach ($n in 1..5) {
    if ([U]::GetForegroundWindow() -eq $w) { break }
    # Windows' greetings stay on top and don't go by themselves; on a machine for tests they are ended.
    foreach ($at in @(300, 300), @(700, 600)) {
      $id = [U]::OwnerAt($at[0], $at[1]); $q = Get-Process -Id $id -ErrorAction Ignore
      "over it: $($q.Name) $($q.MainWindowTitle)"
      # The Start menu ended by force leaves the keys to nobody; Escape closes it.
      if ($q.Name -in 'StartMenuExperienceHost', 'SearchHost') { [U]::Chord(@(27)); Start-Sleep 1 }
      elseif ($env:CI -and $q -and $id -ne $p.Id -and $q.Name -ne 'explorer') { Stop-Process -Id $id -Force -ErrorAction Continue; Start-Sleep 1 }
    }
    (New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 2; [U]::Chord(@($A)); [U]::ShowWindow($w, 9) | Out-Null; [U]::SetForegroundWindow($w) | Out-Null; Start-Sleep 1
  }
  # With the Start menu ended, Windows takes a while to give anything the keys.
  foreach ($n in 1..10) {
    if ([U]::GetForegroundWindow() -eq $w) { break }
    "click $n to get in front of $([U]::GetForegroundWindow()) $((Get-Process -Id ([U]::FrontOwner()) -ErrorAction Ignore).Name)"; At 500 400; [U]::Mouse(2, 0); [U]::Mouse(4, 0); Start-Sleep 1
    # A dialog of the machine's own settings stays in front whatever is clicked.
    if ($env:CI) { Get-Process SystemProperties* -ErrorAction Ignore | Stop-Process -Force -ErrorAction Continue }
  }
  Check "it is in front" ([U]::GetForegroundWindow() -eq $w) True
  Shot first
  Line 'echo "typed-$(40+2) @{} é"'
  Check "typed keys reach the shell" (All) 'typed-42 @{} é'
  Line 'echo "$([char]27)[1;32mgreen$([char]27)[0m $([char]27)[44m blue $([char]27)[0m 漢字 ⌘ ☃ ελλ"; echo "😀 👩‍💻 🇧🇷 ✅ end"'
  Shot text
  Set-Clipboard "echo pasted-x"; Keys $C $S 0x56; Check "ctrl-shift-v pastes" (All) 'echo pasted-x'; Keys 13
  # A copied screen, to an agent that a program reading one line stands in for.
  # Again when something of Windows' own took the keys in between.
  foreach ($try in 1..3) {
    Line "cmd /v:on /c 'set /p x=&echo !x!>%TTB_CONFIG_DIR%\said'"
    $env:TTB_PANE = @(Panes)[0]; '{"hook_event_name":"UserPromptSubmit","session_id":"m1"}' | & $t hook claude
    $i = [Drawing.Bitmap]::new(40, 30); $g = [Drawing.Graphics]::FromImage($i); $g.Clear([Drawing.Color]::Red); $g.Dispose(); [Windows.Forms.Clipboard]::SetImage($i); $i.Dispose()
    "before: $(T agents --json)"; Keys $C $S 0x56; Start-Sleep 1; Shot picture; Keys 13; foreach ($i in 1..20) { if (Test-Path "$dir\conf\said") { break }; Start-Sleep -Milliseconds 500 }; if (!(Test-Path "$dir\conf\said")) { "the keys went elsewhere, $try"; Keys $C 0x43; continue }; $f = "$(Get-Content -Raw "$dir\conf\said")".Trim().Trim("'")
    break
  }
  Check "a picture is pasted to an agent as a file" "$f $(try { $i = [Drawing.Bitmap]::new($f); "$($i.RawFormat) $($i.Width) $($i.GetPixel(5, 5).Name)"; $i.Dispose() } catch { $_ })" "Png 40 ffff0000"
  if (!(Test-Path $f)) { "agents: $(T agents --json)"; "has a picture: $([Windows.Forms.Clipboard]::ContainsImage()) $([Windows.Forms.Clipboard]::GetDataObject().GetFormats())"; All }
  '{"hook_event_name":"SessionEnd","session_id":"m1"}' | & $t hook claude; $env:TTB_PANE = $null; Set-Clipboard none
  Keys $C $S 0x44; Check "ctrl-shift-d splits" (T ls --json) '"Split"'
  Keys $C $S 0x54; Check "ctrl-shift-t makes a tab" @(Panes).Count 3
  # Enter counts once, also when the window has slept for a while until it comes.
  Start-Sleep 1; $n = ([regex]::Matches((All), 'PS C:')).Count; foreach ($ms in 420, 440, 460, 480, 500, 440, 460, 480) { [U]::Chord(@(13)); Start-Sleep -Milliseconds $ms }
  Start-Sleep 1; Check "a key counts once" "= $(([regex]::Matches((All), 'PS C:')).Count - $n)" '= 8'
  Start-Sleep 1; Line 'echo copy-me; Start-Sleep 1; Clear-Host; echo word-one'
  Start-Sleep 1; Keys $C $S 0x50; [U]::Type('theme'); Start-Sleep -Milliseconds 500; Shot search; Keys 13; [U]::Type('nord'); Start-Sleep -Milliseconds 500; Keys 13; Start-Sleep 1
  Check "search everywhere changes the theme" (Get-Content -Raw "$dir\conf\config.json") '"theme_preset": "nord"'
  # A screen reader's view through UI Automation. The first question says that something listens.
  Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
  $every = [Windows.Automation.Condition]::TrueCondition; $deep = [Windows.Automation.TreeScope]::Descendants
  function Told { $a = [Windows.Automation.AutomationElement]::FromHandle($w); @($a.FindAll($deep, $every)) }
  function Say($xs) { ($xs | ForEach-Object { $c = $_.Current; "$($c.ControlType.ProgrammaticName -replace 'ControlType.') '$($c.Name)'$(if ($c.HasKeyboardFocus) { ' [focused]' }) $($c.BoundingRectangle)" }) -join "`n" }
  Told | Out-Null; Start-Sleep 1; $all = Say (Told); $all
  Check "a reader finds the tabs" ($all -match "List 'Tabs'") True; Check "and the terminal, which has the keys" ($all -match "Document '.*\[focused\]") True
  $doc = Told | Where-Object { $_.Current.ControlType.ProgrammaticName -eq 'ControlType.Document' } | Select-Object -First 1
  Check "with its text" ($doc.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value) "word-one"
  $n = @(Panes).Count; Keys $C $S 0x50; [U]::Type('new tab'); Start-Sleep 1
  $one = Told | Where-Object { $_.Current.Name -match '^New Tab(,|$)' } | Select-Object -First 1; Check "the search and its rows" $one.Current.ControlType.ProgrammaticName ListItem
  Check "the row that is picked has the keys" ([Windows.Automation.AutomationElement]::FocusedElement.Current.Name) "New Tab"
  $one.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke(); Start-Sleep 2; Check "a press does what a click does" (@(Panes).Count - $n) 1
  Line 'exit'; Start-Sleep 2; Check "and the tab goes again" (@(Panes).Count - $n) 0
  Keys $C 0xBC; Start-Sleep -Milliseconds 500; Shot settings; Keys 27
  # A double click on the first word of the screen, in the row below the frame.
  Set-Clipboard none; At 270 15; [U]::Mouse(2, 0); [U]::Mouse(4, 0); [U]::Mouse(2, 0); [U]::Mouse(4, 0); Start-Sleep -Milliseconds 400; Keys $C $S 0x43; Shot selected
  Check "the mouse selects, ctrl-shift-c copies" (Get-Clipboard -Raw) word-one
  [U]::Mouse(0x800, 120); [U]::Mouse(0x800, -120)
  function Cols { ([regex]::Matches((T pane ls --all --json), '"cols":\d+') | ForEach-Object Value) -join ' ' }
  $was = Cols; [U]::MoveWindow($w, 0, 0, 800, 600, $true) | Out-Null; Start-Sleep -Milliseconds 1200
  Check "a new size reaches the shell" ($was -ne (Cols)) True
  Shot small
  Keys 0x7a; Start-Sleep -Milliseconds 700; $r = [U+R]::new(); [U]::GetClientRect($w, [ref]$r) | Out-Null; Shot full
  Check "f11 fills the screen" $r.r ([Windows.Forms.Screen]::PrimaryScreen.Bounds.Width)
  Keys 0x7a; [U]::GetClientRect($w, [ref]$r) | Out-Null; Check "and goes back" ($r.r -lt 800) True
  # A file out of Explorer.
  New-Item -ItemType Directory "$dir\drag" | Out-Null; Set-Content "$dir\drag\dropped-file.txt" x
  Start-Process explorer.exe "$dir\drag"; $x = $null
  foreach ($i in 1..30) { Start-Sleep -Milliseconds 500; $x = @((New-Object -ComObject Shell.Application).Windows()) | Where-Object { $_.LocationURL -like '*/drag' } | Select-Object -First 1; if ($x) { break } }
  if ($x) {
    $h = [IntPtr]$x.HWND; [U]::MoveWindow($h, 500, 330, 520, 380, $true) | Out-Null; [U]::SetForegroundWindow($h) | Out-Null; Start-Sleep 2
    $f = [Windows.Automation.AutomationElement]::FromHandle($h).FindAll($deep, $every) | Where-Object { $_.Current.Name -like 'dropped-file*' } | Select-Object -First 1
    $q = $f.Current.BoundingRectangle; "the file is at $q"; $fx = [int]($q.X + [Math]::Min($q.Width / 2, 40)); $fy = [int]($q.Y + $q.Height / 2); Shot drag-before
    [U]::SetCursorPos($fx, $fy) | Out-Null; Start-Sleep -Milliseconds 300; [U]::Mouse(2, 0); Start-Sleep -Milliseconds 300
    foreach ($i in 1..30) { [U]::SetCursorPos($fx + (350 - $fx) * $i / 30, $fy + (200 - $fy) * $i / 30) | Out-Null; [U]::Mouse(1, 0); Start-Sleep -Milliseconds 20 }
    Start-Sleep -Milliseconds 600; [U]::Mouse(4, 0); Start-Sleep 2; Shot drag-after
    Check "a file dragged out of Explorer leaves its path" (All) 'dropped-file.txt'
    Check "which begins with the drive" ((All) -match '/[A-Za-z]:[/\\]') False
    $x.Quit()
  } else { Check "Explorer opens" "" "a window" }
  [U]::SetForegroundWindow($w) | Out-Null; Start-Sleep 1; Keys 27
  # What is dragged inside the window: a tab, back with Escape and before another one, and a file into a folder.
  [U]::MoveWindow($w, 0, 0, 1000, 700, $true) | Out-Null; Start-Sleep 1
  function Order { ([regex]::Matches((T tab ls --json), '"id":(\d+)') | ForEach-Object { $_.Groups[1].Value }) -join ' ' }
  # The middle of what a reader finds by its name, on the screen, and going from one place to another with the button down.
  function Spot($name) {
    foreach ($i in 1..10) { $a = Told | Where-Object { $_.Current.Name -like "$name*" } | Select-Object -First 1; if ($a) { break }; Start-Sleep -Milliseconds 500 }
    if (!$a) { throw "nothing is called $name" }
    $q = $a.Current.BoundingRectangle; [int]($q.X + $q.Width / 2); [int]($q.Y + $q.Height / 2)
  }
  function Pull($from, $to) {
    [U]::SetCursorPos($from[0], $from[1]) | Out-Null; [U]::Mouse(1, 0); Start-Sleep -Milliseconds 900; [U]::Mouse(2, 0); Start-Sleep -Milliseconds 300
    foreach ($i in 1..15) { [U]::SetCursorPos($from[0] + ($to[0] - $from[0]) * $i / 15, $from[1] + ($to[1] - $from[1]) * $i / 15) | Out-Null; [U]::Mouse(1, 0); Start-Sleep -Milliseconds 20 }
    Start-Sleep -Milliseconds 600
  }
  function Drop { [U]::Mouse(4, 0); Start-Sleep -Milliseconds 1500 }
  $ids = (Order) -split ' '; T tab rename $ids[0] Alpha | Out-Null; T tab rename $ids[1] Beta | Out-Null; Start-Sleep 2; $was = Order
  $a = Spot Alpha; $b = Spot Beta; "Alpha at $a, Beta at $b"; $to = @(($a[0] + 20), ($a[1] - 10))
  Pull $b $to; Shot drag-tab; [U]::Chord(@(27)); Start-Sleep -Milliseconds 400; Shot drag-tab-back; Drop; Check "Escape puts a dragged tab back" "= $(Order)" "= $was"
  Pull $b $to; Drop; Check "a tab is dragged before another" "= $(Order)" "= $($ids[1]) $($ids[0])"
  # Held over a tab for three seconds: that one opens, and what is held goes beside its pane; a tab, and then the split it became.
  function Front { [regex]::Match((T ls --json), '"active_tab":(\d+)').Groups[1].Value }
  function Pane($id) { (T pane ls --json | ConvertFrom-Json).panes | Where-Object { $_.pane -eq $id } }
  function Halves { $x = (Pane $cp).cols; $y = (Pane $dp).cols; if ($full -gt 20 -and $x + $y + 1 -ge $full - 2 -and $x + $y -le $full -and [Math]::Abs($x - $y) -le 2) { 'halves' } else { "$x and $y of $full" } }
  T tab new | Out-Null; Start-Sleep 2; $gamma = ((Order) -split ' ')[-1]; $cp = @(Panes)[-1]; T tab rename $gamma Gamma | Out-Null
  T tab new | Out-Null; Start-Sleep 2; $delta = ((Order) -split ' ')[-1]; $dp = @(Panes)[-1]; T tab rename $delta Delta | Out-Null; Start-Sleep 2; $was = Order; $full = (Pane $cp).cols
  $b = Spot Beta; $g = Spot Gamma; $e = Spot Delta; $area = (Told | Where-Object { $_.Current.ControlType.ProgrammaticName -eq 'ControlType.Document' } | Select-Object -First 1).Current.BoundingRectangle; "Beta at $b, Gamma at $g, Delta at $e, panes at $area, $full wide"
  Pull $e $g; Check "a moment over a tab opens nothing" "= $(Front)" "= $delta"; Start-Sleep -Milliseconds 3200; Shot linger-tab; Check "three seconds over a tab open it" "= $(Front)" "= $gamma"
  [U]::Chord(@(27)); Start-Sleep -Milliseconds 800; Shot linger-tab-back; Check "Escape brings back the tab from before" "= $(Front) $(Order)" "= $delta $was"; Drop
  Pull $e $g; Start-Sleep -Milliseconds 3200; Drop; Shot linger-tab-after; Check "a tab goes into the split of another" "= $((Pane $dp).tab) $(Order) =" "= $gamma $($was -replace " $delta$") ="
  Check "both get half of the room" (Halves) halves
  # The grip in the middle of the right one's top row.
  $r = @([int]($area.X + 16 + ($area.Width - 16) * 3 / 4), [int]($area.Y + 15))
  Pull $r $b; Start-Sleep -Milliseconds 3200; Shot linger-split; Check "a split opens a tab too" "= $(Front) =" "= $($ids[1]) ="; Drop; Shot linger-split-after; Check "and goes into it" "= $((Pane $dp).tab) =" "= $($ids[1]) ="; T tab select $gamma | Out-Null; Start-Sleep 1; Shot linger-left; Check "the one it left has all the room again" "= $((Pane $cp).cols) =" "= $full ="; T tab select $ids[1] | Out-Null; Start-Sleep 1
  # And back, let go of over the left half of the pane there.
  Pull $r $g; Start-Sleep -Milliseconds 3200; $to = @([int]($area.X + $area.Width / 8), [int]($area.Y + $area.Height / 2))
  foreach ($i in 1..10) { [U]::SetCursorPos($g[0] + ($to[0] - $g[0]) * $i / 10, $g[1] + ($to[1] - $g[1]) * $i / 10) | Out-Null; [U]::Mouse(1, 0) }
  Start-Sleep -Milliseconds 500; Shot linger-side; Drop; Shot linger-side-after; Check "it lands beside the pane it is let go of on" "$((Pane $dp).tab) $(Halves)" "$gamma halves"
  T tab close $gamma | Out-Null; Start-Sleep 1; Check "the other tabs are as they were" "= $(Order) =" "= $($ids[1]) $($ids[0]) ="
  New-Item -ItemType Directory "$dir\tree\into" | Out-Null; Set-Content "$dir\tree\kept.txt" kept; Set-Content "$dir\tree\out.txt" out
  T tab new --cwd "$dir\tree" | Out-Null; Start-Sleep 3; Keys $C $S 0x45; Start-Sleep 2
  $a = Spot kept.txt; $b = Spot '▸ into'; "kept.txt at $a, into at $b"
  Pull $a $b; Shot drag-file; Drop; Shot drag-file-after; Check "a file is dragged into a folder" "$(Get-Content "$dir\tree\into\kept.txt" -ErrorAction Ignore) [$((Get-ChildItem "$dir\tree").Name)]" "kept [into kept.txt out.txt]"
  # Out to Explorer, below this window: one that lies over it would go behind it with the press.
  [U]::MoveWindow($w, 0, 0, 1000, 430, $true) | Out-Null
  Start-Process explorer.exe "$dir\drag"; $x = $null
  foreach ($i in 1..30) { Start-Sleep -Milliseconds 500; $x = @((New-Object -ComObject Shell.Application).Windows()) | Where-Object { $_.LocationURL -like '*/drag' } | Select-Object -First 1; if ($x) { break } }
  if ($x) {
    $h = [IntPtr]$x.HWND; [U]::MoveWindow($h, 200, 435, 440, 280, $true) | Out-Null; [U]::SetForegroundWindow($h) | Out-Null; Start-Sleep 2
    Pull (Spot out.txt) @(540, 640); Shot drag-out; Drop; Start-Sleep 1; Shot drag-out-after
    Check "a file is dragged out to Explorer" "$(Get-Content "$dir\drag\out.txt" -ErrorAction Ignore)" out
    $x.Quit()
  } else { Check "Explorer opens again" "" "a window" }
  [U]::MoveWindow($w, 0, 0, 1000, 700, $true) | Out-Null; [U]::SetForegroundWindow($w) | Out-Null; Start-Sleep 1; Keys $C $S 0x45; Keys 27; T tab select $ids[0] | Out-Null; Start-Sleep 1
  # A real input method, on a machine that may be changed.
  if ($env:CI) {
    $from = Get-Date
    # A program of its own: one that hangs can be ended, a job can't always.
    Set-Content "$dir\chinese.ps1" @'
Add-WindowsCapability -Online -Name 'Language.Basic~~~zh-CN~0.0.1.0' | Out-String
$l = Get-WinUserLanguageList; $l.Add('zh-Hans-CN'); Set-WinUserLanguageList $l -Force; Get-WinUserLanguageList | Out-String
'@
    $j = Start-Process powershell.exe -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$dir\chinese.ps1" -PassThru -NoNewWindow -RedirectStandardOutput "$dir\chinese"
    $came = $j.WaitForExit(780000); if (!$came) { $j.Kill() }; Get-Content "$dir\chinese" -ErrorAction Ignore; "took $((Get-Date) - $from)"
    if (!$came) { "skip the input method: Windows didn't fetch it in time" } else {
    $k = [U]::LoadKeyboardLayoutW('00000804', 1); "layout $k"; [U]::SetForegroundWindow($w) | Out-Null; [U]::PostMessageW($w, 0x50, 0, $k) | Out-Null; Start-Sleep 3
    Keys 27; [U]::Type('nihao'); Start-Sleep 2; Shot pinyin; [U]::Chord(@(0x31)); Start-Sleep 1; Shot pinyin-chosen
    Check "an input method gives Chinese" (All) '你好'
    [U]::PostMessageW($w, 0x50, 0, [U]::LoadKeyboardLayoutW('00000409', 1)) | Out-Null; Start-Sleep 1; Keys 27 }
  }
  # Clicks and drags in texts: columns and rows of the pane in front. Presses so often at one place, drags to another.
  [U]::MoveWindow($w, 0, 0, 1000, 700, $true) | Out-Null; [U]::SetForegroundWindow($w) | Out-Null; Start-Sleep 1
  New-Item -ItemType Directory "$dir\tree\far" -Force | Out-Null; Set-Content "$dir\tree\far\given.txt" from-given
  T tab new --cwd "$dir\tree" | Out-Null; Start-Sleep 3; Told | Out-Null; Start-Sleep 1
  Keys 27
  function Taps($x0, $y0, $n, $x1, $y1) {
    [U]::SetCursorPos($x0, $y0) | Out-Null; [U]::Mouse(1, 0); Start-Sleep -Milliseconds 700
    for ($i = 1; $i -lt $n; $i++) { [U]::Mouse(2, 0); [U]::Mouse(4, 0) }
    [U]::Mouse(2, 0)
    if ($x0 -ne $x1 -or $y0 -ne $y1) { foreach ($i in 1..8) { [U]::SetCursorPos($x0 + ($x1 - $x0) * $i / 8, $y0 + ($y1 - $y0) * $i / 8) | Out-Null; [U]::Mouse(1, 0) } }
    Start-Sleep -Milliseconds 300; [U]::Mouse(4, 0); Start-Sleep -Milliseconds 400
  }
  function Texts { (Told | ForEach-Object { $c = $_; try { $c.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value } catch { } }) -join "`n" }
  $doc = (Told | Where-Object { $_.Current.ControlType.ProgrammaticName -eq 'ControlType.Document' } | Select-Object -First 1).Current.BoundingRectangle; $cols = (Pane @(Panes)[-1]).cols; "the pane is at $doc, $cols wide"
  function PX($c) { [int]($doc.X + 8 + ($c + 0.5) * ($doc.Width - 8) / $cols) }
  function PY($r) { [int]($doc.Y + 15 + $r * 18) }
  Line "Clear-Host; echo 'word-one two'; echo 'three four'"; Set-Clipboard none
  Taps (PX 10) (PY 0) 2 (PX 3) (PY 0); Shot pull-words; Keys $C $S 0x43; Check "two clicks and a drag take whole words" "[$(Get-Clipboard -Raw)]" "[word-one two]"
  Set-Clipboard none; Taps (PX 10) (PY 0) 3 (PX 2) (PY 1); Shot pull-lines; Keys $C $S 0x43; Check "three and a drag take whole lines" ((Get-Clipboard -Raw) -replace "`r") "word-one two`nthree four"
  Keys $C $S 0x50; [U]::Type('iiii mmmm'); Start-Sleep 1; $f = (Told | Where-Object { $_.Current.ControlType.ProgrammaticName -eq 'ControlType.Edit' } | Select-Object -First 1).Current.BoundingRectangle; "the field is at $f"
  $fx = [int]($f.X + $f.Width / 2); $fy = [int]($f.Y + $f.Height / 2); Taps $fx $fy 3 ($fx - 30) $fy; Shot pull-field; [U]::Type('zz'); Start-Sleep 1
  $one = Told | Where-Object { $_.Current.ControlType.ProgrammaticName -eq 'ControlType.Edit' } | Select-Object -First 1; Check "three clicks and a drag take all of a field" "[$($one.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value)]" "[zz]"; Keys 27
  Line "Clear-Host; echo 'Run(T=$dir\tree\far; go)'"; [U]::Key($C, $false); Taps (PX 10) (PY 0) 1 (PX 10) (PY 0); [U]::Key($C, $true); Start-Sleep 2; Shot given-folder; Check "ctrl-click shows a folder that a variable gets" (Say (Told)) "'▾ far"
  Keys 27; Line "Clear-Host; echo 'Run(S=$dir\tree\far\given.txt; go)'"; [U]::Key($C, $false); Taps (PX 10) (PY 0) 1 (PX 10) (PY 0); [U]::Key($C, $true); Start-Sleep 2; Shot given-file; Check "and opens a file" (Texts) "from-given"
  Keys 27; T tab close (((Order) -split ' ')[-1]) | Out-Null; T tab select $ids[0] | Out-Null; Start-Sleep 1
  # A notification while another window is in front. "Do not disturb" is on there at first.
  $b = [Windows.Forms.Screen]::PrimaryScreen.Bounds
  function Click($x, $y) { [U]::SetCursorPos($b.Width - $x, $b.Height - $y) | Out-Null; [U]::Mouse(2, 0); [U]::Mouse(4, 0); Start-Sleep -Milliseconds 1500 }
  Click 28 24; Click 41 ($b.Height - 389); Keys 27; [U]::SetForegroundWindow($w) | Out-Null; Start-Sleep -Milliseconds 500
  $e = Start-Process $t -ArgumentList events -PassThru -NoNewWindow -RedirectStandardOutput "$dir\events"
  Line 'Start-Sleep 4; echo "$([char]27)]9;an agent is done$([char]7)"' 200
  Click 218 24; Start-Sleep 5; Shot note; Click 28 24; Shot notes; Keys 27
  Stop-Process $e; "events: $((Get-Content "$dir\events" | Select-Object -Last 12) -join "`n")"
  $n = @(Panes).Count; [U]::PostMessageW($w, 0x10, 0, 0) | Out-Null; Start-Sleep 2
  Check "closing the window leaves its icon" "$($p.HasExited) $((T ls --json) -match '"clients":\["window"')" "False False"
  Check "the shells stay" (@(Panes).Count -eq $n) True
  # A click on the icon, as the system tells it.
  $w = [U]::FindWindowW("ttb", [NullString]::Value); [U]::PostMessageW($w, 0x8001, 1, 0x202) | Out-Null; Start-Sleep 4
  Check "a click on it opens a window again" "$($p.HasExited) $((T ls --json) -match '"clients":\["window"')" "True True"
  Get-Process ttb | Where-Object { $_.CommandLine -match ' window' } | Stop-Process; Start-Sleep 1
  # As from the Start menu, and seen through.
  Set-Content "$dir\conf\config.json" '{"theme_preset": "nord", "window_opacity": 0.6, "window_backdrop": "acrylic"}'
  $q = Start-Process (Join-Path (Split-Path $t) ttbw.exe) -PassThru; Start-Sleep 4; $w = [U]::FindWindowW("ttb", [NullString]::Value)
  Check "ttbw opens a window without a console" "$(if ($q.HasExited) { "ended $($q.ExitCode)" } else { "up" }) $($w -ne 0)" "up True"; Shot again
} catch { "FAIL $_"; $script:bad = 1 } finally {
  Get-Content "$dir\err", "$dir\out" -ErrorAction Ignore | Select-Object -First 30
  Get-ChildItem "$dir\state" -Filter crash* -ErrorAction Ignore | Get-Content | Select-Object -First 30
  if ($q -and !$q.HasExited) { Stop-Process $q }
  if (!$p.HasExited) { Stop-Process $p }
  T server stop | Out-Null
}
exit $script:bad
