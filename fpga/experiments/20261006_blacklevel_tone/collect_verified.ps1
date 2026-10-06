param([ValidatePattern('^[A-Za-z0-9_-]+$')][string]$BuildTag='blacklevel_20261006_r1',[switch]$ValidateOnly)
$ErrorActionPreference='Stop'
$batch=[IO.Path]::GetFullPath($PSScriptRoot)
$repo=[IO.Path]::GetFullPath((Join-Path $batch '../../..'))
$delivery=Join-Path $repo 'bitstream_archive/test_versions/blacklevel_tone_20261006'
$stage=$delivery+'.stage_'+$BuildTag
$names=@{bypass='06_raw_bypass.bit';black_only='07_blacklevel_only.bit';black_tone='08_blacklevel_shadow_lift.bit'}
$cases=@('bypass','black_only','black_tone')
$copies=[Collections.Generic.List[object]]::new();$destinations=@{}
$protected=[Collections.Generic.List[object]]::new()
function Full([string]$path) {
    if([string]::IsNullOrWhiteSpace($path)){throw 'Empty path'}
    [IO.Path]::GetFullPath($path)
}
function Under([string]$path,[string]$root) {
    (Full $path).StartsWith((Full $root).TrimEnd('\','/')+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)
}
function Within([string]$root,[string]$relative) {
    if([IO.Path]::IsPathRooted($relative)){throw "Expected relative path: $relative"}
    $path=Full (Join-Path $root $relative)
    if(!(Under $path $root)){throw "Escaping path: $relative"};$path
}
function Check-Hash([string]$path,[string]$expected) {
    if($expected-notmatch'^[0-9A-Fa-f]{64}$' -or !(Test-Path -LiteralPath $path -PathType Leaf) -or
       (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash-ne$expected){throw "Hash mismatch or missing file: $path"}
}
function Json([string]$path) {Get-Content -LiteralPath $path -Raw|ConvertFrom-Json}
function Strict-True($value,[string]$label) {if($value-isnot[bool] -or $value-ne$true){throw "Expected JSON true: $label"}}
function Zero-Exit($value,[string]$label) {
    if(($value-isnot[int] -and $value-isnot[long]) -or $value-ne0){throw "Expected integer exit 0: $label"}
}
function Hash-Array($entries,[string]$root,[int]$count=0) {
    $items=@($entries);$seen=@{}
    if(!$items.Count -or ($count -and $items.Count-ne$count)){throw "Unexpected manifest count: $root ($($items.Count))"}
    foreach($entry in $items){
        $path=if($root){Within $root $entry.Path}else{
            if(![IO.Path]::IsPathRooted($entry.Path)){throw 'Manifest paths must be absolute'};Full $entry.Path
        }
        if($seen.ContainsKey($path)){throw "Duplicate manifest path: $path"}
        Check-Hash $path $entry.SHA256;$seen[$path]=$entry.SHA256
    }
    $seen
}
function Add-Copy([string]$source,[string]$relative) {
    $source=Full $source
    if(!(Test-Path -LiteralPath $source -PathType Leaf)){throw "Missing archive input: $source"}
    $target=Within $stage $relative;$hash=(Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
    if($destinations.ContainsKey($target)){
        if($destinations[$target]-ne$hash){throw "Archive destination conflict: $relative"};return
    }
    $destinations[$target]=$hash
    $copies.Add([pscustomobject]@{Source=$source;Relative=$relative;SHA256=$hash})
}
function Metric([string]$text,[string]$pattern) {
    $match=[regex]::Match($text,$pattern)
    if(!$match.Success){throw "Missing metric: $pattern"};$match.Groups[1].Value
}
function Read-Io([string]$path) {
    @([regex]::Matches((Get-Content -LiteralPath $path -Raw),'(?m)^\s*(\S+)\s+(INPUT|OUTPUT|INOUT)\s+(\S+)\s+(\S+)\s+')|ForEach-Object{
        "$($_.Groups[1].Value)|$($_.Groups[2].Value)|$($_.Groups[3].Value)|$($_.Groups[4].Value)"
    }|Sort-Object)
}
if((Test-Path -LiteralPath $delivery) -or (Test-Path -LiteralPath $stage)){throw 'Final or staging directory already exists; never overwrite evidence'}

# Everything below is read-only until every gate has passed.
foreach($file in @('protected_p0_manifest.json','protected_active_manifest.json','protected_parallel_package.json')) {
    $entries=@(Json (Join-Path $batch $file))
    $expectedCount=@{protected_p0_manifest=191;protected_active_manifest=435;protected_parallel_package=133}[[IO.Path]::GetFileNameWithoutExtension($file)]
    $null=Hash-Array $entries '' $expectedCount
    foreach($entry in $entries){$protected.Add($entry)}
    Add-Copy (Join-Path $batch $file) "protection/$file"
}
$oldDelivery=Join-Path $repo 'bitstream_archive/test_versions/config_blacklevel_20261005'
$oldManifest=@(Json (Join-Path $oldDelivery 'package_manifest.json'))
$null=Hash-Array $oldManifest $oldDelivery 189
foreach($entry in $oldManifest){$protected.Add([pscustomobject]@{Path=(Within $oldDelivery $entry.Path);SHA256=$entry.SHA256})}
Add-Copy (Join-Path $oldDelivery 'package_manifest.json') 'protection/config_blacklevel_package_manifest.json'
$previous=Join-Path $repo 'bitstream_archive/test_versions/parallel_brightness_20261005'
foreach($entry in @(Json (Join-Path $previous 'verified_candidates.json'))) {
    Check-Hash (Within $previous $entry.Bit) $entry.SHA256
    $oldRoot=Full (Join-Path $entry.Build '../../../..')
    $oldInputs=@(Json (Join-Path $entry.Build 'source_manifest.json'))
    $null=Hash-Array $oldInputs $oldRoot
    foreach($inputFile in $oldInputs){$protected.Add([pscustomobject]@{Path=(Within $oldRoot $inputFile.Path);SHA256=$inputFile.SHA256})}
}

# Schema 1 freezes source manifests, their inputs, compiler logs and runtime logs.
$qualification=Join-Path $batch 'simulation_qualification.json';$sim=Json $qualification
if(($sim.SchemaVersion-isnot[int] -and $sim.SchemaVersion-isnot[long]) -or $sim.SchemaVersion-ne1){throw 'Qualification SchemaVersion must be integer 1'}
foreach($field in @('IcarusPassed','QuestaPassed','IntegrationPassed')){Strict-True $sim.$field $field}
$fileMap=Hash-Array $sim.Files ''
$expectedIds=@('core_icarus','core_questa','isp_icarus_0','isp_icarus_1','isp_icarus_2','isp_questa_0','isp_questa_1','isp_questa_2')
$seenTests=@{};$errorPattern='(?im)(\bFATAL\b|\bFAIL(?:ED|URE)?\b|\*\*\s+Error\b)'
$commonCore=Join-Path $batch 'common/xt_raw_blacklevel_tone.v'
$coreHash='40928AE7D8BFEFEC6486463070A6F3BE939BE7545A24DE2ABDD84F300139B0F0'
Check-Hash $commonCore $coreHash
foreach($test in @($sim.Tests)) {
    if(!$test.Id -or $seenTests.ContainsKey($test.Id) -or
       ($test.Id-notin$expectedIds -and $test.Id-notin@('awb_icarus','awb_questa'))){throw "Unknown/duplicate test ID: $($test.Id)"}
    $seenTests[$test.Id]=$true;Strict-True $test.Passed $test.Id
    Zero-Exit $test.ExitCode "$($test.Id) runtime";Zero-Exit $test.CompileExitCode "$($test.Id) compile"
    $marker=if($test.Id-like'core_*'){'tb_raw_blacklevel_tone PASS'}elseif($test.Id-like'isp_*'){
        'tb_actual_isp_tone PASS MODE'+$test.Id.Substring($test.Id.Length-1)
    }else{'tb_awb_zero_channels PASS'}
    if($test.Marker-cne$marker){throw "Wrong fixed PASS marker: $($test.Id)"}
    foreach($path in @($test.Log,$test.CompileLog,$test.InputManifest)) {
        if(![IO.Path]::IsPathRooted($path) -or !$fileMap.ContainsKey((Full $path))){throw "Test evidence not frozen in Files: $path"}
    }
    $run=Get-Content -LiteralPath $test.Log -Raw;$compile=Get-Content -LiteralPath $test.CompileLog -Raw
    $passPattern='(?m)^\s*(?:#\s*)?'+[regex]::Escape($marker)+'(?:\s|$)'
    if([regex]::Matches($run,$passPattern).Count-ne1 -or $run-match$errorPattern -or $compile-match$errorPattern){throw "PASS/error gate failed: $($test.Id)"}
    $inputs=Hash-Array @(Json $test.InputManifest) ''
    foreach($path in $inputs.Keys){if(!$fileMap.ContainsKey($path) -or $fileMap[$path]-ne$inputs[$path]){throw "Input absent/mismatched in qualification Files: $path"}}
    if($test.Id-like'core_*') {
        $required=@('common/xt_raw_blacklevel_tone.v','common/tb_raw_blacklevel_tone.v','common/run_tests.ps1','common/README.md')
    } elseif($test.Id-like'isp_*') {
        $case=$cases[[int]$test.Id.Substring($test.Id.Length-1)]
        $required=@("$case/fpga/rtl/app/xt_raw_blacklevel_tone.v","$case/fpga/xt_vision/user_source/hdl_source/isp/isp_top.v",
            "$case/fpga/xt_vision/user_source/hdl_source/isp/demosaic_4x_2_0/mipi_to_raw_converter.v",
            "$case/fpga/xt_vision/user_source/hdl_source/awb.v",'audit/tb_actual_isp_tone.v',
            'audit/models/ph1p_logic_eram_behavior.v','audit/models/divider_math_50.v')
    } else {$required=@('audit/tb_awb_zero_channels.v','audit/models/divider_math_50.v')}
    foreach($rel in $required){if(!$inputs.ContainsKey((Full (Join-Path $batch $rel)))){throw "Required input identity missing: $($test.Id) / $rel"}}
}
foreach($id in $expectedIds){if(!$seenTests.ContainsKey($id)){throw "Required test missing: $id"}}
Add-Copy $qualification 'simulation_qualification.json'
foreach($path in $fileMap.Keys){
    if((Under $path (Join-Path $batch 'common')) -or (Under $path (Join-Path $batch 'audit'))) {
        if([IO.Path]::GetExtension($path)-in@('.v','.ps1','.md','.log','.json')){Add-Copy $path ('evidence/'+[IO.Path]::GetRelativePath($batch,$path))}
    }
}
foreach($rel in @('REPORT.md','README.md','BOARD_TEST_GUIDE.md','common/README.md','common/xt_raw_blacklevel_tone.v','common/tb_raw_blacklevel_tone.v','common/run_tests.ps1',
    'audit/README_AUDIT.md','audit/curve_review.ps1','audit/run_actual_isp.ps1','audit/run_awb_zero.ps1','audit/tb_actual_isp_tone.v','audit/tb_awb_zero_channels.v',
    'audit/models/ph1p_logic_eram_behavior.v','audit/models/divider_math_50.v','audit/curve_review.log','audit/frozen_sources.json','collect_verified.ps1','qualify_simulation.ps1')){Add-Copy (Join-Path $batch $rel) $rel}
Add-Copy (Join-Path $repo 'md/22_config_blacklevel_board_findings.md') '22_config_blacklevel_board_findings.md'
Add-Copy (Join-Path $batch 'bypass/VERIFY_BUILD.ps1') 'sources/bypass/VERIFY_BUILD.ps1'
foreach($name in @('first_compile_failed.log','first_run_failed.log','first_run_failed.sources_verified.json')){
    Add-Copy (Join-Path $batch "audit/results/mode0/$name") "evidence/audit/results/mode0/$name"
}

$p0=Join-Path $repo 'fpga/p0_baseline'
$basePins=Read-Io (Join-Path $p0 'td_project/camera_to_dsi_display_Runs/phy_1/camera_to_dsi_display_phy.area')
if($basePins.Count-ne62){throw 'Unexpected P0 physical IO count'}
$constraints=@('user_source/constraints_source/pin.adc','td_project/camera_to_dsi_display.sdc','user_source/hdl_source/ph1p35_ddr/ddr2/src/adc/ddr2.adc','user_source/hdl_source/ph1p35_ddr/ddr2/src/sdc/ddr2.sdc','user_source/ip_source/w128_d512_fifo/w128_d512_fifo.tcl')
$results=@();$constraintEvidence=@{};$warningEvidence=@{}
foreach($case in $cases) {
    $caseRoot=Join-Path $batch $case;$vision=Join-Path $caseRoot 'fpga/xt_vision'
    $build=Join-Path $vision "td_project/$BuildTag";$phy=Join-Path $build 'phy_1'
    if(!(Test-Path -LiteralPath (Join-Path $phy '.bitgen.end.f') -PathType Leaf)){throw "bitgen incomplete: $case"}
    $manifest=@(Json (Join-Path $build 'source_manifest.json'));$buildMap=Hash-Array $manifest $caseRoot 193
    $null=Hash-Array @(Json (Join-Path $caseRoot 'source_freeze.json')) $caseRoot 194
    foreach($rel in @('fpga/rtl/app/xt_raw_blacklevel_tone.v','fpga/rtl/app/xt_rgb_diagnostic_hdmi.v','fpga/xt_vision/td_project/camera_to_dsi_display.al',
        'fpga/xt_vision/user_source/hdl_source/isp/isp_top.v','fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v')) {
        if(!$buildMap.ContainsKey((Full (Join-Path $caseRoot $rel)))){throw "Build required source missing: $case / $rel"}
        Add-Copy (Join-Path $caseRoot $rel) "sources/$case/$rel"
    }
    Check-Hash (Join-Path $caseRoot 'fpga/rtl/app/xt_raw_blacklevel_tone.v') $coreHash
    $mode=[array]::IndexOf($cases,$case)
    $isp=Get-Content -LiteralPath (Join-Path $vision 'user_source/hdl_source/isp/isp_top.v') -Raw
    if($isp-notmatch("xt_raw_blacklevel_tone\s*#\s*\(\s*\.MODE\($mode\),\s*\.BLACK_LEVEL\(10'd64\)")){throw "Wrong RAW mode/black level: $case"}
    $formal=Json (Join-Path $build 'formal_project_hash.json')
    if((Full $formal.Path)-ne(Full (Join-Path $vision 'td_project/camera_to_dsi_display.al')) -or $formal.Algorithm-ne'SHA256'){throw "Wrong formal project identity: $case"}
    Check-Hash $formal.Path $formal.Hash
    $areaPath=Join-Path $phy 'camera_to_dsi_display_phy.area';$area=Get-Content -LiteralPath $areaPath -Raw
    $timing=Get-Content -LiteralPath (Join-Path $phy 'final_timing.rpt') -Raw
    if($timing-notmatch'Confidence\s+: Routed' -or $timing-notmatch'Device\s+: PH1P35MDG324' -or $timing-notmatch'Top Model\s+: design_top_wrapper' -or
       $timing-notmatch'Check Corner\s+: Both \(Slow and Fast\)'){throw "Wrong timing identity/corners: $case"}
    $setup=[double](Metric $timing 'SWNS:\s+(-?[0-9.]+)ns');$hold=[double](Metric $timing 'HWNS:\s+(-?[0-9.]+)ns')
    $stns=[double](Metric $timing 'STNS:\s+(-?[0-9.]+)ns');$htns=[double](Metric $timing 'HTNS:\s+(-?[0-9.]+)ns')
    $qor=Get-Content -LiteralPath (Join-Path $phy 'route.qor') -Raw
    $sv=[int](Metric $qor 'Num of violated S-EP\s+\|\s+(\d+)');$hv=[int](Metric $qor 'Num of violated H-EP\s+\|\s+(\d+)')
    $coverage=[double](Metric $timing 'STA coverage\s+:\s+([0-9.]+)%')
    if($setup-le0 -or $hold-le0 -or $stns-ne0 -or $htns-ne0 -or $sv-ne0 -or $hv-ne0 -or $coverage-lt95 -or $coverage-gt100){throw "Timing not qualified: $case"}
    $pins=Read-Io $areaPath
    if($pins.Count-ne62 -or @(Compare-Object $basePins $pins).Count-ne0){throw "Physical IO changed: $case"}
    $ce=@()
    foreach($rel in $constraints){
        $hash=(Get-FileHash -LiteralPath (Join-Path $p0 $rel) -Algorithm SHA256).Hash;Check-Hash (Join-Path $vision $rel) $hash
        $ce+=[pscustomobject]@{Path=$rel;SHA256=$hash};Add-Copy (Join-Path $vision $rel) "validation/$case/constraints/$rel"
    }
    $constraintEvidence[$case]=$ce;$bit=Join-Path $phy 'camera_to_dsi_display.bit'
    if(!(Test-Path -LiteralPath $bit -PathType Leaf) -or (Get-Item -LiteralPath $bit).Length-ne1789539){throw "Unexpected/missing bit length: $case"}
    $hash=(Get-FileHash -LiteralPath $bit -Algorithm SHA256).Hash;Add-Copy $bit $names[$case]
    foreach($rel in @('INTEGRATION.md','source_freeze.json','td_verified.json')){Add-Copy (Join-Path $caseRoot $rel) "sources/$case/$rel"}
    foreach($rel in @('source_manifest.json','formal_project_hash.json','phy_1/final_timing.rpt','phy_1/route.qor','phy_1/camera_to_dsi_display_phy.area','phy_1/camera_to_dsi_display_chk.timing','phy_1/console.log','syn_1/console.log')){Add-Copy (Join-Path $build $rel) "validation/$case/$rel"}
    $synLogs=@(Get-ChildItem -LiteralPath (Join-Path $build 'syn_1') -Filter 'td_*.log' -File)
    if(!$synLogs.Count){throw "Missing synthesis TD log: $case"}
    $newWarnings=@()
    foreach($log in $synLogs){
        Add-Copy $log.FullName "validation/$case/syn_1/$($log.Name)";$text=Get-Content -LiteralPath $log.FullName -Raw
        if($text-match'(?m)^\s*[A-Z]+-\d+\s+ERROR:'){throw "Synthesis error: $case"}
        $newWarnings+=@($text-split'\r?\n'|Where-Object{$_-match'PRJ-5611 WARNING'})
    }
    $warningEvidence[$case]=[pscustomobject]@{KnownNewWarning='PRJ-5611: RAW and HDMI independent Verilog modules both CompileOrder=51; frozen build unchanged';Occurrences=@($newWarnings);ZeroWarningsClaimed=$false}
    $results+=[pscustomobject]@{Case=$case;Mode=$mode;Bit=$names[$case];SHA256=$hash;Bytes=(Get-Item -LiteralPath $bit).Length;SetupNs=$setup;HoldNs=$hold;SetupTnsNs=$stns;HoldTnsNs=$htns;SetupViolations=$sv;HoldViolations=$hv;CoveragePercent=$coverage;StaScope='Routed both corners, coverage >=95%; not 100% endpoint signoff or silicon validation';Slices=[int](Metric $area '(?m)^#slice\s+(\d+)');LUT6=[int](Metric $area '(?m)^#lut6\s+(\d+)');FF=[int](Metric $area '(?m)^#reg\s+(\d+)');ERAM=[int](Metric $area '(?m)^#eram\s+(\d+)');DSP=[int](Metric $area '(?m)^#dsp\s+(\d+)');IoRecords=$pins.Count;FrozenInputs=$manifest.Count;ConstraintsUnchanged=5;SourceProject=$formal.Path;Build=$build;BoardProgrammed=$false}
}
if($ValidateOnly){$results|Format-Table Case,SetupNs,HoldNs,CoveragePercent,IoRecords;Write-Output 'All gates passed; no staging or final directory created.';return}

# Any copy failure leaves stage as evidence; no automatic deletion or overwrite.
New-Item -ItemType Directory -Path $stage|Out-Null
foreach($copy in $copies){
    Check-Hash $copy.Source $copy.SHA256;$out=Within $stage $copy.Relative
    New-Item -ItemType Directory -Path (Split-Path $out -Parent) -Force|Out-Null
    Copy-Item -LiteralPath $copy.Source -Destination $out;Check-Hash $out $copy.SHA256
}
foreach($result in $results){
    $val=Join-Path $stage "validation/$($result.Case)"
    Read-Io (Join-Path $result.Build 'phy_1/camera_to_dsi_display_phy.area')|Set-Content -LiteralPath (Join-Path $val 'io_mapping.txt') -Encoding utf8
    $constraintEvidence[$result.Case]|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $val 'constraint_hashes.json') -Encoding utf8
    $warningEvidence[$result.Case]|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $val 'warning_review.json') -Encoding utf8
}
$results|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $stage 'verified_candidates.json') -Encoding utf8
$package=@(Get-ChildItem -LiteralPath $stage -Recurse -File|Sort-Object FullName|ForEach-Object{
    [pscustomobject]@{Path=[IO.Path]::GetRelativePath($stage,$_.FullName);Bytes=$_.Length;SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}
})
$package|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $stage 'package_manifest.json') -Encoding utf8
$null=Hash-Array $package $stage
foreach($entry in $protected){Check-Hash $entry.Path $entry.SHA256}
if(Test-Path -LiteralPath $delivery){throw 'Final appeared during collection; leave stage untouched'}
# Same-volume directory rename publishes the completed package, not partial files.
Move-Item -LiteralPath $stage -Destination $delivery
$results|Format-Table Case,SetupNs,HoldNs,CoveragePercent,IoRecords
Write-Output "Three qualified bit copies published at $delivery. No hardware programming."
