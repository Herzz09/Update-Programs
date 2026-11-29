
# Header:
# dev: Herzz09
# data: 29/11/2026
# nome: update_windows.ps1

###################################################################################################################################
Set-ExecutionPolicy RemoteSigned -Scope Process -Force
Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force
Install-Module PSWindowsUpdate -Force -Confirm:$false

$code = 0
try {
    Get-WindowsUpdate -Install -AcceptAll -IgnoreReboot -ErrorAction Stop
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    $code = $_.Exception.HResult
    if (-not $code) { $code = 1 }
}

exit $code
