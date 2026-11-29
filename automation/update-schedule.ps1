
# Header:
# dev: Herzz09
# date: 29/11/2026
# name: update_schedule.ps1

###################################################################################################################################
param(
    [switch]$Run,
    [switch]$Remove,
    [string]$BatFile
)

Clear-Host
Write-Host ""

$taskName = 'Update Programs'

function Find-UpdateBat {
    $name = 'Update-Programs.bat'
    $parent = Split-Path $PSScriptRoot -Parent
    foreach ($dir in @($PSScriptRoot, $parent)) {
        if ($dir -and (Test-Path -LiteralPath (Join-Path $dir $name))) { return (Join-Path $dir $name) }
    }
    foreach ($root in @($parent, $PSScriptRoot)) {
        if (-not $root) { continue }
        $hit = Get-ChildItem -LiteralPath $root -Filter $name -Recurse -Depth 2 -File -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($hit) { return $hit.FullName }
    }
    return $null
}

$batFile = $BatFile
if (-not $batFile -or -not (Test-Path -LiteralPath $batFile)) { $batFile = Find-UpdateBat }
$stampDir = Join-Path $env:ProgramData 'UpdatePrograms'
$stampFile = Join-Path $stampDir 'last_run.txt'

if ($Run) {
    $today = Get-Date -Format 'yyyy-MM-dd'
    if ((Test-Path -LiteralPath $stampFile) -and ((Get-Content -LiteralPath $stampFile -Raw).Trim() -eq $today)) { exit 0 }
    if (-not (Test-Path -LiteralPath $stampDir)) { New-Item -ItemType Directory -Path $stampDir -Force | Out-Null }
    Set-Content -LiteralPath $stampFile -Value $today
    if ($batFile -and (Test-Path -LiteralPath $batFile)) {
        Start-Process -FilePath 'cmd.exe' -ArgumentList ('/c ""' + $batFile + '""') -Wait
    }
    exit 0
}

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    $relaunch = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $PSCommandPath + '"'))
    if ($Remove) { $relaunch += '-Remove' }
    Start-Process -FilePath 'powershell.exe' -ArgumentList $relaunch -Verb RunAs
    exit 0
}

$failed = $false

try {
    if ($Remove) {
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction Stop
        Write-Host 'Task removed successfully.' -ForegroundColor Green
    }
    else {
        if (-not $batFile) {
            Add-Type -AssemblyName System.Windows.Forms
            $dialog = New-Object System.Windows.Forms.OpenFileDialog
            $dialog.Title = 'Select Update-Programs.bat'
            $dialog.Filter = 'Update-Programs.bat|Update-Programs.bat'
            if ($dialog.ShowDialog() -eq 'OK') { $batFile = $dialog.FileName }
        }
        if (-not $batFile -or -not (Test-Path -LiteralPath $batFile)) { throw ('Update-Programs.bat was not found near ' + $PSScriptRoot) }

        $user = $env:USERDOMAIN + '\' + $env:USERNAME
        $action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + $PSCommandPath + '" -Run -BatFile "' + $batFile + '"')
        $trigger = New-ScheduledTaskTrigger -AtLogOn -User $user
        $trigger.Delay = 'PT2M'
        $taskPrincipal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Hours 4)

        Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $taskPrincipal -Settings $settings -Force -ErrorAction Stop | Out-Null
        Write-Host 'Task created successfully.' -ForegroundColor Green
    }
}
catch {
    $failed = $true
}

if ($failed) {
    Write-Host 'The task could not be created.' -ForegroundColor Red
    Start-Sleep -Seconds 10
}
else {
    Start-Sleep -Seconds 3
}
