param(
    [Parameter(Mandatory=$true)][string]$TDHome,
    [string]$BuildTag='lower_20261002'
)
$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..'))
$projectDir=Join-Path $root 'fpga\p2_lower_resource\td_project'
$project=Join-Path $projectDir 'camera_to_dsi_display.al'
$build=Join-Path $projectDir $BuildTag
if(Test-Path -LiteralPath $build){throw "Build directory already exists; use a new BuildTag: $build"}
$command=Join-Path $TDHome 'bin\td_commands_prompt.exe'
$flow=(Join-Path $TDHome 'scripts\DefaultFlow.tcl').Replace('\','/')
if(!(Test-Path -LiteralPath $command)){throw 'TD executable missing'}
$s=[IO.File]::ReadAllText($project)
if($s -notmatch '<MODULE>design_top_wrapper</MODULE>' -or $s -notmatch '<Device>PH1P35MDG324</Device>'){throw 'Formal project identity mismatch'}
# Generated job .prj derives exclusively from the formal .al. Do not save or
# reserialize the user's .al, and never touch P0 or existing implementation runs.
$s=[regex]::Replace($s,'(<File Path=")([^"]+)(")',{
    param($m)
    $full=[IO.Path]::GetFullPath((Join-Path $projectDir $m.Groups[2].Value)).Replace('\','/')
    if(!(Test-Path -LiteralPath $full)){throw "Missing formal project source: $full"}
    $m.Groups[1].Value+$full+$m.Groups[3].Value
})
$utf8=[Text.UTF8Encoding]::new($false)
function Forward([string]$p){$p.Replace('\','/')}
$adc=Forward (Join-Path $root 'fpga\p2_lower_resource\user_source\constraints_source\pin.adc')
$sdc=Forward (Join-Path $projectDir 'camera_to_dsi_display.sdc')
$ddr=Forward (Join-Path $root 'fpga\p2_lower_resource\user_source\hdl_source\ph1p35_ddr\ddr2\src')
$fifo=Forward (Join-Path $root 'fpga\p2_lower_resource\user_source\ip_source\w128_d512_fifo\w128_d512_fifo.tcl')
$common=@"
set ADCList {"$adc"}
set IpADCList { ddr2 $ddr/adc/ddr2.adc }
set IpSDCList { ddr2 $ddr/sdc/ddr2.sdc w128_d512_fifo $fifo }
set SDCList {"$sdc"}
set area_option -packarea
set device_name ph1_35p.db
set package_name PH1P35MDG324
set prj_name {camera_to_dsi_display}
set speed 3
set top_model_name {design_top_wrapper}
"@
foreach($run in @('syn_1','phy_1')){
    $dir=Join-Path $build $run
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    [IO.File]::WriteAllText((Join-Path $dir 'camera_to_dsi_display.prj'),$s,$utf8)
    if($run -eq 'syn_1'){$settings=$common+"`nset run_type syn`nset start_step read_design`nset end_step opt_gate`n"}
    else{
        $settings=$common+"`nset run_type phy`nset start_step opt_place`nset end_step bitgen`nset parent ../syn_1`nset arr_filter false`nset drHoldFix on`n"
        if($s -match '<compress>(on|off)</compress>'){$settings+="set phyWildParams {bitgen compress $($Matches[1])}`n"}
    }
    [IO.File]::WriteAllText((Join-Path $dir 'settings.cfg'),$settings,$utf8)
}
Get-FileHash -LiteralPath $project -Algorithm SHA256 | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $build 'formal_project_hash.json')
$sourceRoots=@('fpga\p2_lower_resource\rtl\app','fpga\p2_lower_resource\rtl\reference','fpga\p2_lower_resource\user_source')
$files=@(foreach($dir in $sourceRoots){Get-ChildItem -LiteralPath (Join-Path $root $dir) -Recurse -File})
$files+=Get-Item -LiteralPath $project,(Join-Path $projectDir 'camera_to_dsi_display.sdc')
$manifest=@($files|Sort-Object FullName|ForEach-Object{
    [PSCustomObject]@{Path=[IO.Path]::GetRelativePath($root,$_.FullName).Replace('\','/');SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}
})
$manifest|ConvertTo-Json -Depth 3|Set-Content -LiteralPath (Join-Path $build 'source_manifest.json')
git -C $root rev-parse HEAD | Set-Content -LiteralPath (Join-Path $build 'base_commit.txt')
foreach($run in @('syn_1','phy_1')){
    Push-Location (Join-Path $build $run)
    try{
        & $command $flow 2>&1 | Tee-Object -FilePath 'console.log'
        $rc=$LASTEXITCODE
        $lastStep=if($run -eq 'syn_1'){'opt_gate'}else{'bitgen'}
        if($rc -ne 0 -or !(Test-Path -LiteralPath ".$lastStep.end.f")){throw "TD $run failed; see console.log"}
    }finally{Pop-Location}
}
foreach($file in $manifest){
    if((Get-FileHash -LiteralPath (Join-Path $root $file.Path) -Algorithm SHA256).Hash -ne $file.SHA256){throw "Source changed during build: $($file.Path)"}
}
Write-Output "TD build completed: $build"
