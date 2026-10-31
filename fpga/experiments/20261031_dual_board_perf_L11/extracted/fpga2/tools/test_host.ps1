param([string]$Python = 'python')
$ErrorActionPreference = 'Stop'
# Maintainer unit tests only. No UART/JTAG or model inference.
$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path $root 'evidence\host'
New-Item -ItemType Directory -Path $out -Force | Out-Null
# Retain previous test evidence by content hash before recording a new run.
foreach($name in @('pytest.log','pytest.xml','source_manifest.json')) {
 $old=Join-Path $out $name
 if(Test-Path -LiteralPath $old) {
  $archive=Join-Path $root ('evidence\history\artifacts\'+(Get-FileHash -LiteralPath $old -Algorithm SHA256).Hash.ToLower())
  New-Item -ItemType Directory -Path $archive -Force | Out-Null
  Copy-Item -LiteralPath $old -Destination (Join-Path $archive $name) -Force
 }
}
$files = @(Get-ChildItem -LiteralPath (Join-Path $root 'host') -Filter '*.py' -File)
$files += @(Get-Item -LiteralPath (Join-Path $root 'tests\test_host.py'),(Join-Path $root 'tools\model_pack.py'),$PSCommandPath)
$files += @(Get-Item -LiteralPath (Join-Path $root 'fpga\xt_vision\td_project\camera_to_dsi_display.al'),(Join-Path $root 'fpga\xt_vision\user_source\constraints_source\pin.adc'),(Join-Path $root 'fpga\xt_vision\user_source\hdl_source\ph1p35_ddr\ddr2\.params_ddr2.txt'))
$files += @(Get-ChildItem -LiteralPath (Join-Path $root 'firmware'),(Join-Path $root 'fpga\rtl') -File)
$files += @(Get-Item -LiteralPath (Join-Path $root 'fpga\xt_vision\user_source\hdl_source\design_top_wrapper.v'))
$manifest = @($files | Sort-Object FullName | ForEach-Object {
 [pscustomobject]@{Path=[IO.Path]::GetRelativePath($root,$_.FullName).Replace('\','/'); SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLower()}
})
Push-Location $root
try {
 & $Python -m pytest -q tests/test_host.py "--junitxml=$(Join-Path $out 'pytest.xml')" 2>&1 | Tee-Object -FilePath (Join-Path $out 'pytest.log')
 if ($LASTEXITCODE -ne 0) { throw 'Host unit tests failed.' }
 foreach($entry in $manifest) {
  if((Get-FileHash -LiteralPath (Join-Path $root $entry.Path) -Algorithm SHA256).Hash.ToLower() -ne $entry.SHA256) { throw "Source changed during tests: $($entry.Path)" }
 }
 $manifest | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath (Join-Path $out 'source_manifest.json') -Encoding utf8
} finally { Pop-Location }
