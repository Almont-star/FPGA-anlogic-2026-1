param()
$ErrorActionPreference='Stop'
$repo=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../..'))
Push-Location $repo
try {
    if((git branch --show-current)-ne'codex/image-clarity-correction'){throw 'Wrong publication branch'}
    if(@(git diff --cached --name-only).Count){throw 'Existing staged work: preserve it'}
    $paths=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $batch='fpga/experiments/20261006_blacklevel_tone'
    function Select-File([string]$path){
        $full=[IO.Path]::GetFullPath((Join-Path $repo $path))
        if(!$full.StartsWith($repo.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)){throw "Outside repository: $path"}
        $relative=[IO.Path]::GetRelativePath($repo,$full).Replace('\','/')
        if($relative-match'(^fpga/p0_baseline/|/td_project/blacklevel_20261006_r1/|/work/|/Licenses/|\.(jpg|png|vvp|wlf|lic)$)'){throw "Excluded target: $relative"}
        if(!(Test-Path -LiteralPath $full -PathType Leaf)){throw "Missing: $relative"}
        $null=$paths.Add($relative)
    }
    # Exact frozen source inventory, not recursive add of TD/Questa products.
    foreach($candidate in @('bypass','black_only','black_tone')){
        $sourceRoot="$batch/$candidate"
        $entries=@(Get-Content -LiteralPath "$sourceRoot/source_freeze.json" -Raw|ConvertFrom-Json)
        if($entries.Count-ne194){throw 'Wrong source freeze inventory'}
        foreach($entry in $entries){
            $target="$sourceRoot/$($entry.Path)"
            if((Get-FileHash -LiteralPath $target).Hash-ne$entry.SHA256){throw "Frozen source mismatch: $target"}
            Select-File $target
        }
        foreach($name in @('source_freeze.json','td_verified.json','INTEGRATION.md')){Select-File "$sourceRoot/$name"}
    }
    Select-File "$batch/bypass/VERIFY_BUILD.ps1"
    $reference='fpga/experiments/20261005_brightness_parallel/control4x'
    $referenceInputs=@(Get-Content -LiteralPath "$reference/fpga/xt_vision/td_project/parallel_control_20261005_r1/source_manifest.json" -Raw|ConvertFrom-Json)
    foreach($entry in $referenceInputs){
        $target="$reference/$($entry.Path)"
        if((Get-FileHash -LiteralPath $target).Hash-ne$entry.SHA256){throw "Reference changed: $target"}
        Select-File $target
    }
    Select-File "$reference/fpga/scripts/build_td.ps1"
    foreach($dir in @('common','audit')){
        foreach($file in (Get-ChildItem -LiteralPath "$batch/$dir" -File)){Select-File ([IO.Path]::GetRelativePath($repo,$file.FullName))}
    }
    foreach($file in (Get-ChildItem -LiteralPath "$batch/audit/models" -File)){Select-File ([IO.Path]::GetRelativePath($repo,$file.FullName))}
    foreach($name in @('BOARD_TEST_GUIDE.md','REPORT.md','README.md','GITHUB_README.md','qualify_simulation.ps1','collect_verified.ps1','simulation_qualification.json','stage_checkpoint.ps1')){Select-File "$batch/$name"}
    $package='bitstream_archive/test_versions/blacklevel_tone_20261006'
    $packageItems=@(Get-Content -LiteralPath "$package/package_manifest.json" -Raw|ConvertFrom-Json)
    foreach($item in $packageItems){
        $target="$package/$($item.Path)"
        if((Get-FileHash -LiteralPath $target).Hash-ne$item.SHA256){throw "Package changed: $target"}
        Select-File $target
    }
    Select-File "$package/package_manifest.json"
    foreach($target in @('md/02_interfaces.md','md/05_progress.md','md/06_changelog.md','md/07_testplan.md','md/09_board_acceptance.md','docs/PROJECT_OVERVIEW.md','docs/RGB_DIAGNOSTIC_BOARD_RECORD.md')){Select-File $target}
    foreach($file in (Get-ChildItem -LiteralPath 'md' -File|Where-Object{$_.Name-match'^(18|19|20|21|22|23|24)_'})){Select-File ([IO.Path]::GetRelativePath($repo,$file.FullName))}
    # Publish a focused branch README without discarding the desktop README's
    # unrelated/local history. Only the index receives this new document.
    Select-File '.gitattributes'
    $readmeBlob=git hash-object -w "$batch/GITHUB_README.md"
    if($LASTEXITCODE){throw 'Cannot store branch README'}
    git update-index --add --cacheinfo "100644,$readmeBlob,README.md"
    if($LASTEXITCODE){throw 'Cannot stage branch README'}
    $selected=@($paths|Sort-Object)
    for($offset=0;$offset-lt$selected.Count;$offset+=80){
        $group=@($selected[$offset..([Math]::Min($offset+79,$selected.Count-1))])
        git add -f -- @group
        if($LASTEXITCODE){throw 'Selected file staging failed'}
    }
    $staged=@(git diff --cached --name-only)
    if($staged.Count-ne($selected.Count+1)){throw 'Staged inventory mismatch'}
    if($staged-match'^fpga/p0_baseline/|\.(jpg|png|lic|vvp|wlf)$|/td_project/blacklevel_20261006_r1/'){throw 'Forbidden target staged'}
    # Official/generated source whitespace is retained to preserve freeze SHA.
    git -c core.whitespace=blank-at-eol,blank-at-eof,space-before-tab,cr-at-eol diff --cached --check -- README.md md/24_clarity_correction_checkpoint.md "$batch/common" "$batch/audit/models" "$batch/audit/tb_actual_isp_tone.v" "$batch/audit/tb_awb_zero_channels.v" "$batch/stage_checkpoint.ps1"
    if($LASTEXITCODE){throw 'Whitespace check failed'}
    "Staged $($staged.Count) focused checkpoint files, no P0/photos/licenses/build work libraries. Not committed or pushed by this script."
} finally {Pop-Location}
