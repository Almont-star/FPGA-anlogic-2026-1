param([switch]$Questa,[string]$RunTag='')
$ErrorActionPreference='Stop'
if(!$RunTag){$RunTag=[DateTime]::UtcNow.ToString('yyyyMMdd_HHmmss')+'_'+[Guid]::NewGuid().ToString('N').Substring(0,6)}
$out=Join-Path (Join-Path $PSScriptRoot $(if($Questa){'results/questa'}else{'results/icarus'})) $RunTag
if(Test-Path -LiteralPath $out){throw 'RunTag already exists; preserve prior evidence and choose a new tag'}
New-Item -ItemType Directory -Force -Path $out | Out-Null
$test='tb_raw_blacklevel_tone'
$sources=@('xt_raw_blacklevel_tone.v','tb_raw_blacklevel_tone.v')|ForEach-Object{Join-Path $PSScriptRoot $_}
$inputs=@($sources)+@(Join-Path $PSScriptRoot 'run_tests.ps1')+@(Join-Path $PSScriptRoot 'README.md')
$manifest=@($inputs|ForEach-Object{[PSCustomObject]@{Path=$_;SHA256=(Get-FileHash -LiteralPath $_).Hash}})
$manifest|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $out 'inputs.json') -Encoding utf8
Push-Location $out
$savedLicense=$env:SALT_LICENSE_SERVER
try {
    if($Questa){
        $bin='C:/intelFPGA_lite/24.1std/questa_fse/win64'
        $env:SALT_LICENSE_SERVER='C:/Users/35087/Documents/Licenses/Questa/LR-188613_License.dat'
        $log=& "$bin/vlib.exe" work 2>&1;$rc=$LASTEXITCODE
        $log|Set-Content vlib.log;if($rc){throw 'vlib failed'}
        $log=& "$bin/vlog.exe" -sv -work work @sources 2>&1;$rc=$LASTEXITCODE
        $log|Set-Content compile.log;if($rc){$log;throw 'vlog failed'}
        $log=& "$bin/vsim.exe" -c -voptargs=+acc -do 'run -all; quit -f' "work.$test" 2>&1;$rc=$LASTEXITCODE
    } else {
        $log=& C:/iverilog/bin/iverilog.exe -g2012 -Wall -s $test -o "$test.vvp" @sources 2>&1;$rc=$LASTEXITCODE
        $log|Set-Content compile.log;if($rc){$log;throw 'iverilog failed'}
        $log=& C:/iverilog/bin/vvp.exe "$test.vvp" 2>&1;$rc=$LASTEXITCODE
    }
    $log|Set-Content "$test.log"
    if($rc -or !($log|Select-String -SimpleMatch "$test PASS")){$log;throw 'core test failed'}
    foreach($item in $manifest){if((Get-FileHash -LiteralPath $item.Path).Hash-ne$item.SHA256){throw 'Source changed during simulation'}}
    $log|Select-String -SimpleMatch "$test PASS"|ForEach-Object{$_.Line}
} finally {Pop-Location;$env:SALT_LICENSE_SERVER=$savedLicense}
