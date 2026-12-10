<#
    Opt-in end-to-end smoke test for DatHex.bat.

    This actually launches DatHex.bat as a real process and drives it via
    stdin, so it needs: an elevated (Administrator) shell, a real internet
    connection, and winget present. It only ever exercises the safe
    "select language -> Exit" path (never option 1/4, which would trigger
    a real winget upgrade) -- so it's side-effect-free.

    Not run by CI by default (see .github/workflows/tests.yml) because CI
    runners are not guaranteed to be elevated/have winget. Run locally
    with:

        Invoke-Pester -Path .\tests\DatHex.E2E.Tests.ps1 -Output Detailed
#>

# Evaluated at discovery time (outside It/BeforeAll) so it can drive -Skip.
$script:IsElevated = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$script:HasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)
try {
    $script:HasInternet = (New-Object System.Net.NetworkInformation.Ping).Send('8.8.8.8', 2000).Status -eq 'Success'
} catch {
    $script:HasInternet = $false
}
$script:CanRunE2E = $script:IsElevated -and $script:HasWinget -and $script:HasInternet

BeforeAll {
    $script:BatPath = Join-Path $PSScriptRoot '..\DatHex.bat'

    function Invoke-DatHexSmoke {
        param([string[]]$InputLines = @('1', '5'))

        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = 'cmd.exe'
        $psi.Arguments = "/c `"$script:BatPath`""
        $psi.RedirectStandardInput = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true

        $proc = [System.Diagnostics.Process]::Start($psi)
        # Language choice, then straight to "Exit" (option 5).
        foreach ($line in $InputLines) {
            $proc.StandardInput.WriteLine($line)
        }
        $proc.StandardInput.Close()

        $stdout = $proc.StandardOutput.ReadToEnd()
        $proc.WaitForExit(30000) | Out-Null
        if (-not $proc.HasExited) { $proc.Kill(); throw 'DatHex.bat did not exit within 30s' }
        return [PSCustomObject]@{
            StdOut   = $stdout
            ExitCode = $proc.ExitCode
        }
    }
}

Describe 'E2E Testing (live smoke test)' -Tag 'E2E' -Skip:(-not $script:CanRunE2E) {

    It 'launches, shows the main menu, and exits cleanly on the English path (1 -> 5)' {
        $result = Invoke-DatHexSmoke -InputLines @('1', '5')
        $result.StdOut | Should -Match 'MAIN MENU'
        $result.StdOut | Should -Match 'Exiting DatHex'
        $result.ExitCode | Should -Be 0
    }

    It 'launches, shows the main menu, and exits cleanly on the Turkish path (2 -> 5)' {
        $result = Invoke-DatHexSmoke -InputLines @('2', '5')
        $result.StdOut | Should -Match 'ANA MEN'
        $result.StdOut | Should -Match 'çıkılıyor'
        $result.ExitCode | Should -Be 0
    }

    It 'rejects invalid language input and accepts a valid choice on retry' {
        $result = Invoke-DatHexSmoke -InputLines @('invalid', '1', '5')
        $result.StdOut | Should -Match 'Invalid selection! Please enter 1 or 2'
        $result.StdOut | Should -Match 'MAIN MENU'
        $result.StdOut | Should -Match 'Exiting DatHex'
        $result.ExitCode | Should -Be 0
    }
}

if (-not $script:CanRunE2E) {
    $reasons = @()
    if (-not $script:IsElevated) { $reasons += 'not running elevated (Administrator)' }
    if (-not $script:HasWinget)  { $reasons += 'winget not found' }
    if (-not $script:HasInternet) { $reasons += 'no internet connection' }
    Write-Host "E2E Testing skipped: $($reasons -join '; ')" -ForegroundColor Yellow
}
