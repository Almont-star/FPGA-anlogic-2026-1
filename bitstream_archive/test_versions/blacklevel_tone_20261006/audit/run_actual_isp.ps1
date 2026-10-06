param(
 [ValidateRange(0,2)][int]$Mode=0,
 [ValidateSet('Icarus','Questa')][string]$Simulator='Icarus',
 [ValidatePattern('^[A-Za-z0-9_-]+$')][string]$RunTag='native_final',
 [string]$QuestaBin='C:\intelFPGA_lite\24.1std\questa_fse\win64',
 [switch]$CompileOnly
)
$ErrorActionPreference='Stop'
$batch=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$reference=[IO.Path]::GetFullPath((Join-Path $batch '..\20261005_brightness_parallel\control4x'))
$caseName=@('bypass','black_only','black_tone')[$Mode]
$hdl=Join-Path $batch "$caseName\fpga\xt_vision\user_source\hdl_source"
$ip=Join-Path $batch "$caseName\fpga\xt_vision\user_source\ip_source"
$app=Join-Path $batch "$caseName\fpga\rtl\app"
$models=Join-Path $PSScriptRoot 'models'
$result=Join-Path $PSScriptRoot "results\$RunTag\$Simulator\mode$Mode"
if(Test-Path -LiteralPath (Join-Path $result 'sources.json')){throw "Existing evidence folder: choose another RunTag ($result)"}
New-Item -ItemType Directory -Force -Path $result | Out-Null
# Mechanical module-name change only, in a generated simulation copy; the
# reference ISP remains the untouched control4x design without the new core.
$original=Join-Path $reference 'fpga\xt_vision\user_source\hdl_source\isp\isp_top.v'
$referenceCopy=Join-Path $result 'isp_top_reference.v'
$text=[IO.File]::ReadAllText($original)
[IO.File]::WriteAllText($referenceCopy,($text -replace 'module isp_top\s*\(','module isp_top_reference ('),[Text.UTF8Encoding]::new($false))
$dem=Join-Path $hdl 'isp\demosaic_4x_2_0'
$demOriginal=Join-Path $dem 'demosaic.v'
$demCopy=Join-Path $result 'demosaic_comment_normalized.v'
$demText=[IO.File]::ReadAllText($demOriginal)
# Two inherited stray comment openers are rejected by Icarus. Normalize
# only those annotation prefixes in this simulation copy, not production.
[IO.File]::WriteAllText($demCopy,($demText.Replace('/*//input','//input').Replace('/*//output','//output')),[Text.UTF8Encoding]::new($false))
$sources=@(
 (Join-Path $hdl 'isp\isp_top.v'),$referenceCopy,
 (Join-Path $app 'xt_raw_blacklevel_tone.v'),
 $demCopy,(Join-Path $dem 'raw_matrix_3x3_buffer.v'),
 (Join-Path $dem 'mipi_to_raw_converter.v'),(Join-Path $dem 'zhenghe.v'),
 (Join-Path $dem 'line_buffer_demosaic.v'),(Join-Path $dem 'bilinear_interpolation.v'),
 (Join-Path $dem 'blk_mem_gen_zhenghe\blk_mem_gen_zhenghe.v'),
 (Join-Path $dem 'blk_mem_gen_zhenghe\RTL\ram_d32970204f32.v'),
 (Join-Path $dem 'blk_mem_gen_demosaic\blk_mem_gen_demosaic.v'),
 (Join-Path $dem 'blk_mem_gen_demosaic\RTL\ram_c36c2ca3b3a7.v'),
 (Join-Path $hdl 'isp\data128_96\data128_96.v'),
 (Join-Path $hdl 'awb.v'),(Join-Path $hdl 'signal_delay.v'),
 (Join-Path $hdl 'data_96bit_to_128bit.v'),
 (Join-Path $ip 'blk_mem_gen_awb_delay_signal\blk_mem_gen_awb_delay_signal.v'),
 (Join-Path $ip 'blk_mem_gen_awb_delay_signal\ram_f84573da5ab5.v'),
 (Join-Path $models 'ph1p_logic_eram_behavior.v'),
 (Join-Path $models 'divider_math_50.v'),
 (Join-Path $PSScriptRoot 'tb_actual_isp_tone.v')
)
foreach($source in $sources){if(-not(Test-Path -LiteralPath $source)){throw "Missing $source"}}
$before=@($sources | ForEach-Object{[PSCustomObject]@{Path=$_;SHA256=(Get-FileHash -LiteralPath $_).Hash}})
$before | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $result 'sources.json')
[PSCustomObject]@{Original=$original;OriginalSHA256=(Get-FileHash -LiteralPath $original).Hash;Copy=$referenceCopy;Transformation='module name only'} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $result 'reference_copy.json')
[PSCustomObject]@{Original=$demOriginal;OriginalSHA256=(Get-FileHash -LiteralPath $demOriginal).Hash;Copy=$demCopy;Transformation='two comment prefixes only'} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $result 'demosaic_copy.json')
if($Simulator-eq 'Icarus'){
 $executable=Join-Path $result 'actual_isp.vvp'
 $output=& 'C:\iverilog\bin\iverilog.exe' -g2012 -Wall -Wno-timescale "-DCASE_MODE=$Mode" -s tb_actual_isp_tone -o $executable @sources 2>&1
 $compileExit=$LASTEXITCODE
 $output | Set-Content -LiteralPath (Join-Path $result 'compile.log')
 if($compileExit-ne 0){$output|Write-Output;throw "Compile MODE$Mode failed"}
 if($CompileOnly){'compile PASS';exit 0}
 $output=& 'C:\iverilog\bin\vvp.exe' $executable 2>&1
 $runExit=$LASTEXITCODE
}else{
 # Main agent serializes licensed runs. Respect its process environment;
 # this helper never changes the license file or persistent environment.
 Push-Location $result
 try{
  & (Join-Path $QuestaBin 'vlib.exe') work
  if($LASTEXITCODE-ne 0){throw 'Questa vlib failed'}
  $output=& (Join-Path $QuestaBin 'vlog.exe') -sv -work work "+define+CASE_MODE=$Mode" @sources 2>&1
  $compileExit=$LASTEXITCODE
  $output | Set-Content -LiteralPath 'compile.log'
  if($compileExit-ne 0){$output|Write-Output;throw "Compile MODE$Mode failed"}
  if($CompileOnly){'compile PASS';exit 0}
  $output=& (Join-Path $QuestaBin 'vsim.exe') -c -do 'run -all; quit -f' work.tb_actual_isp_tone 2>&1
  $runExit=$LASTEXITCODE
 }finally{Pop-Location}
}
$output | Set-Content -LiteralPath (Join-Path $result 'run.log')
$output | Write-Output
$after=@($before | ForEach-Object {
 $current=(Get-FileHash -LiteralPath $_.Path).Hash
 if($current-ne $_.SHA256){throw "Source changed during run $($_.Path)"}
 [PSCustomObject]@{Path=$_.Path;SHA256=$current;Unchanged=$true}
})
$after | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $result 'sources_verified.json')
if($runExit-ne 0 -or -not($output | Select-String -SimpleMatch 'tb_actual_isp_tone PASS')){throw "Run MODE$Mode failed"}
[PSCustomObject]@{Mode=$Mode;Case=$caseName;Simulator=$Simulator;Result='PASS';NativeMeasuredFrames=3;WarmupFrames=1;ModelBoundary='PH1P_LOGIC_ERAM and divider behavioral models; not silicon/PHY/DDR timing';CompileExit=$compileExit;RunExit=$runExit} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $result 'summary.json')
