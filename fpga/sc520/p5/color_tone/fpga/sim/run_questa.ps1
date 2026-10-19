param(
    [string]$QuestaBin = 'C:\intelFPGA_lite\24.1std\questa_fse\win64',
    [string]$LicenseFile = $env:SALT_LICENSE_SERVER
)

$ErrorActionPreference = 'Stop'
if (-not $LicenseFile -or -not (Test-Path -LiteralPath $LicenseFile)) {
    throw 'Pass -LicenseFile with the local Questa license path.'
}
$env:SALT_LICENSE_SERVER = $LicenseFile
$vlib = Join-Path $QuestaBin 'vlib.exe'
$vlog = Join-Path $QuestaBin 'vlog.exe'
$vsim = Join-Path $QuestaBin 'vsim.exe'
foreach ($tool in @($vlib, $vlog, $vsim)) {
    if (-not (Test-Path -LiteralPath $tool)) { throw "Missing Questa tool: $tool" }
}

Push-Location $PSScriptRoot
try {
    if (-not (Test-Path -LiteralPath 'work/_info')) {
        & $vlib work
        if ($LASTEXITCODE -ne 0) { throw 'vlib failed' }
    }
    $sources = @(
        Get-ChildItem -LiteralPath '..\rtl\reference' -Filter '*.v' -File | ForEach-Object FullName
        Get-ChildItem -LiteralPath '..\rtl\app' -Filter '*.v' -File | ForEach-Object FullName
        # The formal-wrapper harness uses Icarus -i to black-box vendor IP.
        # Keep it out of this 17-test Questa app/ref-only compilation.
        Get-ChildItem -LiteralPath '.' -Filter 'tb_*.v' -File |
            Where-Object { $_.BaseName -notin @(
                'tb_design_top_wrapper_controls', 'tb_hdmi_mixer_equivalence',
                'tb_divider_reference', 'tb_awb_gain_equivalence',
                'tb_awb_equivalence', 'tb_signal_delay_equivalence',
                'tb_target_stats_equivalence'
            ) } | ForEach-Object FullName
    )
    # Testbench sized casts use SystemVerilog, matching Icarus -g2012.
    & $vlog -sv -work work '+incdir+..\rtl\app' $sources
    if ($LASTEXITCODE -ne 0) { throw 'vlog failed' }
    $tests = @(
        'tb_alert_control', 'tb_gray_96', 'tb_red_mask', 'tb_video_mode_mux_96',
        'tb_target_stats_96', 'tb_key_control', 'tb_mode_control', 'tb_motion_intrusion',
        'tb_frame_metadata_cdc', 'tb_xt_osd_overlay', 'tb_xt_video_pipeline_96',
        'tb_vision_app_top', 'tb_style_map_96', 'tb_key_bank_router',
        'tb_switch_control', 'tb_contrast_enhance_96', 'tb_display_stream_96',
        'tb_brightness_compare', 'tb_xt_detail_enhance_hdmi', 'tb_xt_rgb_diagnostic_hdmi'
    )
    foreach ($test in $tests) {
        $output = & $vsim -c -do 'run -all; quit -f' "work.$test" 2>&1
        if ($LASTEXITCODE -ne 0 -or -not ($output | Select-String -SimpleMatch "$test PASS")) {
            $output | Write-Output
            throw "$test failed"
        }
        Write-Output "$test PASS"
    }
    Write-Output "Questa regression: $($tests.Count)/$($tests.Count) PASS"
} finally {
    Pop-Location
}
