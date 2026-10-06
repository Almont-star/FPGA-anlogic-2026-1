$ErrorActionPreference='Stop'
function Map-Code([int]$raw) {
    $z=[Math]::Max($raw-64,0)
    if($z -le 4){return 4*$z}
    if($z -le 32){return 16+12*($z-4)}
    if($z -le 64){return 352+5*($z-32)}
    if($z -le 128){return 512+3*($z-64)}
    if($z -le 256){return 704+$z-128}
    if($z -le 512){return 832+[Math]::Floor(($z-256)/2)}
    if($z -lt 959){return 960+[Math]::Floor(($z-512)/8)+[Math]::Floor(($z-512)/64)}
    return 1023
}
$last=-1; $plateaus=0; $jump=0; $codes=@{}
for($raw=0;$raw -lt 1024;$raw++){
    $mapped=[int](Map-Code $raw)
    if($mapped -lt $last -or $mapped -lt 0 -or $mapped -gt 1023){throw "mapping failure at $raw"}
    if($mapped -eq $last){$plateaus++}
    $jump=[Math]::Max($jump,$mapped-$last)
    $codes[[int][Math]::Floor($mapped/4)]=1
    $last=$mapped
}
if((Map-Code 0)-ne 0 -or (Map-Code 64)-ne 0 -or (Map-Code 1023)-ne 1023){throw 'endpoint failure'}
'curve_review PASS all1024 monotonic bounded endpoints'
"plateau_steps=$plateaus maximum_RAW10_step=$jump distinct_RAW8_codes=$($codes.Count)"
foreach($raw in @(0,63,64,65,68,69,81,86,96,128,192,320,576,577,1022,1023)){
    $mapped=[int](Map-Code $raw)
    "raw=$raw z=$([Math]::Max($raw-64,0)) mapped10=$mapped mapped8=$([int][Math]::Floor($mapped/4))"
}
