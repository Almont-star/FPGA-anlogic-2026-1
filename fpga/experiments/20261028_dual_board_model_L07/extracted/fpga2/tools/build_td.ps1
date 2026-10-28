param(
 [string]$TDHome='D:\Anlogic\TD_6.2.1_SP1_6.2.178.840',
 [Parameter(Mandatory=$true)][ValidatePattern('^[A-Za-z0-9_-]+$')][string]$BuildTag,
 [Parameter(Mandatory=$true)][string]$Zig,
 [switch]$AuthorizeTD,
 [switch]$SynthesisOnly,
 [switch]$RouteOnly
)
$ErrorActionPreference='Stop'
if(!$AuthorizeTD){throw 'Explicit -AuthorizeTD is required. This script runs TD and may generate a bit; it never downloads or writes Flash.'}
if($SynthesisOnly -and $RouteOnly){throw 'Choose SynthesisOnly or RouteOnly, not both'}
$root=Split-Path $PSScriptRoot -Parent
$projectDir=Join-Path $root 'fpga\xt_vision\td_project'
$project=Join-Path $projectDir 'camera_to_dsi_display.al'
$FirmwareDir='core'
& python (Join-Path $PSScriptRoot 'build_firmware.py') --zig $Zig
if($LASTEXITCODE -ne 0){throw 'Firmware compilation failed'}
$firmware=Join-Path $root 'build\core\firmware.hex'
if(!(Test-Path -LiteralPath $firmware)){throw 'Missing locally compiled firmware.hex. Build/copy your own firmware first.'}
if(!(Test-Path -LiteralPath $project)){throw 'Missing formal .al project'}
$build=Join-Path $root "build\td\$BuildTag"
if(Test-Path -LiteralPath $build){throw 'Use a new BuildTag; choose a different output directory'}
$snapshot=Join-Path $build 'inputs'
New-Item -ItemType Directory -Path $snapshot -Force|Out-Null
$command=Join-Path $TDHome 'bin\td_commands_prompt.exe'
$flow=(Join-Path $TDHome 'scripts\DefaultFlow.tcl').Replace('\','/')
$s=[IO.File]::ReadAllText($project)
if($s -notmatch '<MODULE>design_top_wrapper</MODULE>' -or $s -notmatch '<Device>PH1P35MDG324</Device>'){throw 'Wrong project or target'}
# Copy only the delivered core, even when the original worktree still has
# ignored historical tests/firmware. A clean main archive has the same inputs.
$files=@()
foreach($name in @('accel.c','accel.h','bface.h','kernels.c','link.ld','main.c','pipeline_fixed.c','runtime.c','start.S','string.h')){
 $files+=Get-Item -LiteralPath (Join-Path $root "firmware\$name")
}
$files+=Get-ChildItem -LiteralPath (Join-Path $root 'fpga\rtl') -File
$files+=Get-ChildItem -LiteralPath (Join-Path $root 'fpga\xt_vision\user_source') -Recurse -File | Where-Object {
 $_.FullName -notmatch '[\\/]sim[\\/]' -and $_.Name -ne 'ph1p35_324_ddr_wrapper.v'
}
foreach($relative in @('fpga\xt_vision\td_project\camera_to_dsi_display.al','fpga\xt_vision\td_project\camera_to_dsi_display.sdc','third_party\picorv32\picorv32.v','third_party\picorv32\COPYING','third_party\picorv32\UPSTREAM.md')){
 $files+=Get-Item -LiteralPath (Join-Path $root $relative)
}
$files+=Get-Item -LiteralPath $firmware
$files|Sort-Object FullName|ForEach-Object{
 $relative=[IO.Path]::GetRelativePath($root,$_.FullName)
 $dest=Join-Path $snapshot $relative
 New-Item -ItemType Directory -Path (Split-Path $dest -Parent) -Force|Out-Null
 Copy-Item -LiteralPath $_.FullName -Destination $dest
}
# Firmware BRAM initialization must come from THIS frozen snapshot, not a file
# another rebuild might overwrite while TD is running.
$top=Join-Path $snapshot 'fpga\xt_vision\user_source\hdl_source\design_top_wrapper.v'
$topText=[IO.File]::ReadAllText($top)
$topText=[regex]::Replace($topText,'parameter FIRMWARE="[^"]+"','parameter FIRMWARE="'+(Join-Path $snapshot "build\$FirmwareDir\firmware.hex").Replace('\','/')+'"')
[IO.File]::WriteAllText($top,$topText,[Text.UTF8Encoding]::new($false))
$s=[regex]::Replace($s,'(<File Path=")([^"]+)(")',{
 param($m)
 $p=[IO.Path]::GetFullPath((Join-Path $projectDir $m.Groups[2].Value)).Replace('\','/')
 if(!(Test-Path -LiteralPath $p)){throw "Missing source: $p"}
 $frozen=Join-Path $snapshot ([IO.Path]::GetRelativePath($root,$p))
 $m.Groups[1].Value+$frozen.Replace('\','/')+$m.Groups[3].Value
})
$utf8=[Text.UTF8Encoding]::new($false)
function Fwd([string]$p){$p.Replace('\','/')}
$adc=Fwd (Join-Path $snapshot 'fpga\xt_vision\user_source\constraints_source\pin.adc')
$sdc=Fwd (Join-Path $snapshot 'fpga\xt_vision\td_project\camera_to_dsi_display.sdc')
$ddr=Fwd (Join-Path $snapshot 'fpga\xt_vision\user_source\hdl_source\ph1p35_ddr\ddr2\src')
$common=@"
set ADCList {"$adc"}
set IpADCList { ddr2 $ddr/adc/ddr2.adc }
set IpSDCList { ddr2 $ddr/sdc/ddr2.sdc }
set SDCList {"$sdc"}
set area_option -packarea
set device_name ph1_35p.db
set package_name PH1P35MDG324
set prj_name {camera_to_dsi_display}
set speed 3
set top_model_name {design_top_wrapper}
"@
$runs=if($SynthesisOnly){@('syn_1')}else{@('syn_1','phy_1')}
foreach($run in $runs){
 $dir=Join-Path $build $run;New-Item -ItemType Directory -Path $dir -Force|Out-Null
 [IO.File]::WriteAllText((Join-Path $dir 'camera_to_dsi_display.prj'),$s,$utf8)
 if($run -eq 'syn_1'){$settings=$common+"`nset run_type syn`nset start_step read_design`nset end_step opt_gate`n"}
 else{$settings=$common+"`nset run_type phy`nset start_step opt_place`nset end_step opt_route`nset parent ../syn_1`nset arr_filter false`nset drHoldFix on`nset phyWildParams {bitgen compress on}`n"}
 [IO.File]::WriteAllText((Join-Path $dir 'settings.cfg'),$settings,$utf8)
}
foreach($run in $runs){
 Push-Location (Join-Path $build $run)
 try{& $command $flow 2>&1|Tee-Object -FilePath console.log;$rc=$LASTEXITCODE
  $last=if($run -eq 'syn_1'){'opt_gate'}else{'opt_route'}
  if($rc -ne 0 -or !(Test-Path -LiteralPath ".$last.end.f")){throw "TD failed: $run; inspect console.log"}
  if(Select-String -LiteralPath console.log -Pattern 'ERROR:|CRITICAL-WARNING:|No (clocks|nets|cells|pins|ports) matched' -Quiet){throw "TD has errors/critical warnings/unmatched constraints: $run; not accepted"}
  if($run -eq 'syn_1'){
   $area=[IO.File]::ReadAllText((Join-Path $build 'syn_1\camera_to_dsi_display_gate.area'))
   foreach($kind in @('dsp','eram','slice\*')){
    $limit=[regex]::Match($area,"(?m)^#$kind\s+(\d+)\s+out of\s+(\d+)")
    if(!$limit.Success -or [int]$limit.Groups[1].Value -gt [int]$limit.Groups[2].Value){throw "Synthesis $kind resource limit exceeded/missing; stop before place"}
   }
  }
 }finally{Pop-Location}
}
if(!$SynthesisOnly) {
 $timing=[IO.File]::ReadAllText((Join-Path $build 'phy_1\camera_to_dsi_display_pr.timing'))
 $match=[regex]::Match($timing,'SWNS:\s*([\d.-]+)ns[\s\S]*?HWNS:\s*([\d.-]+)ns')
 if(!$match.Success -or [double]$match.Groups[1].Value -lt 0 -or [double]$match.Groups[2].Value -lt 0) {
  throw 'TD generated files but routed WNS is missing/negative. NOT a release; retain reports, use a new BuildTag after fixing.'
 }
 # Bit generation is allowed only AFTER routed setup/hold checks.
 # Do not leave an apparently releasable bit when the 50MHz design fails STA.
 $check=[IO.File]::ReadAllText((Join-Path $build 'phy_1\camera_to_dsi_display_chk.timing'))
 foreach($name in @('no clock','clock definition','invalid constraint','pll/clock buffer clock constraints','combinational loops')){
  $escaped=[regex]::Escape($name)
  if($check -notmatch "checking $escaped\(0\)"){throw "Unresolved clock/constraint check: $name"}
 }
 if(!$RouteOnly){
  $cfg=Join-Path $build 'phy_1\settings.cfg'
  $text=[IO.File]::ReadAllText($cfg).Replace('set start_step opt_place','set start_step bitgen').Replace('set end_step opt_route','set end_step bitgen')
  [IO.File]::WriteAllText($cfg,$text,$utf8)
  Push-Location (Join-Path $build 'phy_1')
  try{
   & $command $flow 2>&1|Tee-Object -FilePath bitgen_console.log
   if($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath '.bitgen.end.f')){throw 'TD bitgen failed'}
   if(Select-String -LiteralPath bitgen_console.log -Pattern 'ERROR:|CRITICAL-WARNING:' -Quiet){throw 'TD bitgen has errors/critical warnings'}
  }finally{Pop-Location}
  $bit=Join-Path $build 'phy_1\camera_to_dsi_display.bit'
  Write-Output "Generated bit: $bit (not downloaded or board-tested)"
 }
}
Write-Output "TD finished: $build (not board acceptance)"
