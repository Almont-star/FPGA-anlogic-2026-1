param([Parameter(Mandatory=$true)][string]$CaseRoot,
      [Parameter(Mandatory=$true)][string]$OutputDirectory,
      [string]$QuestaBin='C:/intelFPGA_lite/24.1std/questa_fse/win64')
$ErrorActionPreference='Stop'
if (!(Test-Path -LiteralPath $env:SALT_LICENSE_SERVER)) { throw 'Existing Questa license required' }
$skip=@('tb_design_top_wrapper_controls','tb_hdmi_mixer_equivalence','tb_divider_reference',
 'tb_awb_gain_equivalence','tb_awb_equivalence','tb_signal_delay_equivalence','tb_target_stats_equivalence')
$tests=@(Get-ChildItem -LiteralPath (Join-Path $CaseRoot 'fpga/sim') -Filter 'tb_*.v' -File |
 Where-Object BaseName -notin $skip | Sort-Object BaseName)
$sources=@(foreach ($relative in @('fpga/rtl/reference','fpga/rtl/app')) {
 Get-ChildItem -LiteralPath (Join-Path $CaseRoot $relative) -File -Filter '*.v' | ForEach-Object FullName
})+@($tests | ForEach-Object FullName)
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
Push-Location $OutputDirectory
try {
 & (Join-Path $QuestaBin 'vlib.exe') work
 if ($LASTEXITCODE -ne 0) { throw 'vlib failed' }
 $log=& (Join-Path $QuestaBin 'vlog.exe') -sv -work work ("+incdir+"+(Join-Path $CaseRoot 'fpga/rtl/app')) @sources 2>&1
 $log | Set-Content -LiteralPath 'compile.log'
 if ($LASTEXITCODE -ne 0) { throw 'vlog failed; inspect compile.log' }
 foreach ($test in $tests) {
  $name=$test.BaseName
  $log=& (Join-Path $QuestaBin 'vsim.exe') -c -do 'run -all; quit -f' "work.$name" 2>&1
  $rc=$LASTEXITCODE
  $log | Set-Content -LiteralPath "$name.log"
  if ($rc -ne 0 -or !($log | Select-String -SimpleMatch "$name PASS") -or
      ($log | Select-String -Pattern '\*\*\s+(Error|Fatal)|\bFATAL\b|^\s*(#\s*)?FAIL(ED|URE)?\b')) {
   throw "$name failed; inspect $name.log"
  }
  Write-Output "$name PASS"
 }
 [pscustomobject]@{Result='PASS';TestCount=$tests.Count;Tests=@($tests.BaseName);ExcludedVendorHarnesses=$skip} |
  ConvertTo-Json -Depth 3 | Set-Content -LiteralPath 'summary.json'
 Write-Output "Questa regression: $($tests.Count)/$($tests.Count) PASS"
} finally { Pop-Location }
