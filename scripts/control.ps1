param($Ssh, $Key, $Known, $Times)
Add-Type -TypeDefinition @'
using System; using System.Text; using System.Threading; using System.Diagnostics; using System.Runtime.InteropServices; using System.Collections.Generic;
public static class C {
  [DllImport("kernel32", SetLastError=true)] static extern bool CreatePipe(out IntPtr r, out IntPtr w, IntPtr sa, uint n);
  [DllImport("kernel32")] static extern bool SetHandleInformation(IntPtr h, uint m, uint f);
  [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
  [DllImport("kernel32")] static extern bool PeekNamedPipe(IntPtr h, IntPtr b, uint n, IntPtr r, out uint avail, IntPtr l);
  [DllImport("kernel32")] static extern bool ReadFile(IntPtr h, byte[] b, uint n, out uint got, IntPtr o);
  [DllImport("kernel32", CharSet=CharSet.Unicode)] static extern IntPtr CreateFileW(string n, uint a, uint s, IntPtr sa, uint c, uint f, IntPtr t);
  [DllImport("kernel32", CharSet=CharSet.Unicode, SetLastError=true)] static extern bool CreateProcessW(string a, StringBuilder l, IntPtr p, IntPtr t, bool inh, uint f, string env, string dir, long[] si, long[] pi);
  [DllImport("kernel32")] static extern IntPtr CreateJobObjectW(IntPtr a, IntPtr n);
  [DllImport("kernel32")] static extern bool AssignProcessToJobObject(IntPtr j, IntPtr p);
  [DllImport("kernel32")] static extern uint ResumeThread(IntPtr t);
  [DllImport("kernel32")] static extern uint WaitForSingleObject(IntPtr h, uint ms);
  static void Drain(IntPtr h, StringBuilder into, bool peek) {
    var b = new byte[65536]; uint got;
    while (ReadFile(h, b, 65536, out got, IntPtr.Zero) && got > 0) lock (into) into.Append(Encoding.UTF8.GetString(b, 0, (int)got));
  }
  // "" when all went well, else where it hung.
  public static string Run(string line, bool peek, bool nul, bool job, bool console, bool askpass, string own) {
    IntPtr ir = IntPtr.Zero, iw = IntPtr.Zero, or, ow, er, ew;
    CreatePipe(out or, out ow, IntPtr.Zero, 65536); CreatePipe(out er, out ew, IntPtr.Zero, 65536);
    if (nul) { ir = CreateFileW("NUL", 0xC0000000, 3, IntPtr.Zero, 3, 0, IntPtr.Zero); } else CreatePipe(out ir, out iw, IntPtr.Zero, 65536);
    foreach (var h in new[] { ir, ow, ew }) SetHandleInformation(h, 1, 1);
    var si = new long[13]; si[0] = 104; si[7] = 0x100L << 32; si[10] = (long)ir; si[11] = (long)ow; si[12] = (long)ew; var pi = new long[3];
    var env = new SortedDictionary<string, string>(StringComparer.OrdinalIgnoreCase);
    foreach (System.Collections.DictionaryEntry e in Environment.GetEnvironmentVariables()) env[(string)e.Key] = (string)e.Value;
    if (askpass) { env["SSH_ASKPASS"] = own; env["SSH_ASKPASS_REQUIRE"] = "force"; }
    var eb = new StringBuilder(); foreach (var e in env) eb.Append(e.Key + "=" + e.Value + "\0"); eb.Append("\0");
    if (!CreateProcessW(null, new StringBuilder(line), IntPtr.Zero, IntPtr.Zero, true, (console ? 0u : 0x08000000u) | 0x404u, eb.ToString(), "C:\\", si, pi)) return "didn't start " + Marshal.GetLastWin32Error();
    foreach (var h in new[] { ir, ow, ew }) CloseHandle(h);
    if (iw != IntPtr.Zero) CloseHandle(iw);
    IntPtr p = (IntPtr)pi[0], t = (IntPtr)pi[1], j = IntPtr.Zero;
    if (job) { j = CreateJobObjectW(IntPtr.Zero, IntPtr.Zero); AssignProcessToJobObject(j, p); }
    ResumeThread(t); CloseHandle(t);
    var o = new StringBuilder(); var er2 = new StringBuilder(); var end = Environment.TickCount64 + 8000; Thread a = null, b2 = null;
    if (peek) {
      bool oo = true, eo = true; int step = 1; var b = new byte[65536]; uint n, got;
      while ((oo || eo) && Environment.TickCount64 < end) {
        bool any = false;
        if (oo) { if (!PeekNamedPipe(or, IntPtr.Zero, 0, IntPtr.Zero, out n, IntPtr.Zero)) oo = false; else if (n > 0) { any = true; ReadFile(or, b, n, out got, IntPtr.Zero); o.Append(Encoding.UTF8.GetString(b, 0, (int)got)); } }
        if (eo) { if (!PeekNamedPipe(er, IntPtr.Zero, 0, IntPtr.Zero, out n, IntPtr.Zero)) eo = false; else if (n > 0) { any = true; ReadFile(er, b, n, out got, IntPtr.Zero); er2.Append(Encoding.UTF8.GetString(b, 0, (int)got)); } }
        if (any) step = 1; else { Thread.Sleep(step); step = Math.Min(step * 2, 16); }
      }
    } else {
      a = new Thread(() => Drain(or, o, false)); b2 = new Thread(() => Drain(er, er2, false)); a.Start(); b2.Start();
    }
    var left = Math.Max(0, end - Environment.TickCount64); string how = "";
    if (WaitForSingleObject(p, (uint)left + 200) != 0) {
      try {
        var q = Process.GetProcessById((int)(pi[2] & 0xffffffff)); var c0 = q.TotalProcessorTime; Thread.Sleep(500); q.Refresh();
        how = "HUNG cpu " + c0.TotalMilliseconds + " -> " + q.TotalProcessorTime.TotalMilliseconds + "ms, threads";
        foreach (ProcessThread th in q.Threads) how += " " + th.ThreadState + (th.ThreadState == System.Diagnostics.ThreadState.Wait ? "/" + th.WaitReason : "");
        q.Kill(true);
      } catch (Exception e) { how = "HUNG " + e.Message; }
      WaitForSingleObject(p, 2000);
    }
    if (a != null) { a.Join(2000); b2.Join(2000); }
    foreach (var h in new[] { or, er, p }) CloseHandle(h); if (j != IntPtr.Zero) CloseHandle(j);
    string last; lock (er2) { var l = er2.ToString().Trim().Split('\n'); last = l[l.Length - 1].Trim(); }
    if (how != "") return how + ", last: " + last;
    return o.ToString().Trim() == "Linux x86_64" ? "" : "WRONG '" + o.ToString().Trim() + "', last: " + last;
  }
}
'@
$line = "`"$Ssh`" -T -o ClearAllForwardings=yes -v -i $Key -o StrictHostKeyChecking=no -o UserKnownHostsFile=$Known -p 2222 root@127.0.0.1 `"uname -sm`""
$own = (Get-Command pwsh).Source
#                 peek   nul    job    console askpass
$all = [ordered]@{
  'as ttb59 does'      = $true, $true, $true, $true, $true
  'without peeking'    = $false, $true, $true, $true, $true
  'input from a pipe'  = $true, $false, $true, $true, $true
  'without a job'      = $true, $true, $false, $true, $true
  'without the console' = $true, $true, $true, $false, $true
  'without askpass'    = $true, $true, $true, $true, $false
}
$bad = @{}; $since = Get-Date; $done = 0
foreach ($i in 1..$Times) {
  if (((Get-Date) - $since).TotalMinutes -gt 14) { break }
  $done++
  foreach ($k in $all.Keys) {
    $v = $all[$k]; $r = [C]::Run($line, $v[0], $v[1], $v[2], $v[3], $v[4], $own)
    if ($r) { $bad[$k]++; "  $i ${k}: $r" }
  }
}
foreach ($k in $all.Keys) { "control ${k}: $([int]$bad[$k]) of $done" }
