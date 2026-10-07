param([switch]$Promote)
$ErrorActionPreference='Stop'
$repo=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../..'))
$case=Join-Path $PSScriptRoot 'optimized17'
$build=Join-Path $case 'fpga/xt_vision/td_project/chroma_optimized17_r1'
$release=Join-Path $repo 'bitstream_archive/releases/optimized_20261007'
function ReadJson($path){Get-Content -LiteralPath $path -Raw|ConvertFrom-Json}
function HashCheck($path,$sha){if((Get-FileHash -LiteralPath $path).Hash-ne$sha){throw "Changed input: $path"}}
function CopyChecked($from,$to){
 New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($to)) -Force|Out-Null
 Copy-Item -LiteralPath $from -Destination $to
 HashCheck $to (Get-FileHash -LiteralPath $from).Hash
}
$evidence=[Collections.Generic.List[string]]::new()
function Evidence($path){$evidence.Add((Resolve-Path -LiteralPath $path).Path)}
function Pass($path){
 $report=ReadJson $path
 if($report.Result-ne'PASS'){throw "Unqualified evidence: $path"}
 Evidence $path
 $report
}
function Run($dir,$marker){
 $report=Pass (Join-Path $dir 'summary.json')
 if($null-ne$report.CompileExit-and$report.CompileExit-ne0){throw 'Compile failed'}
 if($null-ne$report.RunExit-and$report.RunExit-ne0){throw 'Run failed'}
 $inputs=Join-Path $dir 'inputs.json'
 foreach($input in ReadJson $inputs){HashCheck $input.Path $input.SHA256}
 Evidence $inputs
 if($marker){
  $log=Join-Path $dir 'run.log';$text=Get-Content -LiteralPath $log -Raw
  if($text-notmatch[regex]::Escape($marker)-or$text-match'(?im)\bFATAL\b|^\s*(#\s*)?FAIL|\*\* (Error|Fatal)'){throw 'Simulation marker/error gate failed'}
  Evidence $log
 }
 foreach($name in @('compile.log','console.log')){if(Test-Path -LiteralPath (Join-Path $dir $name)){Evidence (Join-Path $dir $name)}}
 $report
}
# Old bits and the user's existing document edits are immutable throughout.
foreach($input in ReadJson (Join-Path $PSScriptRoot 'protected.json')){HashCheck $input.Path $input.SHA256}
$sourceManifest=@(ReadJson (Join-Path $build 'source_manifest.json'))
if($sourceManifest.Count-ne219){throw 'Unexpected implementation input count'}
foreach($input in $sourceManifest){HashCheck (Join-Path $case $input.Path) $input.SHA256}
foreach($stage in @('icarus','questa','td')){
 $result=Run (Join-Path $case "audit/main_${stage}_r1") $null
 if($stage-eq'icarus'-and$result.TestCount-ne27){throw 'Incomplete Icarus regression'}
 if($stage-eq'questa'-and$result.TestCount-ne20){throw 'Incomplete Questa regression'}
}
foreach($sim in @('Icarus','Questa')){foreach($kind in @('Unit','Native')){
 $dir=Join-Path $PSScriptRoot "verify/results/all_r3_${sim}_${kind}_g1"
 $run=Run $dir 'CHROMA_GATE_PASS ROBUST=1'
 if(!$run.AllModes-or$run.InputCount-ne6){throw 'Missing frozen all-mode/approved16 reference run'}
 $text=Get-Content -LiteralPath (Join-Path $dir 'run.log') -Raw
 $combinations=if($kind-eq'Unit'){24}else{2}
 if($text-notmatch("CHROMA_ALL_MODES_PASS NATIVE="+[int]($kind-eq'Native')+" combinations=$combinations")){throw 'All-mode coverage marker absent'}
}}
# Retain superseded/misconfigured trial records as history, never as PASS gates.
foreach($dir in Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'verify/results') -Directory|Where-Object{$_.Name-match'^all_r[12]_'} ){
 foreach($name in @('summary.json','inputs.json','compile.log','run.log')){
  if(Test-Path -LiteralPath (Join-Path $dir.FullName $name)){Evidence (Join-Path $dir.FullName $name)}
 }
}
foreach($item in @(@('wrapper','tb_wrapper_chroma_reset_probe PASS'),@('edges','CHROMA_RESET_EDGES_PASS'),@('hud','CHROMA_STATS_HUD_PASS'),@('stats','WRAPPER_CHROMA_STATS_PASS'))){
 $null=Run (Join-Path $PSScriptRoot "integration/results/optimized17/$($item[0])_r1") $item[1]
}
$timing=Pass (Join-Path $case 'audit/td_verified_r1.json')
$warnings=Pass (Join-Path $case 'audit/warnings_review_r1.json')
if(!$warnings.WarningMultisetExactlyMatchesBaseline-or$warnings.WarningCount-ne136){throw 'New/unreviewed warnings'}
foreach($name in @('ram_verified_optimized17_r1.json','reset_mapping_optimized17_r1.json')){
 $report=Pass (Join-Path $PSScriptRoot "review/$name")
 foreach($input in $report.Inputs){HashCheck $input.Path $input.SHA256}
}
Evidence (Join-Path $PSScriptRoot 'review/mapped_optimized17_r1.v')
Evidence (Join-Path $PSScriptRoot 'review/export_gate_r1.log')
Evidence (Join-Path $PSScriptRoot 'review/export_reset_timing_r1.log')
foreach($input in $warnings.Inputs){HashCheck $input.Path $input.SHA256}
HashCheck $timing.BitPath $timing.SHA256
foreach($relative in @('source_manifest.json','formal_project_hash.json','base_commit.txt','syn_1/console.log','phy_1/console.log','phy_1/final_timing.rpt','phy_1/route.qor','phy_1/camera_to_dsi_display_phy.area','phy_1/camera_to_dsi_display_chk.timing','phy_1/camera_to_dsi_display_exception.timing')){Evidence (Join-Path $build $relative)}
foreach($input in ReadJson (Join-Path $PSScriptRoot 'formal_before.json')){
 HashCheck $input.Path $input.SHA256
 HashCheck (Join-Path $PSScriptRoot "rollback/$($input.Relative)") $input.SHA256
}
if(Test-Path -LiteralPath $release){throw 'Refusing release overwrite'}
New-Item -ItemType Directory -Path $release|Out-Null
CopyChecked (Join-Path $PSScriptRoot 'release.gitattributes') (Join-Path $release '.gitattributes')
CopyChecked $timing.BitPath (Join-Path $release '17_all_modes_optimized.bit')
CopyChecked (Join-Path $repo 'bitstream_archive/test_versions/chroma_gate_20261007/16_chroma_trimmed_gate.bit') (Join-Path $release 'reference/16_chroma_trimmed_gate.bit')
CopyChecked (Join-Path $repo 'bitstream_archive/test_versions/chroma_gate_20261007/sources/trim16/fpga/rtl/app/xt_chroma_denoise_hdmi.v') (Join-Path $release 'reference/16_xt_chroma_denoise_hdmi.v')
CopyChecked (Join-Path $repo 'fpga/experiments/20261006_full_feature_clarity/fpga/rtl/app/xt_detail_enhance_hdmi.v') (Join-Path $release 'reference/09_xt_detail_enhance_hdmi.v')
$promoted=[Collections.Generic.List[string]]::new()
foreach($input in $sourceManifest){
 CopyChecked (Join-Path $case $input.Path) (Join-Path $release "source/$($input.Path)")
 $promoted.Add($input.Path.Replace('\','/'))
}
$helperRoots=@('fpga/sim','fpga/scripts')
foreach($root in $helperRoots){foreach($file in Get-ChildItem -LiteralPath (Join-Path $case $root) -File){
 if($file.Extension-in@('.v','.vh','.ps1','.tcl','.do')){
  $relative=[IO.Path]::GetRelativePath($case,$file.FullName).Replace('\','/')
  CopyChecked $file.FullName (Join-Path $release "source/$relative")
  if(!$promoted.Contains($relative)){$promoted.Add($relative)}
 }
}}
foreach($root in @('verify','integration','review','audit')){foreach($file in Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot $root) -File){
 if($file.Extension-in@('.v','.ps1','.tcl','.md')){Evidence $file.FullName}
}}
foreach($name in @('run_checks.ps1','run_questa_app.ps1','check_td.ps1','finish.ps1','REPORT.md','BOARD_CHECK.md','REPRODUCE.md')){Evidence (Join-Path $PSScriptRoot $name)}
foreach($path in $evidence|Sort-Object -Unique){
 $relative=[IO.Path]::GetRelativePath($PSScriptRoot,$path)
 CopyChecked $path (Join-Path $release "evidence/$relative")
}
CopyChecked (Join-Path $PSScriptRoot 'REPORT.md') (Join-Path $release 'REPORT.md')
CopyChecked (Join-Path $PSScriptRoot 'BOARD_CHECK.md') (Join-Path $release 'BOARD_CHECK.md')
CopyChecked (Join-Path $PSScriptRoot 'REPRODUCE.md') (Join-Path $release 'REPRODUCE.md')
[ordered]@{Status='QUALIFIED';Version=17;BasedOnBoardAccepted=16;Bit='17_all_modes_optimized.bit';SHA256=$timing.SHA256;SetupNs=$timing.SetupNs;HoldNs=$timing.HoldNs;CoveragePercent=$timing.CoveragePercent;Warnings=136;ImplementationInputs=219;IcarusAppTests=27;QuestaAppTests=20;AllModeCombinations=24;NativeFramesPerSimulator=2;Approved16PixelReference=$true;BoardVerified17=$false;Scope='RTL and routed partial timing qualification, not all CDC/electrical signoff';Created=(Get-Date).ToString('o')}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $release 'release.json')
@($promoted)|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $PSScriptRoot 'promotion_paths.json')
if($Promote){
 foreach($relative in $promoted){CopyChecked (Join-Path $case $relative) (Join-Path $repo $relative)}
 foreach($input in $sourceManifest){HashCheck (Join-Path $repo $input.Path) $input.SHA256}
 foreach($input in ReadJson (Join-Path $PSScriptRoot 'protected.json')){HashCheck $input.Path $input.SHA256}
 [ordered]@{Result='PASS';Files=$promoted.Count;SourceManifest=$sourceManifest;PreservedRollback='rollback';UserDirtyDocumentsUnchanged=$true;Time=(Get-Date).ToString('o')}|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $release 'promotion.json')
}
$manifest=@(Get-ChildItem -LiteralPath $release -Recurse -File|Sort-Object FullName|ForEach-Object{[ordered]@{Path=[IO.Path]::GetRelativePath($release,$_.FullName).Replace('\','/');Bytes=$_.Length;SHA256=(Get-FileHash -LiteralPath $_.FullName).Hash}})
$manifest|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $release 'package_manifest.json')
foreach($entry in $manifest){HashCheck (Join-Path $release $entry.Path) $entry.SHA256}
Write-Output "OPTIMIZED17_RELEASE_PASS files=$($manifest.Count) promoted=$Promote bitSHA=$($timing.SHA256)"
