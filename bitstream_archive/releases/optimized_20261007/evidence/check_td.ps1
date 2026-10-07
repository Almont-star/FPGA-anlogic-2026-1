param([ValidateSet('optimized17')][string]$Candidate,
 [ValidatePattern('^[A-Za-z0-9_-]+$')][string]$RunTag='r1')
$ErrorActionPreference='Stop'
$case=Join-Path $PSScriptRoot $Candidate
$baseline=Join-Path $PSScriptRoot '../20261006_full_feature_clarity'
$build=Join-Path $case "fpga/xt_vision/td_project/chroma_${Candidate}_$RunTag"
$phy=Join-Path $build 'phy_1'
function Metric($s,$pattern) {
 $m=[regex]::Match($s,$pattern);if(!$m.Success){throw "Missing metric: $pattern"};$m.Groups[1].Value
}
function HashCheck($p,$hash) {if((Get-FileHash -LiteralPath $p).Hash-ne$hash){throw "Hash mismatch: $p"}}
function Pins($p) { @([regex]::Matches((Get-Content -LiteralPath $p -Raw),'(?m)^\s*(\S+)\s+(INPUT|OUTPUT|INOUT)\s+(\S+)\s+(\S+)\s+') |
 ForEach-Object {"$($_.Groups[1].Value)|$($_.Groups[2].Value)|$($_.Groups[3].Value)|$($_.Groups[4].Value)"} | Sort-Object) }
foreach($relative in @('syn_1/.opt_gate.end.f','phy_1/.opt_route.end.f','phy_1/.bitgen.end.f')) {
 if(!(Test-Path -LiteralPath (Join-Path $build $relative))){throw "Incomplete TD: $relative"}
}
$inputs=@(Get-Content -LiteralPath (Join-Path $build 'source_manifest.json') -Raw | ConvertFrom-Json)
foreach($i in $inputs){HashCheck (Join-Path $case $i.Path) $i.SHA256}
$formal=Get-Content -LiteralPath (Join-Path $build 'formal_project_hash.json') -Raw | ConvertFrom-Json
HashCheck $formal.Path $formal.Hash
$timing=Get-Content -LiteralPath (Join-Path $phy 'final_timing.rpt') -Raw
if($timing-notmatch'Confidence\s+: Routed' -or $timing-notmatch'Device\s+: PH1P35MDG324' -or
 $timing-notmatch'Check Corner\s+: Both \(Slow and Fast\)'){throw 'Wrong timing identity'}
$setup=[double](Metric $timing 'SWNS:\s+(-?[0-9.]+)ns')
$hold=[double](Metric $timing 'HWNS:\s+(-?[0-9.]+)ns')
$stns=[double](Metric $timing 'STNS:\s+(-?[0-9.]+)ns')
$htns=[double](Metric $timing 'HTNS:\s+(-?[0-9.]+)ns')
$coverage=[double](Metric $timing 'STA coverage\s+:\s+([0-9.]+)%')
$qor=Get-Content -LiteralPath (Join-Path $phy 'route.qor') -Raw
$sv=[int](Metric $qor 'Num of violated S-EP\s+\|\s+(\d+)')
$hv=[int](Metric $qor 'Num of violated H-EP\s+\|\s+(\d+)')
if($setup-le0 -or $hold-le0 -or $stns-ne0 -or $htns-ne0 -or $sv-ne0 -or $hv-ne0 -or $coverage-lt95){throw 'Routed timing gate failed'}
$area=Join-Path $phy 'camera_to_dsi_display_phy.area'
$pins=Pins $area
$oldPins=Get-Content -LiteralPath (Join-Path $baseline 'audit/latest_io_mapping.txt')
if($pins.Count-ne73 -or @(Compare-Object $oldPins $pins).Count-ne0){throw 'Physical IO changed'}
$constraints=@('fpga/xt_vision/user_source/constraints_source/pin.adc','fpga/xt_vision/td_project/camera_to_dsi_display.sdc',
 'fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src/adc/ddr2.adc',
 'fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src/sdc/ddr2.sdc',
 'fpga/xt_vision/user_source/ip_source/w128_d512_fifo/w128_d512_fifo.tcl')
foreach($relative in $constraints){HashCheck (Join-Path $case $relative) (Get-FileHash -LiteralPath (Join-Path $baseline $relative)).Hash}
HashCheck (Join-Path $case 'fpga/rtl/app/xt_raw_blacklevel_tone.v') '40928AE7D8BFEFEC6486463070A6F3BE939BE7545A24DE2ABDD84F300139B0F0'
$warnings=@(foreach($run in @('syn_1','phy_1')) {
 $log=Get-Content -LiteralPath (Join-Path $build "$run/console.log") -Raw
 if($log-match'(?im)\b(?:ERROR|FATAL)\s*:|^\s*(?:ERROR|FATAL)\b'){throw "TD error: $run"}
 [regex]::Matches($log,'(?m)^[^\r\n]*(?:CRITICAL-WARNING|WARNING|Warning):[^\r\n]*') | ForEach-Object {
  [pscustomobject]@{Run=$run;Text=$_.Value}
 }
})
$bit=Join-Path $phy 'camera_to_dsi_display.bit'
if((Get-Item -LiteralPath $bit).Length-ne1789539){throw 'Unexpected bit size'}
$report=[pscustomobject]@{Result='PASS';Candidate=$Candidate;BuildTag="chroma_${Candidate}_$RunTag";
 BitPath=$bit;SHA256=(Get-FileHash -LiteralPath $bit).Hash;Bytes=(Get-Item -LiteralPath $bit).Length;
 SetupNs=$setup;HoldNs=$hold;SetupTnsNs=$stns;HoldTnsNs=$htns;SetupViolations=$sv;HoldViolations=$hv;
 CoveragePercent=$coverage;StaScope='Both routed corners; partial STA coverage, not full signoff';
 FrozenInputs=$inputs.Count;IoRecords=$pins.Count;ConstraintsUnchanged=$constraints.Count;Warnings=$warnings;
 BoardProgrammed=$false;CheckedUtc=[DateTime]::UtcNow.ToString('o')}
$report | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $case "audit/td_verified_$RunTag.json")
$report | Select-Object Result,Candidate,SHA256,SetupNs,HoldNs,CoveragePercent,FrozenInputs | Format-List
