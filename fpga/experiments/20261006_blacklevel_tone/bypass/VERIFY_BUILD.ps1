param([string]$CaseRoot=$PSScriptRoot,[string]$BuildTag='blacklevel_20261006_r1')
$ErrorActionPreference='Stop'
$CaseRoot=[IO.Path]::GetFullPath($CaseRoot)
$batch=Split-Path $PSScriptRoot -Parent
if($CaseRoot -notin @('bypass','black_only','black_tone' | ForEach-Object {Join-Path $batch $_})){throw 'Expected one of the three isolated candidates'}
$repo=[IO.Path]::GetFullPath((Join-Path $batch '../../..'))
$p0=Join-Path $repo 'fpga/p0_baseline'
$vision=Join-Path $CaseRoot 'fpga/xt_vision'
$build=Join-Path $vision "td_project/$BuildTag"
$phy=Join-Path $build 'phy_1'
foreach($flag in @('syn_1/.read_design.end.f','syn_1/.opt_rtl.end.f','syn_1/.opt_gate.end.f','phy_1/.opt_place.end.f','phy_1/.opt_route.end.f','phy_1/.bitgen.end.f')){
 if(!(Test-Path -LiteralPath (Join-Path $build $flag))){throw "Incomplete TD stage: $flag"}
}
function Metric([string]$text,[string]$pattern){
 $match=[regex]::Match($text,$pattern)
 if(!$match.Success){throw "Missing metric $pattern"};$match.Groups[1].Value
}
function Read-Io([string]$path){
 @([regex]::Matches((Get-Content -LiteralPath $path -Raw),'(?m)^\s*(\S+)\s+(INPUT|OUTPUT|INOUT)\s+(\S+)\s+(\S+)\s+') | ForEach-Object {
  "$($_.Groups[1].Value)|$($_.Groups[2].Value)|$($_.Groups[3].Value)|$($_.Groups[4].Value)"
 } | Sort-Object)
}
$manifest=Get-Content -LiteralPath (Join-Path $build 'source_manifest.json') -Raw | ConvertFrom-Json
foreach($item in $manifest){if((Get-FileHash -LiteralPath (Join-Path $CaseRoot $item.Path)).Hash -ne $item.SHA256){throw "Build input changed $($item.Path)"}}
$freeze=Get-Content -LiteralPath (Join-Path $CaseRoot 'source_freeze.json') -Raw | ConvertFrom-Json
foreach($item in $freeze){if((Get-FileHash -LiteralPath (Join-Path $CaseRoot $item.Path)).Hash -ne $item.SHA256){throw "Frozen input changed $($item.Path)"}}
$constraints=@('user_source/constraints_source/pin.adc','td_project/camera_to_dsi_display.sdc','user_source/hdl_source/ph1p35_ddr/ddr2/src/adc/ddr2.adc','user_source/hdl_source/ph1p35_ddr/ddr2/src/sdc/ddr2.sdc','user_source/ip_source/w128_d512_fifo/w128_d512_fifo.tcl')
foreach($relative in $constraints){if((Get-FileHash -LiteralPath (Join-Path $p0 $relative)).Hash -ne (Get-FileHash -LiteralPath (Join-Path $vision $relative)).Hash){throw "Original constraint changed $relative"}}
$pins=Read-Io (Join-Path $phy 'camera_to_dsi_display_phy.area')
$basePins=Read-Io (Join-Path $p0 'td_project/camera_to_dsi_display_Runs/phy_1/camera_to_dsi_display_phy.area')
if($pins.Count -ne 62 -or $basePins.Count -ne 62 -or @(Compare-Object $basePins $pins).Count -ne 0){throw 'Physical IO differs from P0'}
$timing=Get-Content -LiteralPath (Join-Path $phy 'final_timing.rpt') -Raw
$qor=Get-Content -LiteralPath (Join-Path $phy 'route.qor') -Raw
$area=Get-Content -LiteralPath (Join-Path $phy 'camera_to_dsi_display_phy.area') -Raw
$setup=[double](Metric $timing 'SWNS:\s+(-?[0-9.]+)ns')
$hold=[double](Metric $timing 'HWNS:\s+(-?[0-9.]+)ns')
$stns=[double](Metric $timing 'STNS:\s+(-?[0-9.]+)ns')
$htns=[double](Metric $timing 'HTNS:\s+(-?[0-9.]+)ns')
$seps=[int](Metric $qor 'Num of violated S-EP\s*\|\s*(\d+)')
$heps=[int](Metric $qor 'Num of violated H-EP\s*\|\s*(\d+)')
$bit=Join-Path $phy 'camera_to_dsi_display.bit'
$report=[PSCustomObject]@{
 Candidate=Split-Path $CaseRoot -Leaf;Build=$build;Bit=$bit;SHA256=(Get-FileHash -LiteralPath $bit).Hash;Bytes=(Get-Item -LiteralPath $bit).Length
 SetupNs=$setup;HoldNs=$hold;SetupTnsNs=$stns;HoldTnsNs=$htns;SetupViolations=$seps;HoldViolations=$heps
 TimingQualified=($setup -gt 0 -and $hold -gt 0 -and $stns -eq 0 -and $htns -eq 0 -and $seps -eq 0 -and $heps -eq 0)
 CoveragePercent=[double](Metric $timing 'STA coverage\s*:\s*([0-9.]+)%')
 Slice=[int](Metric $area '(?m)^#slice\s+(\d+)');Lut6=[int](Metric $area '(?m)^#lut6\s+(\d+)');FF=[int](Metric $area '(?m)^#reg\s+(\d+)')
 ERAM=[int](Metric $area '(?m)^#eram\s+(\d+)');DSP=[int](Metric $area '(?m)^#dsp\s+(\d+)')
 IoCount=$pins.Count;OriginalConstraintsUnchanged=$constraints.Count;BuildInputsVerified=$manifest.Count;FrozenInputsVerified=$freeze.Count
 SimulationQualification='Parent collector required';BoardProgrammed=$false;GitPushed=$false
}
$report | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $CaseRoot 'td_verified.json') -Encoding UTF8
$report | ConvertTo-Json -Depth 4
if(!$report.TimingQualified){throw 'Rejected timing: preserve artifact, do not deliver'}
