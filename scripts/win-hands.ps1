# For the checks of the window on Windows: a ttb of its own, its keys, its mouse and what a screen reader finds.
# Sourced with $Exe, $Pics and, for a folder to begin in, $Begin.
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
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$every = [Windows.Automation.Condition]::TrueCondition; $deep = [Windows.Automation.TreeScope]::Descendants
function Told { $a = [Windows.Automation.AutomationElement]::FromHandle($w); @($a.FindAll($deep, $every)) }
function Say($xs) { ($xs | ForEach-Object { $c = $_.Current; "$($c.ControlType.ProgrammaticName -replace 'ControlType.') '$($c.Name)'$(if ($c.HasKeyboardFocus) { ' [focused]' }) $($c.BoundingRectangle)" }) -join "`n" }
# The middle of what a reader finds by its name, on the screen.
function Spot($name) {
  foreach ($i in 1..10) { $a = Told | Where-Object { $_.Current.Name -like "$name*" } | Select-Object -First 1; if ($a) { break }; Start-Sleep -Milliseconds 500 }
  if (!$a) { throw "nothing is called $name" }
  $q = $a.Current.BoundingRectangle; [int]($q.X + $q.Width / 2); [int]($q.Y + $q.Height / 2)
}
$p = Start-Process $t -ArgumentList window -WorkingDirectory $(if ($Begin) { $Begin } else { "$dir\work" }) -PassThru -RedirectStandardError "$dir\err" -RedirectStandardOutput "$dir\out" -WindowStyle Normal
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
