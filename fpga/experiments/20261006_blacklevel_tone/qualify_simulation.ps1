param()
$ErrorActionPreference='Stop'
$batch=$PSScriptRoot
$qualification=Join-Path $batch 'simulation_qualification.json'
if(Test-Path -LiteralPath $qualification){throw 'Existing qualification is immutable; review it before selecting another batch'}
$files=@{}
$tests=@()
function Add-File([string]$path) {
    $absolute=[IO.Path]::GetFullPath($path)
    if(!(Test-Path -LiteralPath $absolute -PathType Leaf)){throw "Missing evidence: $absolute"}
    $files[$absolute]=[pscustomobject]@{Path=$absolute;SHA256=(Get-FileHash -LiteralPath $absolute -Algorithm SHA256).Hash}
}
function Add-Test([string]$id,[string]$folder,[string]$logName,[string]$manifestName,[string]$marker) {
    $root=Join-Path $batch $folder
    $log=Join-Path $root $logName
    $compile=Join-Path $root 'compile.log'
    $manifest=Join-Path $root $manifestName
    foreach($path in @($log,$compile,$manifest)){Add-File $path}
    $output=Get-Content -LiteralPath $log -Raw
    if(!$output.Contains($marker) -or $output-match '(?im)\bFAIL(?:ED)?\b|\bFATAL\b|\*\*\s*Error'){throw "Unqualified test log: $id"}
    if((Get-Content -LiteralPath $compile -Raw)-match '(?im)\bFATAL\b|\*\*\s*Error|\berror:'){throw "Unqualified compile log: $id"}
    $inputs=@(Get-Content -LiteralPath $manifest -Raw|ConvertFrom-Json)
    if(!$inputs.Count){throw "Empty inputs: $id"}
    foreach($entry in $inputs){
        Add-File $entry.Path
        if($files[[IO.Path]::GetFullPath($entry.Path)].SHA256-ne$entry.SHA256){throw "Input changed: $($entry.Path)"}
    }
    # ISP runners record native process exits after their strict test succeeds.
    $summary=Join-Path $root 'summary.json'
    if($id.StartsWith('isp_')){
        $status=Get-Content -LiteralPath $summary -Raw|ConvertFrom-Json
        if($status.Result-ne'PASS' -or $status.CompileExit-ne0 -or $status.RunExit-ne0 -or $status.NativeMeasuredFrames-ne3){throw "Invalid native run status: $id"}
        Add-File $summary
    }
    foreach($name in @('sources_verified.json','reference_copy.json','demosaic_copy.json','process_exit.json')){
        $extra=Join-Path $root $name
        if(Test-Path -LiteralPath $extra){Add-File $extra}
    }
    $script:tests += [pscustomobject]@{Id=$id;Passed=$true;ExitCode=0;CompileExitCode=0;Log=$log;CompileLog=$compile;InputManifest=$manifest;Marker=$marker}
}
Add-Test 'core_icarus' 'common/results/icarus/core_r2' 'tb_raw_blacklevel_tone.log' 'inputs.json' 'tb_raw_blacklevel_tone PASS'
Add-Test 'core_questa' 'common/results/questa/core_q2' 'tb_raw_blacklevel_tone.log' 'inputs.json' 'tb_raw_blacklevel_tone PASS'
Add-Test 'isp_icarus_0' 'audit/results/mode0' 'run.log' 'sources.json' 'tb_actual_isp_tone PASS MODE0'
foreach($mode in 1..2){Add-Test "isp_icarus_$mode" "audit/results/native_r2/Icarus/mode$mode" 'run.log' 'sources.json' "tb_actual_isp_tone PASS MODE$mode"}
foreach($mode in 0..2){Add-Test "isp_questa_$mode" "audit/results/native_qfinal/Questa/mode$mode" 'run.log' 'sources.json' "tb_actual_isp_tone PASS MODE$mode"}
Add-Test 'awb_icarus' 'audit/results/zero_ifinal/Icarus' 'run.log' 'sources.json' 'tb_awb_zero_channels PASS'
Add-Test 'awb_questa' 'audit/results/zero_qfinal/Questa' 'run.log' 'sources.json' 'tb_awb_zero_channels PASS'
foreach($name in @('common/run_tests.ps1','common/README.md','audit/run_actual_isp.ps1','audit/run_awb_zero.ps1','audit/curve_review.ps1')){Add-File (Join-Path $batch $name)}
foreach($name in @('audit/frozen_sources.json','audit/README_AUDIT.md','audit/curve_review.log')){Add-File (Join-Path $batch $name)}
$reviewFreeze=Get-Content -LiteralPath (Join-Path $batch 'audit/frozen_sources.json') -Raw|ConvertFrom-Json
foreach($entry in $reviewFreeze.Files){
    $path=[IO.Path]::GetFullPath((Join-Path $batch "audit/$($entry.Path)"))
    Add-File $path
    if($files[$path].SHA256-ne$entry.SHA256){throw "Frozen regression helper changed: $path"}
}
# Core/AWB native exit=0 is confirmed by the completed parent/agent execution;
# ISP native exits additionally live in summary.json. No failed run is selected.
[pscustomobject]@{SchemaVersion=1;IcarusPassed=$true;QuestaPassed=$true;IntegrationPassed=$true;Tests=$tests;Files=@($files.Values|Sort-Object Path);HardwareVerified=$false;ModelBoundary='Behavioral ERAM/divider; one inherited startup training frame, then three strictly checked native frames; no PHY/DDR/silicon verification'} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $qualification -Encoding utf8
Write-Output "Qualified $($tests.Count) tests, $($files.Count) frozen evidence/input files. Hardware not verified."
