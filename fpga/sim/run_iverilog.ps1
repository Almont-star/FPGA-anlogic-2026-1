param(
    [Parameter(Mandatory=$true)][string]$IcarusBin,
    [string[]]$Tests,
    [string]$BuildDirectory = (Join-Path $PSScriptRoot 'work\icarus')
)
$ErrorActionPreference = 'Stop'
$iv = Join-Path $IcarusBin 'iverilog.exe'
$vvp = Join-Path $IcarusBin 'vvp.exe'
if (!(Test-Path -LiteralPath $iv) -or !(Test-Path -LiteralPath $vvp)) { throw 'Icarus binaries missing' }
New-Item -ItemType Directory -Force -Path $BuildDirectory | Out-Null
$sources = @(Get-ChildItem (Join-Path $PSScriptRoot '..\rtl\app') -Filter '*.v' -File | ForEach-Object FullName)
$sources += @(Get-ChildItem (Join-Path $PSScriptRoot '..\rtl\reference') -Filter '*.v' -File | ForEach-Object FullName)
if (!$Tests) { $Tests = @(Get-ChildItem $PSScriptRoot -Filter 'tb_*.v' -File | ForEach-Object BaseName) }
foreach ($test in $Tests) {
    $exe = Join-Path $BuildDirectory "$test.vvp"
    $extra = @()
    $flags = @()
    if ($test -eq 'tb_design_top_wrapper_controls') {
        # Ideal-clock/ISP-injection harness for the real wrapper. Unknown vendor
        # PHY/DDR/IP modules are black boxes here, not a silicon/video-link test.
        $flags = @('-i')
        $extra = @(
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\hdl_source\design_top_wrapper.v'),
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\hdl_source\isp\isp_top.v'),
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\hdl_source\data_96bit_to_128bit.v')
        )
    }
    & $iv -g2012 -Wall -Wno-timescale @flags -I (Join-Path $PSScriptRoot '..\rtl\app') -s $test -o $exe $sources $extra (Join-Path $PSScriptRoot "$test.v")
    if ($LASTEXITCODE -ne 0) { throw "$test compile failed" }
    $log = & $vvp $exe 2>&1
    $rc = $LASTEXITCODE
    $log | Set-Content -LiteralPath (Join-Path $BuildDirectory "$test.log")
    if ($rc -ne 0 -or !($log | Select-String -SimpleMatch "$test PASS")) { $log | Write-Output; throw "$test failed" }
    Write-Output "$test PASS"
}
Write-Output "Icarus regression: $($Tests.Count)/$($Tests.Count) PASS"
