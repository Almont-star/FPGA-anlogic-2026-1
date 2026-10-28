param(
 [string]$TDHome='D:\Anlogic\TD_6.2.1_SP1_6.2.178.840',
 [ValidatePattern('^[A-Za-z0-9_-]+$')][string]$BuildTag='b_board_uart_probe_r1'
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$base=Join-Path $root 'build\td\b_board_r9_opt_release'
$build=Join-Path $root "build\td\$BuildTag"
if(Test-Path -LiteralPath $build){throw 'New BuildTag required; do not overwrite evidence'}
$snapshot=Join-Path $build 'inputs'
New-Item -ItemType Directory -Path $snapshot -Force|Out-Null
foreach($entry in Get-ChildItem -LiteralPath (Join-Path $base 'inputs')){
 Copy-Item -LiteralPath $entry.FullName -Destination $snapshot -Recurse
}
$utf8=[Text.UTF8Encoding]::new($false)
function Fwd([string]$p){$p.Replace('\','/')}
$diag=Join-Path $snapshot 'fpga\diagnostic'
New-Item -ItemType Directory -Path $diag|Out-Null
foreach($name in @('uart_probe_core.v','uart_probe_top.v','uart_probe.sdc')){
 Copy-Item -LiteralPath (Join-Path $root "fpga\diagnostic\$name") -Destination (Join-Path $diag $name)
}
# Replace only this new frozen build's top and constraints; never the formal AI files.
Copy-Item -LiteralPath (Join-Path $diag 'uart_probe_top.v') -Destination (Join-Path $snapshot 'fpga\xt_vision\user_source\hdl_source\design_top_wrapper.v')
Copy-Item -LiteralPath (Join-Path $diag 'uart_probe.sdc') -Destination (Join-Path $snapshot 'fpga\xt_vision\td_project\camera_to_dsi_display.sdc')
$project=[IO.File]::ReadAllText((Join-Path $base 'syn_1\camera_to_dsi_display.prj'))
$project=$project.Replace((Fwd (Join-Path $base 'inputs')),(Fwd $snapshot))
$extra=@"
<File Path="$(Fwd (Join-Path $diag 'uart_probe_core.v'))"><FileInfo>
<Attr Name="UsedInSyn" Val="true"/><Attr Name="UsedInP&amp;R" Val="true"/>
<Attr Name="BelongTo" Val="design_1"/><Attr Name="CompileOrder" Val="11"/>
</FileInfo></File>
"@
$project=$project.Replace('</Verilog>',$extra+'</Verilog>')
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
foreach($run in @('syn_1','phy_1')){
 $dir=Join-Path $build $run;New-Item -ItemType Directory -Path $dir|Out-Null
 [IO.File]::WriteAllText((Join-Path $dir 'camera_to_dsi_display.prj'),$project,$utf8)
 if($run -eq 'syn_1'){$cfg=$common+"`nset run_type syn`nset start_step read_design`nset end_step opt_gate`n"}
 else{$cfg=$common+"`nset run_type phy`nset start_step opt_place`nset end_step bitgen`nset parent ../syn_1`nset arr_filter false`nset drHoldFix on`nset phyWildParams {bitgen compress on}`n"}
 [IO.File]::WriteAllText((Join-Path $dir 'settings.cfg'),$cfg,$utf8)
 Push-Location $dir
 try{
  & (Join-Path $TDHome 'bin\td_commands_prompt.exe') (Fwd (Join-Path $TDHome 'scripts\DefaultFlow.tcl')) 2>&1|Tee-Object -FilePath console.log
  if($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath console.log -Pattern 'ERROR:|CRITICAL-WARNING:|No (clocks|nets|cells|pins|ports) matched' -Quiet)){throw "Diagnostic TD failed: $run"}
  $end=if($run -eq 'syn_1'){'.opt_gate.end.f'}else{'.bitgen.end.f'}
  if(!(Test-Path -LiteralPath $end)){throw 'Incomplete diagnostic TD run'}
 }finally{Pop-Location}
}
$timing=[IO.File]::ReadAllText((Join-Path $build 'phy_1\camera_to_dsi_display_pr.timing'))
$m=[regex]::Match($timing,'SWNS:\s*([\d.-]+)ns[\s\S]*?HWNS:\s*([\d.-]+)ns')
if(!$m.Success -or [double]$m.Groups[1].Value -lt 0 -or [double]$m.Groups[2].Value -lt 0){throw 'Diagnostic timing missing/negative; not accepted'}
$bit=Join-Path $build 'phy_1\camera_to_dsi_display.bit'
$report=[ordered]@{scope='UART_DIAGNOSTIC_ONLY_NO_CPU_NO_MODEL_INFERENCE';build_tag=$BuildTag;
 bit=$bit;bit_sha256=(Get-FileHash -LiteralPath $bit -Algorithm SHA256).Hash;
 setup_wns_ns=[double]$m.Groups[1].Value;hold_wns_ns=[double]$m.Groups[2].Value;
 board_tested=$false;formal_ai_project_modified=$false}
$report|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $build 'DIAGNOSTIC_ONLY.json') -Encoding utf8
$report|ConvertTo-Json
