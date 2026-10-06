param(
 [string]$RunTag='zero_final',
 [ValidateSet('Icarus','Questa')][string]$Simulator='Icarus',
 [string]$QuestaBin='C:\intelFPGA_lite\24.1std\questa_fse\win64'
)
$ErrorActionPreference='Stop'
if($RunTag-notmatch '^[A-Za-z0-9_-]+$'){throw 'Invalid RunTag'}
$batch=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$hdl=Join-Path $batch 'black_tone\fpga\xt_vision\user_source\hdl_source'
$ip=Join-Path $batch 'black_tone\fpga\xt_vision\user_source\ip_source'
$out=Join-Path $PSScriptRoot "results\$RunTag\$Simulator"
if(Test-Path -LiteralPath $out){throw 'Evidence exists'}
New-Item -ItemType Directory -Force -Path $out | Out-Null
$sources=@((Join-Path $hdl 'awb.v'),(Join-Path $hdl 'signal_delay.v'),
 (Join-Path $ip 'blk_mem_gen_awb_delay_signal\blk_mem_gen_awb_delay_signal.v'),
 (Join-Path $ip 'blk_mem_gen_awb_delay_signal\ram_f84573da5ab5.v'),
 (Join-Path $PSScriptRoot 'models\ph1p_logic_eram_behavior.v'),
 (Join-Path $PSScriptRoot 'models\divider_math_50.v'),
 (Join-Path $PSScriptRoot 'tb_awb_zero_channels.v'))
$hash=@($sources|ForEach-Object{[PSCustomObject]@{Path=$_;SHA256=(Get-FileHash -LiteralPath $_).Hash}})
$hash|ConvertTo-Json -Depth 3|Set-Content -LiteralPath (Join-Path $out 'sources.json')
if($Simulator-eq 'Icarus'){
 $exe=Join-Path $out 'zero.vvp'
 $log=& 'C:\iverilog\bin\iverilog.exe' -g2012 -Wall -Wno-timescale -s tb_awb_zero_channels -o $exe @sources 2>&1
 $log|Set-Content -LiteralPath (Join-Path $out 'compile.log')
 if($LASTEXITCODE-ne 0){$log|Write-Output;throw 'Compile failed'}
 $log=& 'C:\iverilog\bin\vvp.exe' $exe 2>&1
 $code=$LASTEXITCODE
}else{
 Push-Location $out
 try{
  & (Join-Path $QuestaBin 'vlib.exe') work
  if($LASTEXITCODE-ne 0){throw 'vlib failed'}
  $log=& (Join-Path $QuestaBin 'vlog.exe') -sv -work work @sources 2>&1
  $code=$LASTEXITCODE
  $log|Set-Content -LiteralPath 'compile.log'
  if($code-ne 0){$log|Write-Output;throw 'Compile failed'}
  $log=& (Join-Path $QuestaBin 'vsim.exe') -c -do 'run -all; quit -f' work.tb_awb_zero_channels 2>&1
  $code=$LASTEXITCODE
 }finally{Pop-Location}
}
$log|Set-Content -LiteralPath (Join-Path $out 'run.log');$log|Write-Output
foreach($item in $hash){if((Get-FileHash -LiteralPath $item.Path).Hash-ne $item.SHA256){throw 'Source changed'}}
if($code-ne 0 -or -not($log|Select-String 'tb_awb_zero_channels PASS')){throw 'Simulation failed'}
[PSCustomObject]@{Simulator=$Simulator;Result='PASS';Pixels=15360;BlackPixels=5120;ModelBoundary='PH1P_LOGIC_ERAM and divider behavioral models'}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $out 'summary.json')
