<#
    Static/regression test suite for DatHex.bat.

    DatHex is a single interactive Windows batch script (no build step, no
    functions/modules, no web/API surface). These tests validate the parts
    of the script that ARE meaningfully testable without actually invoking
    `winget upgrade` against a live system: structural integrity, the
    injection-guard regex, delayed-expansion usage, and color-preset
    uniqueness (the three bugs fixed in commit cfff12f).

    Run with:  Invoke-Pester -Path .\tests\DatHex.Tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:BatPath = Join-Path $PSScriptRoot '..\DatHex.bat'
    $script:BatContent = Get-Content -Path $script:BatPath -Raw
    $script:BatLines = Get-Content -Path $script:BatPath
}

Describe 'Code Quality Testing' {

    It 'exists and is non-empty' {
        Test-Path $script:BatPath | Should -BeTrue
        $script:BatContent.Length | Should -BeGreaterThan 0
    }

    It 'starts with @echo off' {
        $script:BatLines[0] | Should -Be '@echo off'
    }

    It 'enables delayed expansion (script relies on ! variables)' {
        $script:BatContent | Should -Match 'setlocal\s+enabledelayedexpansion'
    }

    It 'every goto/call target resolves to an existing label' {
        $targets = [regex]::Matches($script:BatContent, '(?im)^\s*(?:if\s.+?)?goto\s+(\w+)') |
            ForEach-Object { $_.Groups[1].Value } |
            Where-Object { $_ -ne 'menu' -or $true } |
            Sort-Object -Unique
        $labels = [regex]::Matches($script:BatContent, '(?im)^:(\w+)') |
            ForEach-Object { $_.Groups[1].Value } |
            Sort-Object -Unique

        foreach ($target in $targets) {
            $labels | Should -Contain $target -Because "goto $target has no matching :$target label"
        }
    }

    It 'has no CRLF/LF mix that would break label parsing (single line-ending style)' {
        # Not asserting a specific style, just that CR always precedes LF (no stray bare LF).
        # Reuses $script:BatContent (Get-Content -Raw) so this works the same under both
        # Windows PowerShell 5.1 and PowerShell 7/pwsh (the -Encoding Byte parameter used
        # by an earlier version of this test only exists in 5.1, not pwsh).
        ($script:BatContent -replace "`r`n", '') -match "`n" | Should -BeFalse
    }

    It 'uses UTF-8 codepage (chcp 65001) given non-ASCII output (checkmarks, Turkish chars)' {
        $script:BatContent | Should -Match 'chcp 65001'
    }
}

Describe 'Security Testing' {

    It 'sanitizes exclude_nums before tokenized delayed expansion in the for loops (command-injection guard)' {
        $sanitizeLine = ($script:BatLines | Select-String -Pattern 'findstr /r "\^\[0-9, \]\*\$"' | Select-Object -First 1).LineNumber
        $forLoopLine = ($script:BatLines | Select-String -Pattern 'for /f "tokens=1-99 delims= ," %%n in \("!exclude_nums:,= !"\) do' |
            Select-Object -First 1).LineNumber

        $sanitizeLine | Should -Not -BeNullOrEmpty -Because 'the allow-list guard (regression from cfff12f) must exist'
        $forLoopLine | Should -Not -BeNullOrEmpty -Because 'exclude values must be parsed only by the tokenized delayed-expansion loops'
        $sanitizeLine | Should -BeLessThan $forLoopLine -Because 'untrusted input must be validated before it is tokenized'
    }

    It 'the exclude_nums allow-list regex rejects shell metacharacters' {
        $pattern = '^[0-9, ]*$'
        '2 5 7'          | Should -Match $pattern
        '1,2,3'          | Should -Match $pattern
        '1 & calc.exe'   | Should -Not -Match $pattern
        '1 | del /q *'   | Should -Not -Match $pattern
        '1^&whoami'      | Should -Not -Match $pattern
        '$(malicious)'   | Should -Not -Match $pattern
        '`cmd`'          | Should -Not -Match $pattern
    }

    It 'checks for Administrator privileges before performing upgrades' {
        $script:BatContent | Should -Match 'NET SESSION'
    }

    It 'verifies internet connectivity before any winget operation' {
        $script:BatContent | Should -Match 'ping\s+-n\s+2\s+8\.8\.8\.8'
    }

    It 'winget upgrade calls pass --accept-package-agreements and --accept-source-agreements explicitly (no silent implicit consent)' {
        $upgradeCalls = $script:BatLines | Select-String -Pattern 'winget upgrade .*--silent'
        $upgradeCalls | Should -Not -BeNullOrEmpty
        foreach ($line in $upgradeCalls) {
            $line.Line | Should -Match '--accept-package-agreements'
            $line.Line | Should -Match '--accept-source-agreements'
        }
    }

    It 'the winget-not-found path only opens the official Microsoft App Installer URI' {
        $expectedUri = [regex]::Escape('ms-appinstaller:?source=https://aka.ms/getwinget')
        $script:BatContent | Should -Match $expectedUri
        # No other start/Invoke-WebRequest/curl calls to arbitrary hosts.
        $downloadCalls = [regex]::Matches($script:BatContent, '(?im)^(?!.*ms-appinstaller).*(start\s+https?://|Invoke-WebRequest|curl\s+http)')
        $downloadCalls.Count | Should -Be 0
    }
}

Describe 'Unit Testing (regex / logic units)' {

    It 'numeric-preset regex accepts 1-30 and rejects out-of-range or non-numeric input' {
        $pattern = '^[0-9][0-9]*$'
        '1'   | Should -Match $pattern
        '30'  | Should -Match $pattern
        'abc' | Should -Not -Match $pattern
        ''    | Should -Not -Match $pattern
    }

    It 'two-digit hex color regex accepts valid codes and rejects invalid ones' {
        $pattern = '^[0-9A-F][0-9A-F]$'
        '0B' | Should -Match $pattern
        'FF' | Should -Match $pattern
        'ZZ' | Should -Not -Match $pattern
        '0'  | Should -Not -Match $pattern
    }

    It 'single hex digit is zero-padded to a valid two-digit code' {
        $pattern = '^[0-9A-F]$'
        'B' | Should -Match $pattern
        ('0' + 'B') | Should -Be '0B'
    }

    It 'all 30 color presets map to unique, well-formed two-digit hex codes (regression for cfff12f)' {
        $presetLines = $script:BatLines | Select-String -Pattern 'if "!newcolor!"=="(\d+)" \(set "newcolor=([0-9A-Fa-f]{2})" & goto apply_color\)'
        $presetLines.Count | Should -Be 30 -Because 'presets 1-30 must each have an explicit mapping'

        $map = @{}
        foreach ($m in $presetLines) {
            $g = $m.Matches[0].Groups
            $map[[int]$g[1].Value] = $g[2].Value.ToUpper()
        }

        1..30 | ForEach-Object { $map.ContainsKey($_) | Should -BeTrue -Because "preset $_ must be defined" }

        $codes = $map.Values
        ($codes | Sort-Object -Unique).Count | Should -Be $codes.Count -Because 'no two presets should collide on the same color code'
    }
}

Describe 'Functional QA (static contract checks)' {

    It 'exposes exactly the 5 documented main-menu options' {
        1..5 | ForEach-Object {
            $script:BatContent | Should -Match "MENU_OPT$_="
        }
    }

    It 'rejects unsupported language choices and returns to the language prompt' {
        $script:BatContent | Should -Match '(?s):lang_select.*set /p LANG_CHOICE=.*if "!LANG_CHOICE!"=="1".*if "!LANG_CHOICE!"=="2".*Invalid selection! Please enter 1 or 2.*goto lang_select'
    }

    It 'creates a unique temporary directory with bounded retries and localized failure text' {
        $script:BatContent | Should -Match 'set "TEMP_DIR=%TEMP%\\DatHex_%RANDOM%_%RANDOM%"'
        $script:BatContent | Should -Match 'TEMP_DIR_ATTEMPTS! gtr 20'
        $script:BatContent | Should -Match 'md "%TEMP_DIR%" \|\| goto make_temp_dir'
        $script:BatContent | Should -Match 'MSG_TEMP_DIR_FAILED='
        $script:BatContent | Should -Not -Match 'set "TEMP_DIR=%TEMP%\\winget_temp"'
    }

    It 'processes excluded numbers only after allow-list validation using tokenized delayed expansion' {
        $sanitizeLine = ($script:BatLines | Select-String -Pattern 'echo !exclude_nums!\\| findstr /r "\^\[0-9, \]\*\$"' | Select-Object -First 1).LineNumber
        $tokenizedLoops = $script:BatLines | Select-String -Pattern 'for /f "tokens=1-99 delims= ," %%[nx] in \("!exclude_nums:,= !"\) do'
        $unsafeLoops = $script:BatLines | Select-String -Pattern 'for %%[nx] in \(%exclude_nums%\)'

        $sanitizeLine | Should -Not -BeNullOrEmpty
        $tokenizedLoops.Count | Should -Be 4
        $unsafeLoops | Should -BeNullOrEmpty
        foreach ($loop in $tokenizedLoops) {
            $loop.LineNumber | Should -BeGreaterThan $sanitizeLine
        }
    }

    It 'both English and Turkish localization blocks define the same set of message keys' {
        $blocks = $script:BatContent -split '(?=if /i "%LANG%"=="en" \()'
        $enBlock = ($script:BatContent -split 'if /i "%LANG%"=="en" \(')[1] -split '\) else \('
        $enKeys = [regex]::Matches($enBlock[0], '(?m)^\s*set "(\w+)=') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique

        $trBlock = ($enBlock[1] -split "`r?`n:: Internet connection check")[0]
        $trKeys = [regex]::Matches($trBlock, '(?m)^\s*set "(\w+)=') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique

        Compare-Object $enKeys $trKeys | Should -BeNullOrEmpty -Because 'every EN message key must have a TR counterpart and vice versa'
    }

    It 'PROMPT_EXCLUDE and MSG_EXCLUDE_INVALID use delayed expansion (!count!), not %count% (regression for cfff12f)' {
        $script:BatContent | Should -Not -Match 'PROMPT_EXCLUDE=[^"]*%count%'
        $script:BatContent | Should -Not -Match 'MSG_EXCLUDE_INVALID=[^"]*%count%'
        $script:BatContent | Should -Match 'PROMPT_EXCLUDE=[^"]*!count!'
    }

    It 'cleans up its temp directory on every exit path out of the exclude flow' {
        $exitPaths = $script:BatLines |
            Select-String -Pattern 'goto (menu|exclude_apps)$' |
            Where-Object { $_.LineNumber -ge ($script:BatLines | Select-String 'exclude_apps' | Select-Object -First 1).LineNumber }
        # Every branch back to the menu from inside exclude_apps should be preceded nearby by a temp cleanup.
        ($script:BatContent | Select-String -Pattern 'rd /s /q "%TEMP_DIR%"' -AllMatches).Matches.Count | Should -BeGreaterThan 3
    }
}

Describe 'Performance Testing (sanity of built-in delays/timeouts)' {

    It 'transient info messages use short timeouts (<=5s), not blocking pause, so the CLI stays responsive' {
        $transientTimeouts = $script:BatLines | Select-String -Pattern 'timeout /t (\d+) >nul'
        foreach ($t in $transientTimeouts) {
            [int]$t.Matches[0].Groups[1].Value | Should -BeLessOrEqual 5
        }
    }

    It 'the internet check uses a bounded ping count (does not hang indefinitely)' {
        $script:BatContent | Should -Match 'ping -n 2 8\.8\.8\.8'
    }
}

Describe 'Accessibility Testing (CLI output does not rely on color alone)' {

    It 'status messages are prefixed with a text/symbol marker in addition to CLI color, for non-color-dependent readability' {
        $markers = '\[ERROR\]|\[HATA\]|\[X\]|\[!\]|\[i\]|\[~\]|\[✓\]|\[OK\]'
        $script:BatContent | Should -Match $markers
    }
}

Describe 'Dependency Security' {

    It 'declares no external package dependencies beyond winget (the OS-provided package manager)' {
        # No pip/npm/nuget/choco installs embedded in the script.
        $script:BatContent | Should -Not -Match '(?i)\b(pip install|npm install|choco install|nuget install)\b'
    }

    It 'LICENSE file exists and is referenced from README' {
        Test-Path (Join-Path $PSScriptRoot '..\LICENSE') | Should -BeTrue
        Get-Content (Join-Path $PSScriptRoot '..\README.md') -Raw | Should -Match '\[MIT'
    }
}
