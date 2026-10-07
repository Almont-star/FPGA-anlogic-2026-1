param(
 [Parameter(Mandatory=$true)][string]$CaseRoot,
 [Parameter(Mandatory=$true)][string]$CorePath,
 [Parameter(Mandatory=$true)][string]$BaselinePath,
 [string]$TestPath=(Join-Path $PSScriptRoot 'tb_chroma_gate.v'),
 [ValidateSet(0,1)][int]$Robust=0,
 [ValidateSet('Unit','Native')][string]$Kind='Unit',
 [Parameter(Mandatory=$true)][string]$RunTag,
 [switch]$Equivalence,
 [switch]$AllModes,
 [string]$OldCorePath=(Join-Path $PSScriptRoot '../../20261007_chroma_denoise/chroma_mid2/fpga/rtl/app/xt_chroma_denoise_hdmi.v'),
 [switch]$CompileOnly
)
$ErrorActionPreference='Stop'
if($RunTag -notmatch '^[A-Za-z0-9_-]+$'){throw 'Invalid run tag'}
$out=Join-Path $CaseRoot ("${RunTag}_Icarus_${Kind}_g${Robust}")
if(Test-Path -LiteralPath $out){throw "Refusing overwrite: $out"}
New-Item -ItemType Directory -Path $out -Force | Out-Null
$paths=@($CorePath,$BaselinePath,$TestPath,$PSCommandPath)
$snapshot=Join-Path $PSScriptRoot 'xt_chroma_old14_hdmi.v'
if($AllModes){
 $board16=Join-Path $PSScriptRoot 'xt_chroma_board16_hdmi.v'
 $boardSource=Join-Path $PSScriptRoot '../../../..//bitstream_archive/test_versions/chroma_gate_20261007/sources/trim16/fpga/rtl/app/xt_chroma_denoise_hdmi.v'
 if(((Get-Content -LiteralPath $board16 -Raw)-replace 'module xt_chroma_board16_hdmi #\(', 'module xt_chroma_denoise_hdmi #(').TrimEnd()-cne(Get-Content -LiteralPath $boardSource -Raw).TrimEnd()){throw 'Approved16 snapshot differs beyond module name'}
 $paths+=@($board16,$boardSource)
}
if($Equivalence){
 if($Robust-ne0){throw 'Equivalence applies only to diag15 ROBUST0'}
 $original=Get-Content -LiteralPath $OldCorePath -Raw
 $copy=Get-Content -LiteralPath $snapshot -Raw
 if(($copy -replace 'module xt_chroma_old14_hdmi #\(', 'module xt_chroma_denoise_hdmi #(').TrimEnd() -cne $original.TrimEnd()){throw 'Old14 snapshot differs beyond module name'}
 $paths+=@($OldCorePath,$snapshot)
}
$inputs=@($paths|ForEach-Object{[ordered]@{Path=(Resolve-Path -LiteralPath $_).Path;SHA256=(Get-FileHash -LiteralPath $_).Hash}})
$inputs|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $out 'inputs.json') -Encoding utf8
$native=[int]($Kind -eq 'Native')
$summary=[ordered]@{Result='RUNNING';Robust=$Robust;Kind=$Kind;AllModes=[bool]$AllModes;Simulator='Icarus';RunTag=$RunTag;Equivalence=[bool]$Equivalence;CompileExit=$null;RunExit=$null;InputCount=$inputs.Count;Started=(Get-Date).ToString('o');Marker="CHROMA_GATE_PASS ROBUST=$Robust NATIVE=$native "}
$summary|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $out 'summary.json') -Encoding utf8
try {
 $exe=Join-Path $out 'test.vvp'
 $iverilogArgs=@('-g2012','-s','tb_chroma_gate',"-DROBUST=$Robust","-DNATIVE=$native",'-o',$exe)
 if($Equivalence){$iverilogArgs+='-DEQUIV'}
 if($AllModes){$iverilogArgs+='-DALL_MODES_TEST=1'}
 $iverilogArgs+=@($CorePath,$BaselinePath,$TestPath)
 if($Equivalence){$iverilogArgs+=$snapshot}
 if($AllModes){$iverilogArgs+=$board16}
 & C:/iverilog/bin/iverilog.exe @iverilogArgs *> (Join-Path $out 'compile.log')
 $summary.CompileExit=$LASTEXITCODE;if($LASTEXITCODE-ne0){throw 'Compilation failed'}
 if($CompileOnly){$summary.Result='COMPILE_ONLY'}else {
  & C:/iverilog/bin/vvp.exe $exe *> (Join-Path $out 'run.log')
  $summary.RunExit=$LASTEXITCODE
  $log=Get-Content -LiteralPath (Join-Path $out 'run.log') -Raw
  if($LASTEXITCODE-ne0-or$log-notmatch[regex]::Escape($summary.Marker)-or$log-match '(?im)\bFATAL\b|^\s*FAIL'){throw 'Run failed or PASS marker absent'}
  if($Equivalence-and$log-notmatch "CHROMA_OLD14_EQUIVALENCE_PASS ROBUST=0 NATIVE=$native "){throw 'Old14 equivalence marker absent'}
  if($AllModes-and$log-notmatch 'CHROMA_ALL_MODES_PASS'){throw 'All-modes coverage marker absent'}
  foreach($i in $inputs){if((Get-FileHash -LiteralPath $i.Path).Hash-ne$i.SHA256){throw "Input changed during run: $($i.Path)"}}
  $summary.Result='PASS'
 }
}catch{$summary.Result='FAIL';$summary.Error=$_.Exception.Message;throw}finally{
 $summary.Ended=(Get-Date).ToString('o');$summary|ConvertTo-Json -Depth 5|Set-Content -LiteralPath (Join-Path $out 'summary.json') -Encoding utf8
 $summary|ConvertTo-Json -Depth 5 -Compress
}
