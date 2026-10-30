# Rebuild from the delivered frozen candidate; original build_video.ps1 is retained unchanged.
param(
    [Parameter(Mandatory=$true)][ValidatePattern('^[A-Za-z0-9_-]+$')][string]$BuildTag,
    [string]$TDHome='C:/Users/35087/Desktop/FPGA-local-tools',
    [switch]$PrepareOnly
)
$ErrorActionPreference='Stop'
$experiment=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$l10root=Split-Path $experiment -Parent
$policyCheck=& python -B (Join-Path $experiment 'scripts/audit_candidate.py') --check-policy
if($LASTEXITCODE-ne0){throw "L10 CDC policy validation failed: $policyCheck"}
$candidate=Join-Path $PSScriptRoot 'video_source'
$projectDir=Join-Path $candidate 'fpga/xt_vision/td_project'
$project=Join-Path $projectDir 'camera_to_dsi_display.al'
$build=Join-Path $experiment "builds/video_$BuildTag"
if(Test-Path -LiteralPath $build){throw "Preserve existing build tag: $build"}
$tool=Join-Path $TDHome 'bin/td_commands_prompt.exe'
$flow=(Join-Path $TDHome 'scripts/DefaultFlow.tcl').Replace('\','/')
$preparation=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'video_preparation.json') -Raw|ConvertFrom-Json
function AssertOriginalConstraints {
    foreach($input in $preparation.OriginalConstraints){
        if((Get-FileHash -LiteralPath (Join-Path $candidate $input.Path)).Hash-ne$input.BaselineSHA256){throw "Frozen20 constraint changed: $($input.Path)"}
        # Frozen rebuild checks the packaged candidate against the recorded original digest.
    }
}
AssertOriginalConstraints
# A short, byte-identical source mirror avoids TD's deep-path IP parser bug.
# The mirror is not edited; every original file remains in the build manifest.
$toolCandidate=Join-Path $experiment 's'
if(!(Test-Path -LiteralPath $toolCandidate)) { Copy-Item -LiteralPath $candidate -Destination $toolCandidate -Recurse }
foreach($source in Get-ChildItem -LiteralPath $candidate -Recurse -File) {
    $mirror=Join-Path $toolCandidate ([IO.Path]::GetRelativePath($candidate,$source.FullName))
    if(!(Test-Path -LiteralPath $mirror)-or (Get-FileHash -LiteralPath $mirror).Hash-ne(Get-FileHash -LiteralPath $source.FullName).Hash){throw "Source mirror differs: $mirror"}
}
function NativePath([string]$path) {
    return [IO.Path]::GetFullPath($path).Replace($candidate,$toolCandidate).Replace('\','/')
}
$text=Get-Content -LiteralPath $project -Raw
$sourcePaths=[Collections.Generic.List[string]]::new()
$text=[regex]::Replace($text,'(<File Path=")([^"]+)(")',{
    param($match)
    $path=if([IO.Path]::IsPathFullyQualified($match.Groups[2].Value)){$match.Groups[2].Value}else{Join-Path $projectDir $match.Groups[2].Value}
    $path=[IO.Path]::GetFullPath($path)
    if(!(Test-Path -LiteralPath $path -PathType Leaf)){throw "Missing formal source: $path"}
    $sourcePaths.Add($path)
    $match.Groups[1].Value+(NativePath $path)+$match.Groups[3].Value
})
$text=[regex]::Replace($text,'(<Project Version="3" Minor="2" Path=")[^"]+(")',('$1'+(NativePath $projectDir)+'$2'))
$rtl=@(Get-ChildItem -LiteralPath (Join-Path $experiment 'rtl') -Filter '*.v' -File)
$files=@(Get-ChildItem -LiteralPath $candidate -Recurse -File | Where-Object { $_.FullName -notmatch '[\\/]sim[\\/]work[\\/]' })+@($rtl)+@(
    Get-Item -LiteralPath (Join-Path $PSScriptRoot 'video_gpio.adc'),(Join-Path $PSScriptRoot 'video_image.sdc'),(Join-Path $PSScriptRoot 'video_extensions.sdc'),(Join-Path $experiment 'scripts/video_cdc_policy.json'),$PSCommandPath,
        (Join-Path $PSScriptRoot 'prepare_video.py'),(Join-Path $PSScriptRoot 'video_preparation.json'),
        (Join-Path $experiment 'scripts/audit_candidate.py'),
        (Join-Path $l10root 'l10/snapshot_cdc_contract.json'),(Join-Path $l10root 'l10/overlay_cdc_contract.json'))
$manifest=@($files|Sort-Object FullName -Unique|ForEach-Object{
    [pscustomobject]@{Path=$_.FullName;SHA256=(Get-FileHash -LiteralPath $_.FullName).Hash}
})
$utf8=[Text.UTF8Encoding]::new($false)
New-Item -ItemType Directory -Path $build -Force|Out-Null
$manifest|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $build 'source_manifest.json')
$adc=NativePath (Join-Path $candidate 'fpga/xt_vision/user_source/constraints_source/pin.adc')
$gpio=(Join-Path $PSScriptRoot 'video_gpio.adc').Replace('\','/')
$sdc=NativePath (Join-Path $projectDir 'camera_to_dsi_display.sdc')
$imageSdc=(Join-Path $PSScriptRoot 'video_image.sdc').Replace('\','/')
$extSdc=(Join-Path $PSScriptRoot 'video_extensions.sdc').Replace('\','/')
$ddr=NativePath (Join-Path $candidate 'fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src')
$fifo=NativePath (Join-Path $candidate 'fpga/xt_vision/user_source/ip_source/w128_d512_fifo/w128_d512_fifo.tcl')
$common=@"
set ADCList {"$adc" "$gpio"}
set IpADCList { ddr2 $ddr/adc/ddr2.adc }
set IpSDCList { ddr2 $ddr/sdc/ddr2.sdc w128_d512_fifo $fifo }
set SDCList {"$sdc" "$imageSdc" "$extSdc"}
set area_option -packarea
set device_name ph1_35p.db
set package_name PH1P35MDG324
set prj_name {camera_to_dsi_display}
set speed 3
set top_model_name {design_top_wrapper}
"@
$cdcPolicy=Get-Content -LiteralPath (Join-Path $experiment 'scripts/video_cdc_policy.json') -Raw|ConvertFrom-Json
if($cdcPolicy.Generation-ne'L10_contracts'){throw 'Generate and validate L10 CDC policy from both contracts before preparing TD'}
foreach($entry in $cdcPolicy.ContractSHA256.PSObject.Properties){
    $contract=Join-Path (Split-Path $experiment -Parent) $entry.Name
    if((Get-FileHash -LiteralPath $contract).Hash-ne$entry.Value){throw "CDC contract changed: $contract"}
}
$required=@($cdcPolicy.RequiredRegisters)
$required+=@($cdcPolicy.ExtensionRequiredRegisters)
if(!$required.Count-or @($required|Sort-Object -Unique).Count-ne$required.Count){throw 'CDC register inventory empty or duplicated'}
if(@($required|Where-Object{$_-like'u_image_snapshot/*'}).Count){throw 'Obsolete snapshot CDC path remains'}
foreach($run in @('syn_1','phy_1')){
    $directory=Join-Path $build $run
    New-Item -ItemType Directory -Path $directory|Out-Null
    [IO.File]::WriteAllText((Join-Path $directory 'camera_to_dsi_display.prj'),$text,$utf8)
    $settings=if($run-eq'syn_1'){$common+"`nset run_type syn`nset start_step read_design`nset end_step opt_gate`n"}else{$common+"`nset run_type phy`nset start_step opt_place`nset end_step bitgen`nset parent ../syn_1`nset arr_filter false`nset drHoldFix on`nset phyWildParams {bitgen compress on}`n"}
    [IO.File]::WriteAllText((Join-Path $directory 'settings.cfg'),$settings,$utf8)
    $wrapper='source {'+$flow+"}`nset cdc_report [open cdc_objects.txt w]`n"
    foreach($name in $required){
        $canonical=$name
        if($cdcPolicy.RegisterCanonical.PSObject.Properties[$name]){$canonical=$cdcPolicy.RegisterCanonical.PSObject.Properties[$name].Value}
        $allowed=@($name)
        if($cdcPolicy.RegisterAliases.PSObject.Properties[$name]){$allowed+=@($cdcPolicy.RegisterAliases.PSObject.Properties[$name].Value)}
        $allowedText=(@($allowed|Sort-Object -Unique)-join' ')
        $wrapper+='set cdc_name {'+$name+"}`n"+'set cdc_query {'+$canonical+"}`n"+'set cdc_objects [get_regs $cdc_query]'+"`n"+
            'puts $cdc_report "$cdc_name|$cdc_objects"'+"`n"+
            'if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }'+"`n"+
            'if {[lsearch -exact {'+$allowedText+'} [lindex $cdc_objects 0]] < 0} {error {ERROR: unproven CDC alias}}'+"`n"+
            'report_nets $cdc_name -connection'+"`n"
    }
    $wrapper+="close `$cdc_report`nputs CDC_OBJECTS_PASS`nset mailbox_report [open mailbox_objects.txt w]`n"
    foreach($name in @($cdcPolicy.MailboxSourceRegisters)){
        $canonical=$name
        if($cdcPolicy.RegisterCanonical.PSObject.Properties[$name]){$canonical=$cdcPolicy.RegisterCanonical.PSObject.Properties[$name].Value}
        $allowed=@($name)
        if($cdcPolicy.RegisterAliases.PSObject.Properties[$name]){$allowed+=@($cdcPolicy.RegisterAliases.PSObject.Properties[$name].Value)}
        $allowedText=(@($allowed|Sort-Object -Unique)-join' ')
        $wrapper+='set cdc_name {'+$name+"}`n"+'set cdc_query {'+$canonical+"}`n"+'set cdc_objects [get_regs $cdc_query]'+"`n"+
            'puts $mailbox_report "$cdc_name|$cdc_objects"'+"`n"+
            'if {[llength $cdc_objects] != 1} { error [format {ERROR: exact held mailbox register missing: %s} $cdc_name] }'+"`n"+
            'if {[lsearch -exact {'+$allowedText+'} [lindex $cdc_objects 0]] < 0} {error {ERROR: unproven held alias}}'+"`n"
    }
    $wrapper+="close `$mailbox_report`nputs MAILBOX_OBJECTS_PASS`n"
    [IO.File]::WriteAllText((Join-Path $directory 'run_with_cdc_audit.tcl'),$wrapper,$utf8)
}
[ordered]@{Role='video';BuildTag=$BuildTag;Top='design_top_wrapper';Device='PH1P35MDG324';Speed=3;StartedUtc=[DateTime]::UtcNow.ToString('o');ExpectedOriginalIO=73;AddedLinkIO=11;BoardVerified=$false;OriginalConstraintFiles=5}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $build 'build_identity.json')
if($PrepareOnly){Write-Output "Prepared $build";return}
$stages=@()
try{
    foreach($run in @('syn_1','phy_1')){
        Push-Location (Join-Path $build $run)
        try{
            & $tool ((Join-Path (Get-Location).Path 'run_with_cdc_audit.tcl').Replace('\','/')) 2>&1 | Tee-Object -FilePath console.log
            $code=$LASTEXITCODE
            $last=if($run-eq'syn_1'){'opt_gate'}else{'bitgen'}
            $complete=Test-Path -LiteralPath ".$last.end.f"
            $stages+=[pscustomobject]@{Stage=$run;ExitCode=$code;CompletionMarker=$complete}
            if($code-ne0-or!$complete){throw "TD $run failed ($code) completion=$complete"}
            $log=Get-Content -LiteralPath console.log -Raw
            if($log-match'(?im)\b(?:ERROR|FATAL)\s*:|^\s*(?:ERROR|FATAL)\b'){throw "TD $run error output"}
            if($log-notmatch'(?m)^CDC_OBJECTS_PASS\s*$'){throw "CDC register audit incomplete in $run"}
            if($log-notmatch'(?m)^MAILBOX_OBJECTS_PASS\s*$'){throw "Held mailbox register audit incomplete in $run"}
        }finally{Pop-Location}
    }
    # Additional read-only STA in a fresh TD process. Implementation constraints,
    # routed DB and bitstreams are never written by the focused session.
    $focused=Join-Path $build 'phy_1/focused_held'
    $routedDb=Join-Path $build 'phy_1/camera_to_dsi_display_pr.db'
    & python -B (Join-Path $experiment 'scripts/audit_candidate.py') --emit-focused $routedDb --focused-out $focused --focused-mode routed --td-home $TDHome
    if($LASTEXITCODE-ne0){throw 'Focused held STA preparation failed'}
    Push-Location $focused
    try{
        & $tool ((Join-Path $focused 'baseline.tcl').Replace('\','/')) 2>&1 | Tee-Object -FilePath baseline_console.log
        if($LASTEXITCODE-ne0-or!(Test-Path -LiteralPath 'baseline_complete.txt')){throw 'Baseline clock evidence failed'}
        & $tool ((Join-Path $focused 'run.tcl').Replace('\','/')) 2>&1 | Tee-Object -FilePath console.log
        if($LASTEXITCODE-ne0){throw 'Focused held TD analysis failed'}
        if(!(Test-Path -LiteralPath 'complete.txt')){throw 'Focused held TD analysis did not complete'}
    }finally{Pop-Location}
    & python -B (Join-Path $experiment 'scripts/audit_candidate.py') --check-focused $focused --focused-mode routed
    if($LASTEXITCODE-ne0){throw 'Routed held path/budget/fanout/provenance verification failed'}
}finally{
    $stages|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $build 'stage_exits.json')
    $changed=@(foreach($input in $manifest){if((Get-FileHash -LiteralPath $input.Path).Hash-ne$input.SHA256){$input.Path}})
    [ordered]@{InputsUnchanged=($changed.Count-eq0);Changed=$changed;FinishedUtc=[DateTime]::UtcNow.ToString('o')}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $build 'source_after.json')
    AssertOriginalConstraints
    if($changed.Count){throw "Inputs changed during build: $($changed-join', ')"}
}
Write-Output "Completed $build"
