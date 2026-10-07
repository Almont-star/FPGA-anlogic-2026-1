$ErrorActionPreference='Stop'
$batch=Split-Path $PSScriptRoot -Parent
$logPath=Join-Path $PSScriptRoot 'export_reset_timing_r1.log'
$log=Get-Content -LiteralPath $logPath -Raw
if($log-notmatch'RESET_TIMING_R1_EXPORT_COMPLETE' -or $log-match'(?im)\b(?:ERROR|FATAL)\s*:|^\s*(?:ERROR|FATAL)\b'){throw 'Reset timing export incomplete/error'}
foreach($candidate in @('optimized17')){
 $case=Join-Path $batch $candidate
 $build=Join-Path $case "fpga/xt_vision/td_project/chroma_${candidate}_r1"
 $mapped=Join-Path $PSScriptRoot "mapped_${candidate}_r1.v"
 $out=Join-Path $PSScriptRoot "reset_mapping_${candidate}_r1.json"
 if(Test-Path -LiteralPath $out){throw 'Mapping evidence exists'}
 $paths=@($mapped,$logPath,$PSCommandPath,(Join-Path $PSScriptRoot 'export_reset_timing_r1.tcl'),
  (Join-Path $case 'fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v'),
  (Join-Path $build 'syn_1/camera_to_dsi_display_gate.db'),(Join-Path $build 'phy_1/camera_to_dsi_display_pr.db'),
  (Join-Path $build 'phy_1/final_timing.rpt'))
 $inputs=@($paths|ForEach-Object{[pscustomobject]@{Path=$_;SHA256=(Get-FileHash -LiteralPath $_).Hash}})
 $text=Get-Content -LiteralPath $mapped -Raw
 $parent=@{}
 function Norm($s){($s -replace '\s','') -replace '\\',''}
 function Root($s){$s=Norm $s;while($parent.ContainsKey($s)){$s=$parent[$s]};$s}
 foreach($b in [regex]::Matches($text,'(?m)^\s*buf\s+\S+\s+\((?<a>[^,;]+),\s*(?<b>[^);]+)\);')){
  $a=Root $b.Groups['a'].Value;$bb=Root $b.Groups['b'].Value
  if($a-cne$bb){$parent[$a]=$bb}
 }
 $regs=@()
 foreach($n in 0..1){
  $pattern='(?s)AL_MAP_SEQ_GSR\s*#\((?<params>[^;]*?)\)\s+\\S_chroma_reset_release_reg\['+$n+'\]\s*\((?<ports>[^;]*?)\);'
  $m=[regex]::Match($text,$pattern)
  if(!$m.Success){throw "Missing reset stage $n"}
  foreach($pair in @(@('SRMODE','ASYNC'),@('SRMUX','INV'),@('REGSET','RESET'),@('CLKMUX','SIG'),@('DFFMODE','FF'))){
   if($m.Groups['params'].Value-notmatch('\.'+$pair[0]+'\("'+$pair[1]+'"\)')){throw "Unexpected reset register mode $n $($pair[0])"}
  }
  $ports=@{}
  foreach($port in @('clk','d','sr','q')){
   $p=[regex]::Match($m.Groups['ports'].Value,'\.'+$port+'\((?<arg>[^)]+)\)')
   if(!$p.Success){throw "Missing stage port $port"}
   $ports[$port]=Root $p.Groups['arg'].Value
  }
  $regs+=,$ports
 }
 $pll=[regex]::Match($text,'(?s)PH1P_PHY_PLL_V2\s*#\([^;]*?\)\s+\\u_PLL/[^\s]+\s*\((?<ports>[^;]*?)\);')
 $lock=[regex]::Match($pll.Groups['ports'].Value,'\.lock\((?<arg>[^)]+)\)')
 if(!$pll.Success -or !$lock.Success){throw 'Original system PLL LOCK not identified'}
 $lockSource=Root $lock.Groups['arg'].Value
 if($regs[0].d-cne"1'b1" -or $regs[1].d-cne$regs[0].q -or
  $regs[0].clk-cne(Root 'u_hdmi_mixer/I_clk') -or $regs[1].clk-cne$regs[0].clk -or
  $regs[0].sr-cne$lockSource -or $regs[1].sr-cne$regs[0].sr -or
  $regs[1].q-cne(Root 'u_xt_chroma_denoise/I_rst_n')){throw 'Mapped two-stage reset connectivity differs'}
 $timingChecks=@()
 foreach($check in @('setup','hold')){
  $section=[regex]::Match($log,'(?s)SYNCHRONIZED_RESET_NET_BEGIN '+$candidate+' '+$check+'(?<body>.*?)SYNCHRONIZED_RESET_NET_END '+$candidate+' '+$check).Groups['body'].Value
  if($section-notmatch'is_asyncreg\s+\|\s+True'){throw 'Routed async_reg property missing'}
  $pins=@([regex]::Matches($section,'(?m)^RUN-1001 :\s+\d+\s+\|\s+(?<pin>\S+)\s+\|\s+PH1P_PHY_\S+\s+\(\S+\)\s+\|\s+\[[^\]]+\]\s+\|\s+(?<slack>\S+)\s+\|\s+(?<delay>\S+)')|ForEach-Object{
   if($_.Groups['slack'].Value-notmatch'^-?\d+$' -or [int]$_.Groups['slack'].Value-le0){throw "Reset pin nonfinite/nonpositive $check slack"}
   [pscustomobject]@{Pin=$_.Groups['pin'].Value;SlackToolUnits=[int]$_.Groups['slack'].Value;DelayToolUnits=$_.Groups['delay'].Value}
  })
  $loads=[int]([regex]::Match($section,'Loads\s+\|\s+(\d+)').Groups[1].Value)
  # Fresh optimized17 routed inventory: 1105 loads, one driver, 1106 pins.
  # Do not reuse trim16's 1104-load count after resynthesis.
  $expectedLoads=1105
  $drivers=[int]([regex]::Match($section,'Drivers\s+\|\s+(\d+)').Groups[1].Value)
  if($loads-ne$expectedLoads -or $drivers-ne1 -or $pins.Count-ne($loads+$drivers)){throw 'Reset connected-pin inventory incomplete or unexpected'}
  $timingChecks+=[pscustomobject]@{Check=$check;ConnectedPins=$pins.Count;FinitePositive=$true;MinimumSlackToolUnits=($pins|Measure-Object SlackToolUnits -Minimum).Minimum;Pins=$pins}
 }
 $a=@($timingChecks[0].Pins.Pin|Sort-Object);$b=@($timingChecks[1].Pins.Pin|Sort-Object)
 if(@(Compare-Object $a $b).Count-ne0){throw 'Setup and hold pin sets differ'}
 foreach($input in $inputs){if((Get-FileHash -LiteralPath $input.Path).Hash-ne$input.SHA256){throw "Changed mapping input: $($input.Path)"}}
 [pscustomobject]@{Result='PASS';Candidate=$candidate;Inputs=$inputs;MappedTwoHDMIStages=$true;AsyncAssertSyncRelease=$true;RoutedAsyncRegProperty=$true;Clock=$regs[0].clk;ResetSource=$regs[0].sr;BuildTag="chroma_${candidate}_r1";ConnectedPins=$pins.Count;ReportedSetupHoldSlackFinitePositive=$true;TimingChecks=$timingChecks;Scope='Gate two-stage connectivity and routed reset-net connected-pin setup/hold reports; no physical CDC/metastability signoff, not all design coverage';CheckedUtc=[DateTime]::UtcNow.ToString('o')}|ConvertTo-Json -Depth 7|Set-Content -LiteralPath $out
 Write-Output "RESET_MAPPING_PASS $candidate pins=$($pins.Count) twoHDMIStages=true"
}
