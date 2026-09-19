param([string]$EfinityBin='C:\Users\35087\Desktop\FPGA-local-tools\bin')
$root=Split-Path -Parent $PSScriptRoot
$map=Join-Path $EfinityBin 'efx_map.exe'
if(!(Test-Path -LiteralPath $map)){throw "找不到 Efinity Mapper: $map"}
$env:EFINITY_HOME=Split-Path -Parent $EfinityBin
$out=Join-Path $root 'build\efinity_map'
New-Item -ItemType Directory -Force -Path $out | Out-Null
& $map --family Titanium --device Ti60F225 --root task2_preboard_top --project task2_preboard --output-dir $out --v (Join-Path $root 'rtl\bitblt_full.v') --v (Join-Path $root 'rtl\line_fifo_128.v') --v (Join-Path $root 'rtl\axi_burst_master.v') --v (Join-Path $root 'rtl\video_timing_640x480.v') --v (Join-Path $root 'rtl\framebuffer_reader.v') --v (Join-Path $root 'rtl\task2_preboard_top.v') --write-efx-verilog (Join-Path $out 'task2_preboard.map.v')
if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
Write-Host "Ti60F225 pre-board synthesis passed: $(Join-Path $out 'task2_preboard.map.rpt')"
