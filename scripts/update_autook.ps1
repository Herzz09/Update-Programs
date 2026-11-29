
# Header:
# dev: Herzz09
# date: 29/11/2026
# name: update_autook.ps1

###################################################################################################################################
param(
    [Parameter(Mandatory = $true)][string]$StopFile,
    [int]$RelaxedMinutes = 10
)

try {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;

public static class UpdWin
{
    public delegate bool EnumProc(IntPtr hWnd, IntPtr lParam);

    [DllImport("user32.dll")] private static extern bool EnumWindows(EnumProc proc, IntPtr lParam);
    [DllImport("user32.dll")] private static extern bool EnumChildWindows(IntPtr parent, EnumProc proc, IntPtr lParam);
    [DllImport("user32.dll")] private static extern bool IsWindowVisible(IntPtr hWnd);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetClassName(IntPtr hWnd, StringBuilder text, int max);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetWindowText(IntPtr hWnd, StringBuilder text, int max);
    [DllImport("user32.dll")] private static extern bool PostMessage(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")] private static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam, uint flags, uint timeout, out IntPtr result);

    private static string ClassOf(IntPtr h) { StringBuilder s = new StringBuilder(256); GetClassName(h, s, 256); return s.ToString(); }
    private static string TextOf(IntPtr h) { StringBuilder s = new StringBuilder(256); GetWindowText(h, s, 256); return s.ToString(); }

    // Returns {process id, OK button} of every visible window that can be answered with OK.
    // Normal rule: message box (#32770) with a single button and that button is OK.
    // Wide rule (relaxed): any visible window with a button labelled OK.
    public static List<IntPtr[]> FindOkBoxes(bool relaxed)
    {
        List<IntPtr[]> found = new List<IntPtr[]>();
        EnumWindows(delegate (IntPtr top, IntPtr l1)
        {
            if (!IsWindowVisible(top)) { return true; }
            if (!relaxed && ClassOf(top) != "#32770") { return true; }
            List<IntPtr> buttons = new List<IntPtr>();
            List<IntPtr> oks = new List<IntPtr>();
            EnumChildWindows(top, delegate (IntPtr child, IntPtr l2)
            {
                string cls = ClassOf(child);
                bool isButton = relaxed ? cls.ToUpperInvariant().Contains("BUTTON") : cls == "Button";
                if (isButton)
                {
                    buttons.Add(child);
                    string label = TextOf(child).Replace("&", "").Trim().ToUpperInvariant();
                    if (label == "OK" || label == "ACEPTAR" || label == "ACEITAR") { oks.Add(child); }
                }
                return true;
            }, IntPtr.Zero);
            if (relaxed) { if (oks.Count == 0) { return true; } }
            else { if (buttons.Count != 1 || oks.Count != 1) { return true; } }
            uint pid;
            GetWindowThreadProcessId(top, out pid);
            found.Add(new IntPtr[] { new IntPtr((long)pid), oks[0], top });
            return true;
        }, IntPtr.Zero);
        return found;
    }

    public static string Title(IntPtr h) { return TextOf(h); }

    public static void Click(IntPtr button)
    {
        IntPtr result;
        SendMessageTimeout(button, 0x00F5, IntPtr.Zero, IntPtr.Zero, 0x0002, 2000, out result); // BM_CLICK, gives up if the window is hung
    }

    public static void Close(IntPtr top)
    {
        PostMessage(top, 0x0010, IntPtr.Zero, IntPtr.Zero); // WM_CLOSE: closing a message box with a single OK is the same as pressing OK
    }
}
'@
} catch {
    exit 1
}

$root = 0
try { $root = [uint32](Get-CimInstance Win32_Process -Filter ("ProcessId=" + $PID)).ParentProcessId } catch { exit 1 }

$since = [datetime]::MinValue
try { if ($env:StartIso) { $since = [datetime]$env:StartIso } } catch { }
$stuckFile = $env:UPD_STUCK
$clicks = @{}
$flagged = @{}
$neverKill = @('explorer.exe', 'cmd.exe', 'powershell.exe', 'conhost.exe', 'winget.exe', 'windowsterminal.exe', 'svchost.exe', 'csrss.exe', 'dwm.exe')

function Write-Log([string]$Level, [string]$Message) {
    try {
        if (-not $env:LogFile) { return }
        $fmt = 'yyyy-MM-dd HH:mm:ss'
        if ($env:DateFmt) { $fmt = $env:DateFmt }
        Add-Content -LiteralPath $env:LogFile -Value ((Get-Date).ToString($fmt) + ' | ' + ('[' + $Level + ']').PadRight(8) + ' | ' + $Message) -Encoding UTF8
    } catch { }
}

while (-not (Test-Path -LiteralPath $StopFile)) {
    try {
        $relaxed = $false
        $oldest = $null
        foreach ($w in @(Get-Process -Name winget -ErrorAction SilentlyContinue)) {
            try {
                $st = $w.StartTime
                if (-not $oldest -or $st -lt $oldest) { $oldest = $st }
            } catch { }
        }
        if ($oldest -and ((Get-Date) - $oldest).TotalMinutes -ge $RelaxedMinutes) { $relaxed = $true }

        $boxes = @([UpdWin]::FindOkBoxes($relaxed))
        $present = @{}
        foreach ($box in $boxes) { $present[$box[1].ToInt64()] = $true }

        if ($boxes.Count -gt 0) {
            $all = @(Get-CimInstance Win32_Process | Select-Object ProcessId, ParentProcessId, CreationDate, Name)
            $alive = @{}
            foreach ($p in $all) { $alive[[uint32]$p.ProcessId] = $true }
            $tree = @{}
            $tree[$root] = $true
            do {
                $added = $false
                foreach ($p in $all) {
                    if ($tree.ContainsKey([uint32]$p.ParentProcessId) -and -not $tree.ContainsKey([uint32]$p.ProcessId)) {
                        $tree[[uint32]$p.ProcessId] = $true
                        $added = $true
                    }
                }
            } while ($added)
            $tree.Remove([uint32]$PID)

            foreach ($box in $boxes) {
                $owner = [uint32]$box[0].ToInt64()
                $mine = $tree.ContainsKey($owner)
                if (-not $mine -and $since -gt [datetime]::MinValue) {
                    foreach ($p in $all) {
                        if ([uint32]$p.ProcessId -eq $owner) {
                            if ($p.CreationDate -and $p.CreationDate -ge $since) {
                                if ($relaxed -or -not $alive.ContainsKey([uint32]$p.ParentProcessId)) { $mine = $true }
                            }
                            if ($p.Name -eq 'msiexec.exe') { $mine = $true }
                            break
                        }
                    }
                }
                if (-not $mine) { continue }

                $pname = ''
                foreach ($p in $all) { if ([uint32]$p.ProcessId -eq $owner) { $pname = [string]$p.Name; break } }

                [UpdWin]::Click($box[1])
                $key = $box[1].ToInt64()
                $clicks[$key] = 1 + [int]$clicks[$key]
                if ($clicks[$key] -eq 1) {
                    Write-Log 'INFO' ('Auto OK: window "' + [UpdWin]::Title($box[2]) + '" of ' + $pname + ' (pid ' + $owner + '), wide rule: ' + $relaxed)
                }
                if ($relaxed -and $clicks[$key] -ge 2) { [UpdWin]::Close($box[2]) }
                if ($relaxed -and $clicks[$key] -ge 4 -and $neverKill -notcontains $pname.ToLower()) {
                    Write-Log 'WARN' ('Auto OK: window did not close, stopping ' + $pname + ' (pid ' + $owner + ')')
                    try { Stop-Process -Id $owner -Force -ErrorAction Stop } catch { Write-Log 'WARN' ('Auto OK: could not stop ' + $pname + ': ' + $_.Exception.Message) }
                }
                if ($clicks[$key] -ge 3 -and $stuckFile -and -not $flagged.ContainsKey($key)) {
                    $flagged[$key] = $true
                    Write-Log 'WARN' ('Auto OK: window of ' + $pname + ' (pid ' + $owner + ') cannot be answered from this window, the app goes to the administrator step')
                    Set-Content -LiteralPath $stuckFile -Value ([string]$owner) -Encoding ASCII
                }
            }
        }

        foreach ($key in @($clicks.Keys)) {
            if (-not $present.ContainsKey($key)) { $clicks.Remove($key); $flagged.Remove($key) }
        }
    } catch { }
    Start-Sleep -Milliseconds 1000
}

try {
    for ($round = 0; $round -lt 4; $round++) {
        $boxes = @([UpdWin]::FindOkBoxes($false))
        if ($boxes.Count -eq 0) { break }
        $all = @(Get-CimInstance Win32_Process | Select-Object ProcessId, CreationDate, Name)
        foreach ($box in $boxes) {
            $owner = [uint32]$box[0].ToInt64()
            foreach ($p in $all) {
                if ([uint32]$p.ProcessId -ne $owner) { continue }
                $pname = [string]$p.Name
                if ($neverKill -contains $pname.ToLower()) { break }
                if (-not ($since -gt [datetime]::MinValue -and $p.CreationDate -and $p.CreationDate -ge $since)) { break }
                if ($round -eq 0) {
                    Write-Log 'INFO' ('Auto OK: closing a window left open by ' + $pname + ' (pid ' + $owner + ')')
                    [UpdWin]::Click($box[1])
                    [UpdWin]::Close($box[2])
                }
                elseif ($round -ge 2) {
                    Write-Log 'WARN' ('Auto OK: stopping ' + $pname + ' (pid ' + $owner + ') that kept a window open')
                    try { Stop-Process -Id $owner -Force -ErrorAction Stop } catch { }
                }
                break
            }
        }
        Start-Sleep -Milliseconds 700
    }
} catch { }
