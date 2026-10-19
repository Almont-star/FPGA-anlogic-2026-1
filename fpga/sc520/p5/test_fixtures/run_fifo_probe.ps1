$ErrorActionPreference = 'Stop'
$fixtureDirectory = $PSScriptRoot
$experimentDirectory = Split-Path $fixtureDirectory -Parent
$hdlDirectory = Join-Path $experimentDirectory 'color_tone/fpga/xt_vision/user_source/hdl_source'
$outputDirectory = Join-Path $experimentDirectory 'fifo_probe_checks'
New-Item -ItemType Directory -Force $outputDirectory | Out-Null
$sourceFiles = @(
    (Join-Path $hdlDirectory 'video_in.v'),
    (Join-Path $hdlDirectory 'video_out.v'),
    (Join-Path $fixtureDirectory 'tb_fifo_probe.v')
)
& C:/iverilog/bin/iverilog.exe -g2012 -s tb_fifo_probe -o "$outputDirectory/fifo_probe.vvp" @sourceFiles 2> "$outputDirectory/compile.log"
if ($LASTEXITCODE -ne 0) { throw 'FIFO probe compile failed' }
& C:/iverilog/bin/vvp.exe "$outputDirectory/fifo_probe.vvp" > "$outputDirectory/run.log"
if ($LASTEXITCODE -ne 0) { Get-Content "$outputDirectory/run.log"; throw 'FIFO probe simulation failed' }
Get-Content "$outputDirectory/run.log"
