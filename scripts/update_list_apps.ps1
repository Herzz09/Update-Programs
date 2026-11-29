
# Header:
# dev: Herzz09
# data: 29/11/2026
# nome: update_list_apps.ps1

###################################################################################################################################
param(
    [Parameter(Mandatory = $true)][string]$OutFile
)

try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8

    $raw = @(& winget upgrade --include-unknown --accept-source-agreements 2>&1 | ForEach-Object { "$_" })
    $exitCode = $LASTEXITCODE
    $lines = @($raw | ForEach-Object { ($_ -replace '[\x00-\x08\x0B-\x1F]', '').TrimEnd() })

    $sepIndex = -1
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^-{20,}\s*$') { $sepIndex = $i; break }
    }

    $rows = @()
    $endIndex = $lines.Count
    if ($sepIndex -ge 1) {
        $cols = @([regex]::Matches($lines[$sepIndex - 1], '\S+(?: \S+)*') | ForEach-Object { $_.Index })

        for ($j = $sepIndex + 1; $j -lt $lines.Count; $j++) {
            $line = $lines[$j]
            if ($line -eq '' -or ($cols.Count -ge 3 -and $line.Length -le $cols[2])) { $endIndex = $j; break }

            $name = $null
            $id = $null
            if ($cols.Count -ge 3) {
                $name = $line.Substring(0, $cols[1]).Trim()
                $id = $line.Substring($cols[1], $cols[2] - $cols[1]).Trim()
            } else {
                $parts = @($line -split '\s{2,}')
                if ($parts.Count -ge 4) { $name = $parts[0].Trim(); $id = $parts[1].Trim() }
            }
            if (-not $id -or $id -notmatch '^[\w.\-+]+$') { continue }

            $last = (@($line -split '\s+'))[-1]
            $source = if ($last -in 'winget', 'msstore') { $last } else { '-' }
            $name = ($name -replace '[|"%&^<>!]', ' ').Trim()
            $rows += ('{0}|{1}|{2}' -f $id, $source, $name)
        }
    }

    $dashWidth = 0
    if ($sepIndex -ge 1) {
        for ($q = $sepIndex - 1; $q -lt $endIndex; $q++) {
            if ($q -eq $sepIndex) { continue }
            $t = $lines[$q]
            if ($q -eq $sepIndex - 1) { $t = $t -replace '\s+\S+\s*$', '' } else { $t = $t -replace '\s+(winget|msstore)\s*$', '' }
            if ($t.Length -gt $dashWidth) { $dashWidth = $t.Length }
        }
    }

    for ($k = 0; $k -lt $lines.Count; $k++) {
        if ($sepIndex -ge 1 -and $k -eq $endIndex) { Write-Host ('-' * $dashWidth); Write-Host '' }
        $text = $lines[$k]
        if ($text -match '^[\s\-\\|/]*$') { continue }
        if ($sepIndex -ge 1) {
            if ($k -eq $sepIndex - 1) { $text = $text -replace '\s+\S+\s*$', '' }
            elseif ($k -gt $sepIndex -and $k -lt $endIndex) { $text = $text -replace '\s+(winget|msstore)\s*$', '' }
        }
        Write-Host $text
        if ($sepIndex -ge 1 -and $k -eq $sepIndex - 1) {
            $underline = ''
            foreach ($m in [regex]::Matches($text, '\S+(?: \S+)*')) { $underline = $underline.PadRight($m.Index) + ('-' * $m.Length) }
            Write-Host $underline
        }
    }

    if ($sepIndex -lt 0 -and $exitCode -ne 0) { exit 0 }

    [System.IO.File]::WriteAllLines($OutFile, [string[]]$rows, (New-Object System.Text.UTF8Encoding($false)))
} catch {
}

exit 0
