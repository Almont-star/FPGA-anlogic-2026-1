param(
    [Parameter(Mandatory=$true)][string]$IcarusBin,
    [string]$TDHome = 'D:\Anlogic\TD_6.2.1_SP1_6.2.178.840',
    [string[]]$Tests,
    [string]$BuildDirectory = (Join-Path $PSScriptRoot 'work\icarus')
)
$ErrorActionPreference = 'Stop'
$iv = Join-Path $IcarusBin 'iverilog.exe'
$vvp = Join-Path $IcarusBin 'vvp.exe'
if (!(Test-Path -LiteralPath $iv) -or !(Test-Path -LiteralPath $vvp)) { throw 'Icarus binaries missing' }
New-Item -ItemType Directory -Force -Path $BuildDirectory | Out-Null
function Get-TdPlainModel([string]$Name, [string]$Directory = 'common') {
    # Icarus cannot parse IEEE-1735 encrypted blocks. The divider uses only
    # publicly readable AL_DFF_X/LUT/ADDER primitives. Omit unused protected
    # blocks without decrypting or altering any readable model behavior.
    $original = Join-Path $TDHome "sim_release\$Directory\$Name"
    $cache = Join-Path $BuildDirectory 'td_models'
    New-Item -ItemType Directory -Force -Path $cache | Out-Null
    $destination = Join-Path $cache $Name
    $raw = [IO.File]::ReadAllText($original)
    $plain = [regex]::Replace($raw, '(?s)`pragma\s+protect\s+begin_protected.*?`pragma\s+protect\s+end_protected', '// Unused encrypted section omitted for Icarus.')
    [IO.File]::WriteAllText($destination, $plain, [Text.UTF8Encoding]::new($false))
    [PSCustomObject]@{
        Original=$original; OriginalSHA256=(Get-FileHash -LiteralPath $original).Hash
        PlainModel=$destination; PlainSHA256=(Get-FileHash -LiteralPath $destination).Hash
    } | ConvertTo-Json | Set-Content -LiteralPath "$destination.provenance.json"
    return $destination
}
$sources = @(Get-ChildItem (Join-Path $PSScriptRoot '..\rtl\app') -Filter '*.v' -File | ForEach-Object FullName)
$sources += @(Get-ChildItem (Join-Path $PSScriptRoot '..\rtl\reference') -Filter '*.v' -File | ForEach-Object FullName)
if (!$Tests) { $Tests = @(Get-ChildItem $PSScriptRoot -Filter 'tb_*.v' -File | ForEach-Object BaseName) }
$sources += @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot '../../../../rtl') -Filter '*.v' -File | ForEach-Object FullName)
foreach ($test in $Tests) {
    $exe = Join-Path $BuildDirectory "$test.vvp"
    $extra = @()
    $flags = @()
    if ($test -in @('tb_divider_reference', 'tb_awb_gain_equivalence', 'tb_awb_equivalence')) {
        $flags += @('-s', 'glbl')
        $extra = @(
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\ip_source\divider\divider_gate.v'),
            (Get-TdPlainModel 'al_map_basic.v'),
            (Get-TdPlainModel 'al_map_lut.v'),
            (Get-TdPlainModel 'al_map_adder.v'),
            (Get-TdPlainModel 'al_phy_glbl.v')
        )
    }
    if ($test -eq 'tb_awb_equivalence') {
        $extra += @(
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\hdl_source\awb.v'),
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\hdl_source\signal_delay.v'),
            (Join-Path $PSScriptRoot 'reference\awb_reference.v'),
            (Join-Path $PSScriptRoot 'reference\signal_delay_reference.v'),
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\ip_source\blk_mem_gen_awb_delay_signal\blk_mem_gen_awb_delay_signal.v'),
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\ip_source\blk_mem_gen_awb_delay_signal\ram_f84573da5ab5.v'),
            (Join-Path $PSScriptRoot 'models\ph1p_logic_eram_behavior.v')
        )
    }
    if ($test -eq 'tb_hdmi_mixer_equivalence') {
        $extra = @(
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\hdl_source\hdmi_mixer.v'),
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\hdl_source\anlogic_logo_rom.v'),
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\hdl_source\osd_char_lib.v'),
            (Join-Path $PSScriptRoot 'reference\hdmi_mixer_reference.v')
        )
    }
    if ($test -eq 'tb_signal_delay_equivalence') {
        $extra = @(
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\hdl_source\signal_delay.v'),
            (Join-Path $PSScriptRoot 'reference\signal_delay_reference.v'),
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\ip_source\blk_mem_gen_awb_delay_signal\blk_mem_gen_awb_delay_signal.v'),
            (Join-Path $PSScriptRoot '..\xt_vision\user_source\ip_source\blk_mem_gen_awb_delay_signal\ram_f84573da5ab5.v'),
            (Join-Path $PSScriptRoot 'models\ph1p_logic_eram_behavior.v')
        )
    }
    if ($test -eq 'tb_target_stats_equivalence') {
        $extra = @(
            (Join-Path $PSScriptRoot 'reference\target_stats_reference.v')
        )
    }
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
    $commandFile = Join-Path $BuildDirectory "$test.sources.f"
    @($sources)+@($extra)+@((Join-Path $PSScriptRoot "$test.v")) | ForEach-Object { $_.Replace('\','/') } | Set-Content -LiteralPath $commandFile -Encoding utf8
    $compile = & $iv -g2012 -Wall -Wno-timescale @flags -I (Join-Path $PSScriptRoot '..\rtl\app') -s $test -o $exe -c $commandFile 2>&1
    $rc = $LASTEXITCODE
    $compile | Set-Content -LiteralPath (Join-Path $BuildDirectory "$test.compile.log")
    if ($rc -ne 0) {
        $compile | Select-Object -First 12 | Write-Output
        $compile | Select-Object -Last 8 | Write-Output
        throw "$test compile failed; see $BuildDirectory/$test.compile.log"
    }
    $log = & $vvp $exe 2>&1
    $rc = $LASTEXITCODE
    $log | Set-Content -LiteralPath (Join-Path $BuildDirectory "$test.log")
    if ($rc -ne 0 -or !($log | Select-String -SimpleMatch "$test PASS")) { $log | Write-Output; throw "$test failed" }
    Write-Output "$test PASS"
}
Write-Output "Icarus regression: $($Tests.Count)/$($Tests.Count) PASS"
