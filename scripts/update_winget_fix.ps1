
# Header:
# dev: Herzz09
# date: 29/11/2026
# name: update_winget_fix.ps1

###################################################################################################################################
Set-ExecutionPolicy RemoteSigned -Scope Pr
function Test-Winget {
    $apps = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps'
    if ($env:Path -notlike ('*' + $apps + '*')) { $env:Path = $env:Path + ';' + $apps }
    try {
        & winget --version *> $null
        return ($LASTEXITCODE -eq 0)
    } catch {
        return $false
    }
}

if (Test-Winget) { exit 0 }

try {
    Add-AppxPackage -RegisterByFamilyName -MainPackage 'Microsoft.DesktopAppInstaller_8wekyb3d8bbwe' -ErrorAction Stop
} catch { }
if (Test-Winget) { exit 0 }

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
    Install-Module -Name Microsoft.WinGet.Client -Scope CurrentUser -Force -Confirm:$false -AllowClobber -ErrorAction Stop
    Import-Module Microsoft.WinGet.Client -ErrorAction Stop
    Repair-WinGetPackageManager -Latest -Force -ErrorAction Stop
} catch { }
if (Test-Winget) { exit 0 }

exit 1
