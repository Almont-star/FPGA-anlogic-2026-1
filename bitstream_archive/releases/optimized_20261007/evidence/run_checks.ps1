param(
    [ValidateSet('optimized17')][string]$Candidate,
    [ValidateSet('Icarus','Questa','TD','Protect')][string]$Stage,
    [string]$RunTag = 'r1',
    [string]$TDHome = 'C:\Users\35087\Desktop\FPGA-local-tools',
    [string]$QuestaBin = 'C:\intelFPGA_lite\24.1std\questa_fse\win64'
)
$ErrorActionPreference = 'Stop'
if ($RunTag -notmatch '^[a-zA-Z0-9_-]+$') { throw 'Invalid run tag' }
if ($Stage -eq 'Protect') {
    $manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'protected.json') -Raw | ConvertFrom-Json
    foreach ($item in $manifest) {
        if ((Get-FileHash -LiteralPath $item.Path).Hash -ne $item.SHA256) { throw "Protected input changed: $($item.Path)" }
    }
    Write-Output "Protected inputs PASS: $($manifest.Count)"
    return
}
if (!$Candidate) { throw 'Candidate required' }
$caseRoot = Join-Path $PSScriptRoot $Candidate
$result = Join-Path $caseRoot "audit/main_$($Stage.ToLower())_$RunTag"
if (Test-Path -LiteralPath $result) { throw "Run exists: $result" }
New-Item -ItemType Directory -Path $result -Force | Out-Null
$inputRoots = @('fpga/rtl','fpga/xt_vision/user_source','fpga/sim')
$files = @(foreach ($relative in $inputRoots) {
    Get-ChildItem -LiteralPath (Join-Path $caseRoot $relative) -Recurse -File | Where-Object {
        $_.FullName -notmatch '[\\/]work[\\/]' -and $_.Extension -notin @('.log','.vvp','.vcd')
    }
})
$files += Get-Item -LiteralPath (Join-Path $caseRoot 'fpga/xt_vision/td_project/camera_to_dsi_display.al'),(Join-Path $caseRoot 'fpga/xt_vision/td_project/camera_to_dsi_display.sdc')
$manifest = @($files | Sort-Object FullName -Unique | ForEach-Object {
    [pscustomobject]@{Path=$_.FullName;SHA256=(Get-FileHash -LiteralPath $_.FullName).Hash}
})
$manifest | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath (Join-Path $result 'inputs.json')
$tests = @(Get-ChildItem -LiteralPath (Join-Path $caseRoot 'fpga/sim') -File -Filter 'tb_*.v' | ForEach-Object BaseName)
$summary = [ordered]@{Candidate=$Candidate;Stage=$Stage;RunTag=$RunTag;StartedUtc=[DateTime]::UtcNow.ToString('o');Result='RUNNING'}
$summary | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $result 'summary.json')
try {
    if ($Stage -eq 'Icarus') {
        & (Join-Path $caseRoot 'fpga/sim/run_iverilog.ps1') -IcarusBin 'C:\iverilog\bin' -TDHome $TDHome -BuildDirectory (Join-Path $result 'results') -Tests $tests 2>&1 | Tee-Object -FilePath (Join-Path $result 'console.log')
    } elseif ($Stage -eq 'Questa') {
        if (!(Test-Path -LiteralPath $env:SALT_LICENSE_SERVER)) { throw 'Questa license missing' }
        & (Join-Path $PSScriptRoot 'run_questa_app.ps1') -CaseRoot $caseRoot -OutputDirectory (Join-Path $result 'results') -QuestaBin $QuestaBin 2>&1 | Tee-Object -FilePath (Join-Path $result 'console.log')
    } else {
        & (Join-Path $caseRoot 'fpga/scripts/build_td.ps1') -TDHome $TDHome -BuildTag "chroma_${Candidate}_$RunTag" 2>&1 | Tee-Object -FilePath (Join-Path $result 'console.log')
    }
    foreach ($item in $manifest) {
        if ((Get-FileHash -LiteralPath $item.Path).Hash -ne $item.SHA256) { throw "Run input changed: $($item.Path)" }
    }
    $summary.Result = 'PASS'
    $summary.InputCount = $manifest.Count
    if ($Stage -eq 'Icarus') { $summary.Tests = $tests; $summary.TestCount = $tests.Count }
    if ($Stage -eq 'Questa') { $q=Get-Content -LiteralPath (Join-Path $result 'results/summary.json') -Raw | ConvertFrom-Json; $summary.Tests=$q.Tests; $summary.TestCount=$q.TestCount }
} catch {
    $summary.Result = 'FAIL'
    $summary.Error = $_.Exception.Message
    throw
} finally {
    $summary.EndedUtc = [DateTime]::UtcNow.ToString('o')
    $summary | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $result 'summary.json')
}
