
# Header:
# dev: Herzz09
# data: 29/11/2026
# nome: update_run_app.ps1

###################################################################################################################################
param(
    [Parameter(Mandatory = $true)][string]$Id,
    [string]$Source = '-'
)


try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$stuckFile = $env:UPD_STUCK
if ($stuckFile) { Remove-Item -LiteralPath $stuckFile -Force -ErrorAction SilentlyContinue }

$sourceArg = ''
if ($Source -and $Source -ne '-') { $sourceArg = ' --source ' + $Source }
$wingetArgs = 'upgrade --id "' + $Id + '" --exact' + $sourceArg + ' --include-unknown --accept-package-agreements --accept-source-agreements --silent'

$progressPattern = '[\u2588\u2592\u2591\u2593]|^\s*[\d.,]+\s*[KMGT]?i?B\s*/\s*[\d.,]+\s*[KMGT]?i?B|^\s*\d{1,3}\s*%\s*$|^[\s\-\\|/]*$'
$escapePattern = [string][char]27 + '\[[0-9;?]*[A-Za-z]'

function Write-Raw([string]$Text) { [Console]::Out.Write($Text) }

$silentLimit = 10

function Write-Log([string]$Level, [string]$Message) {
    try {
        if (-not $env:LogFile) { return }
        $fmt = 'yyyy-MM-dd HH:mm:ss'
        if ($env:DateFmt) { $fmt = $env:DateFmt }
        Add-Content -LiteralPath $env:LogFile -Value ((Get-Date).ToString($fmt) + ' | ' + ('[' + $Level + ']').PadRight(8) + ' | ' + $Message) -Encoding UTF8
    } catch { }
}

function Get-Width {
    try { return ([Console]::WindowWidth - 1) } catch { return 79 }
}

$started = $false
try {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'cmd.exe'
    $psi.Arguments = '/c winget ' + $wingetArgs + ' 2>&1'
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $psi.CreateNoWindow = $true
    $proc = [System.Diagnostics.Process]::Start($psi)
    $started = $true

    $reader = $proc.StandardOutput
    $buffer = New-Object char[] 4096
    $line = New-Object System.Text.StringBuilder
    $pendingCR = $false
    $dirty = $false
    $idleShown = $false
    $sawProgress = $false
    $numbering = $false
    $firstShown = $false
    $plainCount = 0
    $step = 0
    $spinner = @('|', '/', '-', '\')
    $spinIndex = 0
    $total = [System.Diagnostics.Stopwatch]::StartNew()
    $quiet = [System.Diagnostics.Stopwatch]::StartNew()

    $task = $reader.ReadAsync($buffer, 0, $buffer.Length)
    while ($true) {
        if ($stuckFile -and (Test-Path -LiteralPath $stuckFile)) {
            Remove-Item -LiteralPath $stuckFile -Force -ErrorAction SilentlyContinue
            Write-Log 'WARN' ('Stuck window: stopping the try of ' + $Id)
            & taskkill.exe /PID $proc.Id /T /F *> $null
            if ($idleShown) { Write-Raw ("`r" + (' ' * (Get-Width)) + "`r") }
            exit 1460
        }
        $done = $false
        try { $done = $task.Wait(250) } catch { break }

        if (-not $done) {
            if ($quiet.Elapsed.TotalMinutes -ge $silentLimit) {
                Write-Log 'WARN' ('No output of ' + $Id + ' for ' + $silentLimit + ' minutes: stopping the try')
                & taskkill.exe /PID $proc.Id /T /F *> $null
                Write-Raw ("`r" + (' ' * (Get-Width)) + "`r")
                exit 1460
            }
            if ($quiet.Elapsed.TotalSeconds -ge 2) {
                $spinIndex = ($spinIndex + 1) % 4
                $elapsed = $total.Elapsed
                $message = ('  {0} {1:00}:{2:00}' -f $spinner[$spinIndex], [math]::Floor($elapsed.TotalMinutes), $elapsed.Seconds)
                Write-Raw ("`r" + $message.PadRight((Get-Width)))
                $idleShown = $true
            }
            continue
        }

        $count = $task.Result
        if ($count -le 0) { break }

        if ($idleShown) {
            Write-Raw ("`r" + (' ' * (Get-Width)) + "`r")
            $idleShown = $false
            $dirty = $false
        }
        $quiet.Restart()

        for ($i = 0; $i -lt $count; $i++) {
            $c = $buffer[$i]

            if ($pendingCR) {
                $pendingCR = $false
                if ($c -ne [char]10) {
                    Write-Raw (([regex]::Replace($line.ToString(), $escapePattern, '')) + "`r")
                    [void]$line.Clear()
                    $dirty = $true
                    $sawProgress = $true
                }
            }

            if ($c -eq [char]13) {
                $pendingCR = $true
            }
            elseif ($c -eq [char]8) {
                Write-Raw (([regex]::Replace($line.ToString(), $escapePattern, '')) + "`b")
                [void]$line.Clear()
                $dirty = $true
                $sawProgress = $true
            }
            elseif ($c -eq [char]10) {
                $text = [regex]::Replace($line.ToString(), $escapePattern, '')
                [void]$line.Clear()
                if ($text -match $progressPattern) {
                    if ($text.Trim().Length -gt 0) {
                        Write-Raw ($text + "`n")
                        $dirty = $false
                        $sawProgress = $true
                    }
                }
                else {
                    if ($dirty) {
                        Write-Raw ("`r" + (' ' * (Get-Width)) + "`r")
                        $dirty = $false
                    }
                    if ($numbering -and -not ($step -eq 0 -and $text -match '://')) {
                        $step++
                        if ($step -eq 1) { Write-Raw "`n" }
                        Write-Raw ('[' + $step + '] ' + $text.Trim() + "`n`n")
                    }
                    else {
                        Write-Raw ($text.TrimEnd() + "`n")
                        if (-not $firstShown) { Write-Raw "`n"; $firstShown = $true }
                        $plainCount++
                    }
                    if ($step -eq 0 -and $text -match '^\s*\S+\s+https?://\S+\s*$') { Write-Raw "`n" }
                    if ($text -match '://' -or $sawProgress -or $plainCount -ge 3) { $numbering = $true }
                }
            }
            else {
                [void]$line.Append($c)
            }
        }

        $task = $reader.ReadAsync($buffer, 0, $buffer.Length)
    }

    if ($idleShown) { Write-Raw ("`r" + (' ' * (Get-Width)) + "`r") }
    if ($line.Length -gt 0) { Write-Raw (([regex]::Replace($line.ToString(), $escapePattern, '')) + "`n") }
    $proc.WaitForExit()
    exit $proc.ExitCode
}
catch {
    if ($started -and $proc) {
        try { $proc.WaitForExit(); exit $proc.ExitCode } catch { exit 1 }
    }
}

$directArgs = @('upgrade', '--id', $Id, '--exact')
if ($Source -and $Source -ne '-') { $directArgs += @('--source', $Source) }
$directArgs += @('--include-unknown', '--accept-package-agreements', '--accept-source-agreements', '--silent')
& winget @directArgs
exit $LASTEXITCODE
