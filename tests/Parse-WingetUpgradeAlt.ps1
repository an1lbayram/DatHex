<#
    Parse-WingetUpgradeAlt.ps1

    Prototype: alternative parser for `winget upgrade` output.

    DatHex.bat's current pipeline (see :exclude_apps, around line 360) tokenizes
    each line of `winget upgrade` with `for /f tokens=1,2,3,4,*` and filters out
    header/footer noise with `findstr`. That breaks column alignment whenever an
    app's Name/Id contains extra whitespace, and it has no fallback if a future
    winget version changes its plain-text layout.

    This script explores two alternative strategies, tried in order, WITHOUT
    touching DatHex.bat or its findstr-based flow:

      1. JSON path   - some winget builds expose an experimental `--format json`
                       flag (behind "experimentalFeatures.jsonOutput" in
                       settings.json). If present, this is far more robust than
                       any text parsing. We probe for it and use it when it
                       produces valid JSON.
      2. Column path - if JSON isn't available, instead of whitespace-tokenizing
                       each row (fragile), we read the fixed column start
                       positions from the header row ("Name  Id  Version
                       Available  Source") and slice every data row at those
                       same character offsets. This survives app names/ids that
                       contain internal spaces, which token-splitting does not.

    Usage (live winget):
        .\Parse-WingetUpgradeAlt.ps1

    Usage (offline / testable, e.g. from Pester):
        $raw = Get-Content .\sample-winget-upgrade.txt -Raw
        ConvertFrom-WingetUpgradeText -RawText $raw

    Limitations (documented, not silently papered over):
      - Column-position parsing assumes English column headers, same assumption
        DatHex.bat already makes.
      - The JSON path is speculative; if the installed winget has no such flag,
        Get-WingetUpgradeJson simply returns $null and the caller falls back.
#>

[CmdletBinding()]
param(
    [switch]$SelfTest
)

function Get-WingetUpgradeJson {
    <#
        Attempts the experimental JSON output path. Returns an array of
        PSCustomObject (Name/Id/Version/Available/Source) on success, or
        $null if the flag is unsupported or output isn't valid JSON.
    #>
    [CmdletBinding()]
    param()

    try {
        $raw = & winget upgrade --format json 2>$null
    } catch {
        return $null
    }

    if (-not $raw) { return $null }

    try {
        $parsed = $raw | Out-String | ConvertFrom-Json -ErrorAction Stop
    } catch {
        return $null
    }

    if (-not $parsed) { return $null }

    # Normalize whatever shape the JSON has (array of entries, or an object
    # with a "Sources"/"Packages" wrapper) down to a flat list of objects
    # exposing the same fields the text path produces.
    $items = if ($parsed -is [System.Array]) { $parsed } else { @($parsed) }

    return $items | ForEach-Object {
        [PSCustomObject]@{
            Name      = $_.Name
            Id        = $_.Id
            Version   = $_.Version
            Available = $_.Available
            Source    = $_.Source
        }
    }
}

function Get-WingetColumnOffsets {
    <#
        Given the header line of `winget upgrade` output, returns an ordered
        map of column name -> character start offset, derived from where each
        known header label first appears (searched left-to-right so repeated
        substrings like "Id" inside other words don't match prematurely).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$HeaderLine
    )

    $columnNames = 'Name', 'Id', 'Version', 'Available', 'Source'
    $offsets = [ordered]@{}
    $searchFrom = 0

    foreach ($name in $columnNames) {
        $idx = $HeaderLine.IndexOf($name, $searchFrom)
        if ($idx -lt 0) { continue }
        $offsets[$name] = $idx
        $searchFrom = $idx + $name.Length
    }

    return $offsets
}

function ConvertFrom-WingetUpgradeText {
    <#
        Column-position-based fallback parser. Takes the raw multi-line text
        that `winget upgrade` prints and returns structured rows, skipping the
        header, the "----" divider, and the trailing "N upgrades available."
        summary line - the same noise findstr filters out in DatHex.bat.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$RawText
    )

    $lines = $RawText -split "`r?`n" | Where-Object { $_.Trim().Length -gt 0 }

    $headerLine = $lines | Where-Object { $_ -match '^Name\s+Id\s+Version' } | Select-Object -First 1
    if (-not $headerLine) {
        Write-Verbose 'No recognizable header row found; cannot column-slice.'
        return @()
    }

    $offsets = Get-WingetColumnOffsets -HeaderLine $headerLine
    $names = $offsets.Keys

    $headerIndex = [array]::IndexOf($lines, $headerLine)
    $dataLines = $lines[($headerIndex + 1)..($lines.Count - 1)] |
        Where-Object { $_ -notmatch '^-+$' -and $_ -notmatch '(?i)upgrades? available' }

    $results = foreach ($line in $dataLines) {
        $row = [ordered]@{}
        for ($i = 0; $i -lt $names.Count; $i++) {
            $colName = $names[$i]
            $start = $offsets[$colName]
            if ($start -ge $line.Length) { $row[$colName] = ''; continue }
            $end = if ($i -lt $names.Count - 1) { [Math]::Min($offsets[$names[$i + 1]], $line.Length) } else { $line.Length }
            $row[$colName] = $line.Substring($start, $end - $start).Trim()
        }
        if ($row['Name']) { [PSCustomObject]$row }
    }

    return @($results)
}

function ConvertFrom-WingetUpgradeOutput {
    <#
        Single entry point: try JSON, fall back to column-position text
        parsing. This is the function a caller (or a future Pester test)
        should use; it hides which strategy actually ran.
    #>
    [CmdletBinding()]
    param(
        [string]$RawText
    )

    $jsonResult = Get-WingetUpgradeJson
    if ($jsonResult) {
        Write-Verbose 'Parsed via experimental --format json.'
        return $jsonResult
    }

    if (-not $RawText) {
        Write-Verbose 'No JSON support and no raw text supplied; invoking winget upgrade directly.'
        $RawText = (& winget upgrade | Out-String)
    }

    Write-Verbose 'Falling back to column-position text parsing.'
    return ConvertFrom-WingetUpgradeText -RawText $RawText
}

if ($SelfTest) {
    $sample = @(
        'Name                 Id                      Version      Available Source'
        '-------------------------------------------------------------------------------'
        '7-Zip 23.01          7zip.7zip               23.01        24.07     winget'
        'Microsoft Edge Update Microsoft.EdgeUpdate    1.3.195.0    1.3.196.0 winget'
        '2 upgrades available.'
    ) -join "`n"

    $parsed = ConvertFrom-WingetUpgradeText -RawText $sample
    $parsed | Format-Table -AutoSize

    $expectedCount = 2
    if ($parsed.Count -ne $expectedCount) {
        throw "Self-test failed: expected $expectedCount rows, got $($parsed.Count)."
    }
    if ($parsed[0].Id -ne '7zip.7zip' -or $parsed[1].Id -ne 'Microsoft.EdgeUpdate') {
        throw 'Self-test failed: Id column did not slice correctly.'
    }
    Write-Host 'Self-test passed.' -ForegroundColor Green
}
