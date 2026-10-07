param([ValidateSet('diag15','trim16')][string]$Candidate)
$ErrorActionPreference='Stop'
$proofs=@()
$specs=@(
 @{Tag='wrapper_r1';Marker='tb_wrapper_chroma_reset_probe PASS'},
 @{Tag='edges_r1';Marker='CHROMA_RESET_EDGES_PASS'},
 @{Tag='hud_r2';Marker='CHROMA_STATS_HUD_PASS'},
 @{Tag='stats_r1';Marker='WRAPPER_CHROMA_STATS_PASS'}
)
foreach($spec in $specs){
 $dir=Join-Path $PSScriptRoot "results/$Candidate/$($spec.Tag)"
 $summary=Get-Content -LiteralPath (Join-Path $dir 'summary.json') -Raw|ConvertFrom-Json
 if($summary.Result-ne'PASS' -or $summary.CompileExit-ne0 -or $summary.RunExit-ne0){throw "Not qualified: $dir"}
 $log=Get-Content -LiteralPath (Join-Path $dir 'run.log') -Raw
 if(!$log.Contains($spec.Marker) -or $log-match'\bFATAL\b|\bFAIL\b'){throw "No clean PASS marker: $dir"}
 $inputs=Get-Content -LiteralPath (Join-Path $dir 'inputs.json') -Raw|ConvertFrom-Json
 foreach($input in $inputs){
  if((Get-FileHash -LiteralPath $input.Path).Hash-ne$input.SHA256){throw "Frozen input changed: $($input.Path)"}
 }
 $proofs+=[pscustomobject]@{Directory=$dir;Marker=$spec.Marker}
}
$out=Join-Path $PSScriptRoot "qualified_$Candidate.json"
if(Test-Path -LiteralPath $out){throw "Qualified proof already exists: $out"}
[pscustomobject]@{Result='PASS';Proofs=$proofs;
 Scope='Digital actual-wrapper video/controls/reset plus native-coordinate HUD and public-count wiring. Controlled upstream or count boundaries; not physical CDC, PHY/DDR, routed timing or board quality signoff.';
 VerifiedUtc=[DateTime]::UtcNow.ToString('o')}|ConvertTo-Json -Depth 5|Set-Content -LiteralPath $out
Get-Content -LiteralPath $out -Raw
