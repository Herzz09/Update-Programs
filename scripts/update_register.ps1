
# Header:
# dev: Herzz09
# date: 29/11/2026
# name: update_register.ps1

###################################################################################################################################
param(
    [Parameter(Mandatory = $true)][string]$Folder,
    [Parameter(Mandatory = $true)][ValidateSet('Detail', 'Report')][string]$Target,
    [string]$RunStart,
    [string]$RunFinish,
    [string]$TotalTime,
    [string]$AppStart,
    [string]$AppFinish,
    [string]$Type,
    [string]$Name,
    [string]$Result,
    [string]$ExitCode,
    [string]$Language = 'EN',
    [string]$OutFile
)

$utf8Bom = New-Object System.Text.UTF8Encoding($true)
$utf8 = New-Object System.Text.UTF8Encoding($false)
$invariant = [System.Globalization.CultureInfo]::InvariantCulture
$now = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'

$scriptsDir = Join-Path (Split-Path $Folder -Parent) 'Scripts'
$logsDir = $Folder
$detailFile = Join-Path $logsDir 'update_detailed.json'
$solutionsFile = Join-Path $scriptsDir 'update_soluctions.ps1'
if (-not (Test-Path -LiteralPath $logsDir)) { [void](New-Item -ItemType Directory -Path $logsDir -Force) }

function ConvertFrom-IsoText([string]$Text, [string]$Format) {
    try { return [datetime]::ParseExact($Text, $Format, $invariant) } catch { return $null }
}

function Format-Stamp($Date) {
    if ($Date) { return $Date.ToString('yyyy-MM-dd HH:mm:ss') }
    return $null
}

function Format-Span($From, $To) {
    if (-not $From -or -not $To) { return $null }
    $span = $To - $From
    return ('{0:00}:{1:00} min' -f [math]::Floor($span.TotalMinutes), $span.Seconds)
}

$runStartDate = ConvertFrom-IsoText $RunStart 'yyyy-MM-dd_HH-mm-ss'
$runFinishDate = ConvertFrom-IsoText $RunFinish 'yyyy-MM-ddTHH:mm:ss'
$appStartDate = ConvertFrom-IsoText $AppStart 'yyyy-MM-ddTHH:mm:ss'
$appFinishDate = ConvertFrom-IsoText $AppFinish 'yyyy-MM-ddTHH:mm:ss'

function Read-Detail {
    $list = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $detailFile)) { return , $list }
    $text = [System.IO.File]::ReadAllText($detailFile)
    if (-not $text.Trim()) { return , $list }
    try {
        foreach ($item in (ConvertFrom-Json -InputObject $text)) { [void]$list.Add($item) }
    } catch {
        Move-Item -LiteralPath $detailFile -Destination (Join-Path $logsDir 'update_detail.broken.json') -Force
        $list.Clear()
    }
    return , $list
}

function Write-Detail($List) {
    $json = ConvertTo-Json -InputObject $List.ToArray() -Depth 4
    [System.IO.File]::WriteAllText($detailFile, $json, $utf8)
}

function Get-RunEntries {
    $all = Read-Detail
    $startText = Format-Stamp $runStartDate
    $finishText = Format-Stamp $runFinishDate
    if (-not $finishText) { $finishText = $now }
    $mine = @()
    foreach ($e in $all) {
        $when = [string]$e.run_start
        if ($when -and $startText -and ([string]::CompareOrdinal($when, $startText) -ge 0) -and ([string]::CompareOrdinal($when, $finishText) -le 0)) {
            $mine += $e
        }
    }
    return , $mine
}

function Get-Counts($Entries) {
    $c = [ordered]@{ updates = 0; ok = 0; skip = 0; reboot = 0; errors = 0 }
    foreach ($e in $Entries) {
        $c.updates++
        switch ($e.status) {
            'OK' { $c.ok++ }
            'SKIP' { $c.skip++ }
            'REBOOT' { $c.reboot++ }
            'ERROR' { $c.errors++ }
        }
    }
    return , $c
}

if ($Target -eq 'Detail') {
    $lang = switch ($Language.ToUpper()) {
        'SP' { 'es' }
        'ES' { 'es' }
        'PT' { 'pt' }
        default { 'en' }
    }

    $meaning = $null
    $fix = $null
    $installerDetail = $null

    if ($Result -eq 'ERROR') {
        $installerDetail = [string]$env:Detail

        $table = $null
        if (Test-Path -LiteralPath $solutionsFile) {
            try { . $solutionsFile; $table = $Solutions } catch { $table = $null }
        }

        function Find-Entry([string]$Text) {
            if (-not $Text) { return $null }
            foreach ($entry in $table) {
                if ($entry.match -and ($Text -match $entry.match)) { return $entry }
            }
            return $null
        }

        $hit = Find-Entry $ExitCode
        if (-not $hit) { $hit = Find-Entry $installerDetail }
        if ($hit -and $hit.$lang) {
            $meaning = $hit.$lang.meaning
            $fix = $hit.$lang.fix
        }
    }

    $entries = Read-Detail
    [void]$entries.Add([pscustomobject][ordered]@{
        run_start           = Format-Stamp $appStartDate
        run_finish          = Format-Stamp $appFinishDate
        total_time          = Format-Span $appStartDate $appFinishDate
        type                = $Type
        name                = $Name
        status              = $Result
        exit_code           = $ExitCode
        installer_detail    = $installerDetail
        meaning             = $meaning
        fix                 = $fix
    })
    Write-Detail $entries

    if ($Result -eq 'ERROR' -and -not $fix) { exit 2 }
    exit 0
}

$labels = switch ($Language.ToUpper()) {
    'SP' { @{ solutions = 'SOLUCIÓN DE LOS ERRORES'; title = 'INFORME DE ACTUALIZACIÓN'; start = 'Inicio'; finish = 'Fin'; total = 'Tiempo total'; updates = 'Actualizaciones'; ok = 'OK'; errors = 'Errores'; skip = 'Sin actualización'; reboot = 'Reinicio requerido'; none = 'Sin errores en esta ejecución.'; status = 'Estado'; meaning = 'Significado'; fix = 'Solución'; nofix = 'Sin solución registrada en Scripts\update_soluctions.ps1'; detail = 'Detalle del instalador' } }
    'ES' { @{ solutions = 'SOLUCIÓN DE LOS ERRORES'; title = 'INFORME DE ACTUALIZACIÓN'; start = 'Inicio'; finish = 'Fin'; total = 'Tiempo total'; updates = 'Actualizaciones'; ok = 'OK'; errors = 'Errores'; skip = 'Sin actualización'; reboot = 'Reinicio requerido'; none = 'Sin errores en esta ejecución.'; status = 'Estado'; meaning = 'Significado'; fix = 'Solución'; nofix = 'Sin solución registrada en Scripts\update_soluctions.ps1'; detail = 'Detalle del instalador' } }
    'PT' { @{ solutions = 'SOLUÇÃO DOS ERROS'; title = 'RELATÓRIO DE ATUALIZAÇÃO'; start = 'Início'; finish = 'Término'; total = 'Tempo total'; updates = 'Atualizações'; ok = 'OK'; errors = 'Erros'; skip = 'Sem atualização'; reboot = 'Reinício necessário'; none = 'Nenhum erro nesta execução.'; status = 'Status'; meaning = 'Significado'; fix = 'Solução'; nofix = 'Sem solução cadastrada em Scripts\update_soluctions.ps1'; detail = 'Detalhe do instalador' } }
    default { @{ solutions = 'ERROR SOLUTIONS'; title = 'UPDATE REPORT'; start = 'Run start'; finish = 'Run finish'; total = 'Total time'; updates = 'Updates'; ok = 'OK'; errors = 'Errors'; skip = 'No update'; reboot = 'Restart required'; none = 'No errors in this run.'; status = 'Status'; meaning = 'Meaning'; fix = 'Solution'; nofix = 'No solution registered in Scripts\update_soluctions.ps1'; detail = 'Installer detail' } }
}

$mine = Get-RunEntries
$counts = Get-Counts $mine
if (-not $OutFile) { $OutFile = Join-Path (Split-Path $Folder -Parent) 'report.txt' }

$head = @($labels.start, $labels.finish, $labels.total)
$w = ($head | ForEach-Object { $_.Length } | Measure-Object -Maximum).Maximum
$line = '=' * 70
$out = New-Object System.Collections.Generic.List[string]
$out.Add('')
$out.Add($labels.title)
$out.Add($line)
$out.Add(('{0} : {1}' -f $labels.start.PadRight($w), (Format-Stamp $runStartDate)))
$out.Add(('{0} : {1}' -f $labels.finish.PadRight($w), (Format-Stamp $runFinishDate)))
$out.Add(('{0} : {1}' -f $labels.total.PadRight($w), $TotalTime))
$out.Add('')
$out.Add(('{0}: {1}' -f $labels.updates, $counts.updates))
$out.Add(('{0}: {1}' -f $labels.ok, $counts.ok))
if ($counts.skip -gt 0) { $out.Add(('{0}: {1}' -f $labels.skip, $counts.skip)) }
if ($counts.reboot -gt 0) { $out.Add(('{0}: {1}' -f $labels.reboot, $counts.reboot)) }
$out.Add(('{0}: {1}' -f $labels.errors, $counts.errors))
$out.Add($line)

$failed = @($mine | Where-Object { $_.status -eq 'ERROR' })
if ($failed.Count -eq 0) {
    $out.Add('')
    $out.Add($labels.none)
}

$detailLabels = @($labels.status, $labels.meaning, $labels.fix, $labels.detail)
$dw = ($detailLabels | ForEach-Object { $_.Length } | Measure-Object -Maximum).Maximum
$n = 0
if ($failed.Count -gt 0) {
    $out.Add($labels.solutions.PadLeft([int](($line.Length + $labels.solutions.Length) / 2)))
}
foreach ($e in $failed) {
    $n++
    $out.Add('')
    $out.Add(('[{0}] {1}' -f $n, $e.name))
    $out.Add(('    {0} : {1}' -f $labels.status.PadRight($dw), $e.exit_code))
    if ($e.meaning) { $out.Add(('    {0} : {1}' -f $labels.meaning.PadRight($dw), $e.meaning)) }
    if ($e.fix) { $out.Add(('    {0} : {1}' -f $labels.fix.PadRight($dw), $e.fix)) }
    else { $out.Add(('    {0} : {1}' -f $labels.fix.PadRight($dw), $labels.nofix)) }
    if ($e.installer_detail) { $out.Add(('    {0} : {1}' -f $labels.detail.PadRight($dw), $e.installer_detail)) }
}

[System.IO.File]::WriteAllLines($OutFile, $out.ToArray(), $utf8Bom)
exit 0
