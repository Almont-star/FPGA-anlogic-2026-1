param(
    [Parameter(Mandatory=$true)][string]$IcarusBin,
    [Parameter(Mandatory=$true)][string]$RunTag
)
$ErrorActionPreference='Stop'
if ($RunTag -notmatch '^[A-Za-z0-9_-]+$') { throw 'Invalid RunTag' }
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
$out = Join-Path $repo "fpga/sim/work/$RunTag"
if (Test-Path -LiteralPath $out) { throw 'Output already exists' }
$iv = Join-Path $IcarusBin 'iverilog.exe'
$vvp = Join-Path $IcarusBin 'vvp.exe'
$zip = Join-Path $repo 'bitstream_archive/test_versions/sc500_quality_20261019/validation/raw_vectors.zip'
$sources = @((Join-Path $PSScriptRoot 'tb_raw_quality.v'),
    (Join-Path $repo 'fpga/rtl/app/xt_raw_horizontal_denoise_4.v'),
    (Join-Path $repo 'fpga/rtl/app/xt_raw_blacklevel_tone.v'))
foreach ($path in @($iv,$vvp,$zip) + $sources) {
    if (!(Test-Path -LiteralPath $path)) { throw "Missing input: $path" }
}
New-Item -ItemType Directory -Path $out | Out-Null
$inputs = @($zip) + $sources + @($PSCommandPath)
$before = @($inputs | ForEach-Object { @{Path=$_;SHA256=(Get-FileHash -LiteralPath $_).Hash} })
$before | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $out 'inputs.json')
Expand-Archive -LiteralPath $zip -DestinationPath $out
$binary = Join-Path $out 'raw_quality.vvp'
& $iv -g2012 -Wall -s tb_raw_quality -o $binary @sources *> (Join-Path $out 'compile.log')
if ($LASTEXITCODE -ne 0) { throw 'RAW compile failed' }
$vectors = (Join-Path $out 'vectors.hex').Replace('\','/')
& $vvp $binary "+vectors=$vectors" *> (Join-Path $out 'run.log')
if ($LASTEXITCODE -ne 0) { throw 'RAW simulation failed' }
$log = Get-Content -LiteralPath (Join-Path $out 'run.log') -Raw
if ($log -notmatch '(?m)^PASS raw_quality ') { throw 'PASS marker missing' }
foreach ($item in $before) {
    if ((Get-FileHash -LiteralPath $item.Path).Hash -ne $item.SHA256) { throw 'Input changed during run' }
}
@{Result='PASS';InputsUnchanged=$true;RunTag=$RunTag;CompletedUtc=[DateTime]::UtcNow.ToString('o')} |
    ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'summary.json')
Write-Output 'RAW promotion regression PASS'
