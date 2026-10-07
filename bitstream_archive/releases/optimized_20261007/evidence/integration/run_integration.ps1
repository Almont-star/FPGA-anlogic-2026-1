param([ValidateSet('optimized17')][string]$Candidate,
 [ValidateSet('wrapper','edges','hud')][string]$Test,
 [ValidatePattern('^[A-Za-z0-9_-]+$')][string]$RunTag='r1')
$ErrorActionPreference='Stop'
$batch=Split-Path $PSScriptRoot -Parent
$case=Join-Path $batch $Candidate
$app=Join-Path $case 'fpga/rtl/app'
$hdl=Join-Path $case 'fpga/xt_vision/user_source/hdl_source'
$top=switch($Test){'wrapper'{'tb_wrapper_chroma_reset_probe'}'edges'{'tb_chroma_reset_edges'}'hud'{'tb_chroma_stats_hud'}}
$out=Join-Path $PSScriptRoot "results/$Candidate/${Test}_$RunTag"
if(Test-Path -LiteralPath $out){throw 'Evidence exists'}
New-Item -ItemType Directory -Path $out -Force|Out-Null
$sources=@(Get-ChildItem -LiteralPath $app -Filter '*.v' -File|ForEach-Object FullName)
$sources+=@(Get-ChildItem -LiteralPath (Join-Path $case 'fpga/rtl/reference') -Filter '*.v' -File|ForEach-Object FullName)
$sources+=@((Join-Path $hdl 'design_top_wrapper.v'),(Join-Path $hdl 'isp/isp_top.v'),(Join-Path $hdl 'data_96bit_to_128bit.v'),(Join-Path $PSScriptRoot "$top.v"))
$tracked=$sources+@($PSCommandPath,(Join-Path $app 'xt_params.vh'))
$inputs=@($tracked|Sort-Object -Unique|ForEach-Object{[pscustomobject]@{Path=$_;SHA256=(Get-FileHash -LiteralPath $_).Hash}})
$inputs|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $out 'inputs.json')
$summary=[ordered]@{Candidate=$Candidate;Test=$Test;RunTag=$RunTag;Result='RUNNING';StartedUtc=[DateTime]::UtcNow.ToString('o');Scope='actual wrapper/core/diagnostic/OSD with ideal clocks and controlled upstream image; not MIPI/DDR/electrical or physical CDC signoff'}
$summary|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $out 'summary.json')
try{
 $robust=1;$version=23
 $params=if($Test-eq'wrapper'){@('-P',"$top.ROBUST_GATE=$robust")}elseif($Test-eq'hud'){@('-P',"$top.VERSION=$version")}else{@()}
 $log=& C:/iverilog/bin/iverilog.exe -g2012 -Wall -Wno-timescale -i -I $app -s $top @params -o (Join-Path $out 'test.vvp') @sources 2>&1
 $summary.CompileExit=$LASTEXITCODE;$log|Set-Content -LiteralPath (Join-Path $out 'compile.log')
 if($summary.CompileExit-ne0){throw 'Compile failed'}
 $log=& C:/iverilog/bin/vvp.exe (Join-Path $out 'test.vvp') 2>&1
 $summary.RunExit=$LASTEXITCODE;$log|Set-Content -LiteralPath (Join-Path $out 'run.log')
 foreach($input in $inputs){if((Get-FileHash -LiteralPath $input.Path).Hash-ne$input.SHA256){throw "Input changed: $($input.Path)"}}
 $marker=switch($Test){'wrapper'{'tb_wrapper_chroma_reset_probe PASS'}'edges'{'CHROMA_RESET_EDGES_PASS'}'hud'{'CHROMA_STATS_HUD_PASS'}}
 if($summary.RunExit-ne0 -or !($log|Select-String -SimpleMatch $marker) -or ($log|Select-String -Pattern '\bFATAL\b|\bFAIL\b')){$log;throw 'Integration verification failed'}
 $summary.Result='PASS';$summary.Marker=$marker;$summary.InputCount=$inputs.Count;$log
}catch{$summary.Result='FAIL';$summary.Error=$_.Exception.Message;throw}
finally{$summary.EndedUtc=[DateTime]::UtcNow.ToString('o');$summary|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $out 'summary.json')}
