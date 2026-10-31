param(
 [Parameter(Mandatory=$true)][ValidatePattern('^[A-Za-z0-9_-]+$')][string]$BuildTag,
 [string]$TDHome='D:\Anlogic\TD_6.2.1_SP1_6.2.178.840'
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$build=Join-Path $root "build\td\$BuildTag"
$phy=Join-Path $build 'phy_1'
if(!(Test-Path -LiteralPath (Join-Path $phy '.opt_route.end.f'))){throw 'No completed routed build'}
$bit=Join-Path $phy 'camera_to_dsi_display.bit'
if(Test-Path -LiteralPath $bit){throw 'Existing bit is immutable; choose a new frozen build'}
$timing=[IO.File]::ReadAllText((Join-Path $phy 'camera_to_dsi_display_pr.timing'))
$m=[regex]::Match($timing,'SWNS:\s*([\d.-]+)ns[\s\S]*?HWNS:\s*([\d.-]+)ns')
if(!$m.Success -or [double]$m.Groups[1].Value -lt 0 -or [double]$m.Groups[2].Value -lt 0){throw 'Routed timing is missing/negative; bitgen denied'}
$area=[IO.File]::ReadAllText((Join-Path $phy 'camera_to_dsi_display_phy.area'))
foreach($kind in @('dsp','eram','slice')){
 $m=[regex]::Match($area,"(?m)^#$kind\s+(\d+)\s+out of\s+(\d+)")
 if(!$m.Success -or [int]$m.Groups[1].Value -gt [int]$m.Groups[2].Value){throw "Bad resource budget: $kind"}
}
foreach($log in @((Join-Path $build 'syn_1\console.log'),(Join-Path $phy 'console.log'))){
 if(Select-String -LiteralPath $log -Pattern 'ERROR:|CRITICAL-WARNING:|No (clocks|nets|cells|pins|ports) matched' -Quiet){throw "TD error/critical warning: $log"}
}
$check=[IO.File]::ReadAllText((Join-Path $phy 'camera_to_dsi_display_chk.timing'))
foreach($name in @('no clock','clock definition','invalid constraint','pll/clock buffer clock constraints','combinational loops')){
 if($check -notmatch ('checking '+[regex]::Escape($name)+'\(0\)')){throw "Unresolved clock/constraint check: $name"}
}
$entries=Get-Content -LiteralPath (Join-Path $build 'source_manifest.json') -Raw|ConvertFrom-Json
foreach($entry in $entries){
 if((Get-FileHash -LiteralPath $entry.Path -Algorithm SHA256).Hash -ne $entry.SHA256){throw "Source drift: $($entry.Path)"}
 if((Split-Path $entry.Path -Leaf) -eq 'design_top_wrapper.v'){
  $a=[regex]::Replace([IO.File]::ReadAllText($entry.Path),'parameter FIRMWARE="[^"]+"','parameter FIRMWARE="FROZEN"')
  $b=[regex]::Replace([IO.File]::ReadAllText($entry.Snapshot),'parameter FIRMWARE="[^"]+"','parameter FIRMWARE="FROZEN"')
  if($a -ne $b){throw 'Frozen top differs beyond firmware-path relocation'}
 }elseif((Get-FileHash -LiteralPath $entry.Snapshot -Algorithm SHA256).Hash -ne $entry.SHA256){throw "Snapshot drift: $($entry.Snapshot)"}
}
$cfg=Join-Path $phy 'settings.cfg'
$text=[IO.File]::ReadAllText($cfg).Replace('set start_step opt_place','set start_step bitgen').Replace('set end_step opt_route','set end_step bitgen')
[IO.File]::WriteAllText($cfg,$text,[Text.UTF8Encoding]::new($false))
Push-Location $phy
try{
 $flow=(Join-Path $TDHome 'scripts\DefaultFlow.tcl').Replace('\','/')
 & (Join-Path $TDHome 'bin\td_commands_prompt.exe') $flow 2>&1|Tee-Object bitgen_console.log
 if($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath '.bitgen.end.f')){throw 'TD bitgen failed'}
 if(Select-String -LiteralPath bitgen_console.log -Pattern 'ERROR:|CRITICAL-WARNING:' -Quiet){throw 'Bitgen error/critical warning'}
 if(!(Test-Path -LiteralPath $bit)){throw 'Bitgen output missing'}
 Get-FileHash -LiteralPath $bit -Algorithm SHA256|Format-List
}finally{Pop-Location}
# Deliberately no downloader, serial connection, JTAG scan or Flash command.
