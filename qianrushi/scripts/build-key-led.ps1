#requires -Version 7.0
[CmdletBinding()]
param([string]$GowinShellPath)

$ErrorActionPreference = 'Stop'
$workspaceRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
if (-not $GowinShellPath) {
    $desktop = [Environment]::GetFolderPath('Desktop')
    $candidates = @(
        (Join-Path $desktop 'FPGA-local-tools\Gowin\Gowin_V1.9.12.03_x64\IDE\bin\gw_sh.exe'),
        'D:\Gowin\IDE\bin\gw_sh.exe',
        'C:\Gowin\IDE\bin\gw_sh.exe'
    )
    $GowinShellPath = $candidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $GowinShellPath) {
        throw "Specify -GowinShellPath, for example 'D:\Gowin\IDE\bin\gw_sh.exe'."
    }
}
$gowinShell = (Resolve-Path -LiteralPath $GowinShellPath).Path
$projectRoot = Join-Path $workspaceRoot '01_gowin/topic_1/projects/work/key_led'
$runId = (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0, 6)
$outputRoot = Join-Path $workspaceRoot "01_gowin/topic_1/output/key_led/$runId"
$null = New-Item -ItemType Directory -Path $outputRoot
$logPath = Join-Path $outputRoot 'console.log'
$oldBuildDir = $env:KEY_LED_BUILD_DIR
try {
    $env:KEY_LED_BUILD_DIR = $outputRoot
    & $gowinShell (Join-Path $projectRoot 'build.tcl') 2>&1 | Tee-Object -FilePath $logPath
    $toolExitCode = $LASTEXITCODE
    $log = Get-Content -LiteralPath $logPath -Raw
    $bitstreams = @(Get-ChildItem -LiteralPath $outputRoot -Recurse -File -Filter '*.fs' | Where-Object Length -GT 0)
    if ($toolExitCode -ne 0 -or $log -notmatch '(?m)^KEY_LED_BUILD_SUCCESS\s*$' -or $bitstreams.Count -eq 0) {
        throw "Build did not complete with a nonempty bitstream. Review $logPath (exit $toolExitCode)."
    }
    $hashes = @($bitstreams | ForEach-Object { [ordered]@{file=[IO.Path]::GetRelativePath($outputRoot, $_.FullName);bytes=$_.Length;sha256=(Get-FileHash -LiteralPath $_.FullName).Hash} })
    [ordered]@{completed_at=(Get-Date -Format o);part='GW2A-LV55PG484C8/I7';device_version='C';top='led_ctrl';clock_period_ns=20;tool=$gowinShell;tool_exit_code=$toolExitCode;hardware_tested=$false;bitstreams=$hashes} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $outputRoot 'build-summary.json') -Encoding utf8
    Write-Output "Build artifacts: $outputRoot"
    Write-Output 'Inspect timing and asynchronous I/O warnings before considering hardware use.'
} finally { $env:KEY_LED_BUILD_DIR = $oldBuildDir }
