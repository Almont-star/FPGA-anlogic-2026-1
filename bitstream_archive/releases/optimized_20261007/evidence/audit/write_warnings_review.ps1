$ErrorActionPreference='Stop'
$batch=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$baseline=(Resolve-Path (Join-Path $batch '../20261006_full_feature_clarity')).Path
$baselineBuild=Join-Path $baseline 'fpga/xt_vision/td_project/clarity_full_20261006_r1'
$warningPattern='(?m)^[^\r\n]*(?:CRITICAL-WARNING|WARNING|Warning):[^\r\n]*'
function Warnings($build) {
    @(foreach($run in @('syn_1','phy_1')) {
        $raw=Get-Content -LiteralPath (Join-Path $build "$run/console.log") -Raw
        if($raw -match '(?im)\b(?:ERROR|FATAL)\s*:|^\s*(?:ERROR|FATAL)\b'){throw "Tool error in $build/$run"}
        [regex]::Matches($raw,$warningPattern)|ForEach-Object {
            [pscustomobject]@{Run=$run;Text=$_.Value}
        }
    })
}
function Inventory($warnings) {
    @($warnings|Group-Object {"$($_.Run)|$($_.Text)"}|ForEach-Object {"$($_.Count)|$($_.Name)"}|Sort-Object)
}
function InputRecord($path) {
    $full=(Resolve-Path -LiteralPath $path).Path
    [pscustomobject]@{Path=$full;SHA256=(Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash}
}
$baseWarnings=Warnings $baselineBuild
$constraints=@('fpga/xt_vision/user_source/constraints_source/pin.adc',
 'fpga/xt_vision/td_project/camera_to_dsi_display.sdc',
 'fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src/adc/ddr2.adc',
 'fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src/sdc/ddr2.sdc',
 'fpga/xt_vision/user_source/ip_source/w128_d512_fifo/w128_d512_fifo.tcl')
foreach($candidate in @('optimized17')) {
    $case=Join-Path $batch $candidate
    $build=Join-Path $case "fpga/xt_vision/td_project/chroma_${candidate}_r1"
    $out=Join-Path $case 'audit/warnings_review_r1.json'
    if(Test-Path -LiteralPath $out){throw "Review already exists: $out"}
    $warnings=Warnings $build
    $diff=@(Compare-Object (Inventory $baseWarnings) (Inventory $warnings))
    if($diff.Count -ne 0){throw "Unexpected warning multiset difference: $candidate"}
    $constraintRecords=@(foreach($relative in $constraints) {
        $actual=InputRecord (Join-Path $case $relative)
        $base=InputRecord (Join-Path $baseline $relative)
        if($actual.SHA256 -ne $base.SHA256){throw "Constraint changed: $relative"}
        [pscustomobject]@{RelativePath=$relative;Candidate=$actual;Baseline=$base;Unchanged=$true}
    })
    $inputs=@(foreach($relative in @('syn_1/console.log','phy_1/console.log','phy_1/final_timing.rpt',
        'phy_1/camera_to_dsi_display_chk.timing','phy_1/camera_to_dsi_display_exception.timing',
        'phy_1/camera_to_dsi_display_phy.area')){InputRecord (Join-Path $build $relative)})
    $baseInputs=@(foreach($relative in @('syn_1/console.log','phy_1/console.log','phy_1/final_timing.rpt',
        'phy_1/camera_to_dsi_display_chk.timing','phy_1/camera_to_dsi_display_exception.timing',
        'phy_1/camera_to_dsi_display_phy.area')){InputRecord (Join-Path $baselineBuild $relative)})
    $timing=Get-Content -LiteralPath (Join-Path $build 'phy_1/final_timing.rpt') -Raw
    $coverage=[double]([regex]::Match($timing,'STA coverage\s+:\s+([0-9.]+)%').Groups[1].Value)
    $report=[ordered]@{
        Result='PASS';Candidate=$candidate;BuildTag="chroma_${candidate}_r1"
        Reviewer='Primary agent, exact warning multiset comparison against board-tested 09';ReviewedUtc=[DateTime]::UtcNow.ToString('o')
        AcceptanceScope='Warning inventory and inherited-warning risk review only; experimental board-comparison candidates, not timing/release signoff'
        WarningsExplicitlyAccepted=$true
        AcceptanceRationale=@(
            'All 136 warning lines, with run names and occurrence counts, exactly match the already-board-tested 09 baseline. No new warning is waived.'
            'HDL width/unconnected/vendor undriven pins, DDR encrypted latch and async reset/set, ignored I2C initialization and RAM_STYLE fallback remain inherited implementation limitations; unchanged sources and unchanged observed warning instances accepted only for this controlled experiment.'
            'Anonymous-name warnings are netlist traceability limits, not proof of RAM behavior. New-core inferred RAM mode requires separate mapped-netlist verification.'
            'Two PHY-5060 critical warnings, PLL/IO and clock-buffer warnings, and unmatched clock queries are inherited. Final HDMI clock/path evidence exists, but this does not certify I2C, camera-clock output, all CDC or unconstrained paths.'
            'The original 95 percent coverage gate remains unchanged and is decided by the separate TD checker. This warning-only review cannot override that gate.'
        )
        Inputs=$inputs;BaselineInputs=$baseInputs;Constraints=$constraintRecords
        WarningCount=$warnings.Count;BaselineWarningCount=$baseWarnings.Count
        WarningMultisetExactlyMatchesBaseline=$true;NewWarnings=@();RemovedWarnings=@()
        WarningCodeCounts=@($warnings|Group-Object {"$($_.Run)|$([regex]::Match($_.Text,'(?:HDL|SYN|USR|PHY)-\d+').Value)"}|ForEach-Object {[pscustomobject]@{Code=$_.Name;Count=$_.Count}}|Sort-Object Code)
        Warnings=$warnings
        TimingGatePassed=$null;TimingGateDecisionMade=$false;CoveragePercent=$coverage;RequiredCoveragePercent=95
        CoverageRootCauseResolved=$false
        StaScope='Routed both corners and positive reported setup/hold; partial STA, not full signoff. Coverage investigation tracked separately.'
        BoardImageQualityValidated=$false
    }
    $report|ConvertTo-Json -Depth 10|Set-Content -LiteralPath $out -Encoding UTF8
    foreach($i in $inputs){if((Get-FileHash -LiteralPath $i.Path).Hash -ne $i.SHA256){throw "Input changed while reviewed: $($i.Path)"}}
    Write-Output "WARNING_SCOPE_PASS $candidate count=$($warnings.Count) coverage=$coverage timingGate=not-decided"
}
