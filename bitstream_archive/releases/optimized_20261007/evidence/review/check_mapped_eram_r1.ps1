param([ValidateSet('optimized17')][string]$Candidate)
$ErrorActionPreference='Stop'
if(!$Candidate){throw 'Candidate is required'}
$source=Join-Path $PSScriptRoot "mapped_${Candidate}_r1.v"
$result=Join-Path $PSScriptRoot "ram_verified_${Candidate}_r1.json"
if(Test-Path -LiteralPath $result){throw 'Audit output already exists'}
$batch=Split-Path $PSScriptRoot -Parent
$caseRoot=Join-Path $batch $Candidate
$synRoot=Join-Path $caseRoot "fpga/xt_vision/td_project/chroma_${Candidate}_r1/syn_1"
$inputPaths=@($source,(Join-Path $PSScriptRoot 'export_gate_r1.tcl'),
    (Join-Path $PSScriptRoot 'export_gate_r1.log'),
    (Join-Path $caseRoot 'fpga/rtl/app/xt_chroma_denoise_hdmi.v'),
    (Join-Path $synRoot 'camera_to_dsi_display_gate.db'),$PSCommandPath)
$inputs=@($inputPaths|ForEach-Object{
    $item=Get-Item -LiteralPath $_
    [pscustomobject]@{Path=$item.FullName;SHA256=(Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash}
})
$exportLog=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'export_gate_r1.log') -Raw
if($exportLog -match '(?im)\b(?:ERROR|FATAL)\s*:|^\s*(?:ERROR|FATAL)\b'){throw 'Export tool error'}
if($exportLog -notmatch "CHROMA_GATE_EXPORT_PASS $Candidate r1"){
    throw 'Export completion marker missing'
}
$hash=(Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
$text=Get-Content -LiteralPath $source -Raw
$blocks=[regex]::Matches($text,'(?s)PH1P_PHY_ERAM_V2\s*#\((?<params>.*?)\)\s+(?<name>\\[^\s]+)\s+\((?<ports>.*?)\);')
$core=@($blocks|Where-Object{$_.Groups['name'].Value -like '*u_xt_chroma_denoise/*'})
$rows=@($core|Where-Object{$_.Groups['ports'].Value -match '\.doa(?:_extra)?\([^;]*row1_read'})
$row2=@($core|Where-Object{$_.Groups['ports'].Value -match '\.dob(?:_extra)?\([^;]*row2_read'})
$ring=@($core|Where-Object{$_.Groups['ports'].Value -match '\.dob(?:_extra)?\([^;]*raw_read'})
if($rows.Count -ne 3 -or $core.Count -ne 9){throw 'Unexpected chroma ERAM count'}
if($row2.Count -ne 3 -or $ring.Count -ne 3){throw 'Unexpected row2/ring ERAM count'}
$rowItems=@()
$coverage=@{}
foreach($block in $rows){
    $params=@{}
    foreach($m in [regex]::Matches($block.Groups['params'].Value,'\.(?<key>\w+)\("(?<value>[^"]+)"\)')){
        $params[$m.Groups['key'].Value]=$m.Groups['value'].Value
    }
    foreach($key in @('REGMODE_A','REGMODE_B')){if($params[$key] -ne 'NOREG'){throw 'Unexpected output-register mode'}}
    if($params['WRITEMODE_A'] -ne 'READBEFOREWRITE' -or $params['MODE'] -ne 'DP20K'){
        throw 'Same-port read-first configuration not found'
    }
    if($params['CSB2'] -ne '0' -or $params['WEBMUX'] -ne '0' -or $params['OCEBMUX'] -ne '0'){
        throw 'Row1 port B is not disabled'
    }
    if($params['CSA0'] -ne '1' -or $params['CSA1'] -ne '1' -or
       $params['CSA2'] -ne 'SIG' -or $params['CLKAMUX'] -ne 'SIG'){
        throw 'Unexpected port-A clock/chip-select mode'
    }
    $ports=$block.Groups['ports'].Value
    if($ports -notmatch '\.addra\([^\r\n]*\\u_xt_chroma_denoise/x_now' -or
       $ports -notmatch '\.clka\(\\u_hdmi_mixer/I_clk\s*\)' -or
       $ports -notmatch '\.wea\(\\u_xt_chroma_denoise/row1_n\s*\)' -or
       $ports -notmatch '\.csa\(\{\\u_xt_chroma_denoise/row1_n\s*,' -or
       $ports -notmatch '\.dia\([^\r\n]*\\u_xt_chroma_denoise/I_video_data'){
        throw 'Row1 port-A connectivity differs from the expected shared-address read/write'
    }
    if($ports -match '\.(?:addrb|clkb|dob|web)\('){throw 'Unexpected active port B connectivity'}
    $address=[regex]::Match($ports,'\.addra\((?<expr>[^\r\n]+)\)').Groups['expr'].Value -replace '\s',''
    $expectedAddress=if($params['DATA_WIDTH_A'] -eq '10'){
        '{\u_xt_chroma_denoise/x_now,3''b111}'
    }elseif($params['DATA_WIDTH_A'] -eq '5'){
        '{1''b0,\u_xt_chroma_denoise/x_now,2''b11}'
    }else{throw 'Unexpected row1 physical width'}
    if($address -cne $expectedAddress){throw 'Physical address encoding differs from the expected x_now mapping'}
    foreach($pair in @(@('dia','doa'),@('dia_extra','doa_extra'))){
        $inputMatch=[regex]::Match($ports,"\.$($pair[0])\((?<expr>[^\r\n]+)\)")
        $outputMatch=[regex]::Match($ports,"\.$($pair[1])\((?<expr>[^\r\n]+)\)")
        if($inputMatch.Success -ne $outputMatch.Success){throw 'RAM data/extra port pair mismatch'}
        if($inputMatch.Success){
            $inExpr=$inputMatch.Groups['expr'].Value -replace 'open_n\d+','OPEN' -replace '\\u_xt_chroma_denoise/I_video_data','DATA' -replace '\s',''
            $outExpr=$outputMatch.Groups['expr'].Value -replace 'open_n\d+','OPEN' -replace '\\u_xt_chroma_denoise/row1_read','DATA' -replace '\s',''
            if($inExpr -cne $outExpr){throw 'Input-to-output row1 bit ordering is not identical'}
        }
    }
    foreach($m in [regex]::Matches($ports,'\\u_xt_chroma_denoise/row1_read\s+\[(?<high>\d+)(?::(?<low>\d+))?\]')){
        $high=[int]$m.Groups['high'].Value
        $low=if($m.Groups['low'].Success){[int]$m.Groups['low'].Value}else{$high}
        for($bit=$low;$bit -le $high;$bit++){$coverage[$bit]=$true}
    }
    $rowItems+=[pscustomobject]@{Name=$block.Groups['name'].Value;Parameters=$params;Ports=$ports.Trim()}
}
if($coverage.Count -ne 24){throw 'Mapped output does not cover exactly all 24 row1 bits'}
foreach($bit in 0..23){if(!$coverage.ContainsKey($bit)){throw 'Missing row1 output bit'}}
# Expand physical data-port vectors so merged output ranges can be compared to
# separate input fields, including the ring's eligibility/VS/DE metadata.
function Expr($ports,$port) {
    [regex]::Match($ports,'\.'+$port+'\((?<expr>[^\r\n]+)\)').Groups['expr'].Value
}
function Expand($expr,$family) {
    $expr=$expr -replace ('\\u_xt_chroma_denoise/'+[regex]::Escape($family)),'DATA'
    if($family -eq 'delay_ring_b'){
        $expr=$expr -replace '\\u_xt_chroma_denoise/eligible_now\s*','DATA[27]'
        $expr=$expr -replace '\\u_xt_chroma_denoise/I_video_vsync\s*','DATA[26]'
        $expr=$expr -replace '\\u_xt_chroma_denoise/I_video_hsync\s*','DATA[25]'
        $expr=$expr -replace '\\u_xt_chroma_denoise/I_video_de\s*','DATA[24]'
    }
    @([regex]::Matches($expr,'open_n\d+|DATA\s*\[(?<hi>\d+)(?::(?<lo>\d+))?\]')|ForEach-Object {
        if($_.Value -like 'open_n*'){'OPEN'}
        else{
            $hi=[int]$_.Groups['hi'].Value
            $lo=if($_.Groups['lo'].Success){[int]$_.Groups['lo'].Value}else{$hi}
            foreach($bit in $hi..$lo){"DATA[$bit]"}
        }
    })
}
$otherItems=@();$ringReadAddress=$null
foreach($group in @(@{Kind='row2';Blocks=$row2;In='row1_read';Out='row2_read';Bits=24},
                    @{Kind='ring';Blocks=$ring;In='delay_ring_b';Out='raw_read';Bits=28})){
    $seen=@{}
    foreach($block in $group.Blocks){
        $params=@{}
        foreach($m in [regex]::Matches($block.Groups['params'].Value,'\.(?<key>\w+)\("(?<value>[^"]+)"\)')){$params[$m.Groups['key'].Value]=$m.Groups['value'].Value}
        $ports=$block.Groups['ports'].Value
        foreach($pair in @(@('MODE','DP20K'),@('REGMODE_A','NOREG'),@('REGMODE_B','NOREG'),
                          @('WEAMUX','1'),@('WEBMUX','0'),@('WRITEMODE_A','NORMAL'),@('WRITEMODE_B','NORMAL'),
                          @('CLKAMUX','SIG'),@('CLKBMUX','SIG'))){
            if($params[$pair[0]] -ne $pair[1]){throw "Unexpected $($group.Kind) mode $($pair[0])"}
        }
        foreach($port in @('clka','clkb')){if((Expr $ports $port)-notmatch'^\\u_hdmi_mixer/I_clk\s*$'){throw 'Unexpected RAM clock'}}
        if($ports -match '\.(?:wea|web|doa|doa_extra|dib|dib_extra)\('){throw 'Unexpected row2/ring port connection'}
        $a=(Expr $ports 'addra') -replace '\s','';$b=(Expr $ports 'addrb') -replace '\s',''
        if($group.Kind -eq 'row2'){
            $suffix=if($params.DATA_WIDTH_A -eq '10'){",3'b111}"}elseif($params.DATA_WIDTH_A -eq '5'){",2'b11}"}else{throw 'Unsupported row2 width'}
            $prefix=if($params.DATA_WIDTH_A -eq '5'){"{1'b0,"}else{'{'}
            if($a-cne($prefix+'\u_xt_chroma_denoise/read_x'+$suffix) -or $b-cne($prefix+'\u_xt_chroma_denoise/x_now'+$suffix)){throw 'Row2 addresses differ'}
            foreach($pair in @(@('CSA2','SIG'),@('CSB2','SIG'))){if($params[$pair[0]] -ne $pair[1]){throw 'Row2 CS mode differs'}}
            if((Expr $ports 'csa')-notmatch'^\{\\u_xt_chroma_denoise/row2_n\s*,' -or (Expr $ports 'csb')-notmatch'^\{\\u_xt_chroma_denoise/row1_n\s*,'){throw 'Row2 CS enables differ'}
        }else{
            if($params.DATA_WIDTH_A -ne '10' -or $a-cne"{\u_xt_chroma_denoise/ring_ptr,3'b111}"){throw 'Ring write address differs'}
            foreach($port in @('CSA0','CSA1','CSA2','CSB0','CSB1','CSB2')){if($params[$port] -ne '1'){throw 'Ring CS not always enabled'}}
            if($b-notmatch'\\u_xt_chroma_denoise/ring_next' -or $b-notmatch",3'b111\}$"){throw 'Ring read address lacks next-address encoding'}
            if($null-eq$ringReadAddress){$ringReadAddress=$b}elseif($b-cne$ringReadAddress){throw 'Ring blocks use different read-address vectors'}
        }
        foreach($pair in @(@('dia','dob'),@('dia_extra','dob_extra'))){
            $aa=Expand (Expr $ports $pair[0]) $group.In;$bb=Expand (Expr $ports $pair[1]) $group.Out
            if($aa.Count-ne$bb.Count -or (($aa-join'|')-cne($bb-join'|'))){throw "$($group.Kind) physical data bit order differs"}
            foreach($bitName in $bb){if($bitName -match '^DATA\[(\d+)\]$'){if($seen.ContainsKey([int]$Matches[1])){throw 'Duplicate mapped data bit'};$seen[[int]$Matches[1]]=$true}}
        }
        $otherItems+=[pscustomobject]@{Kind=$group.Kind;Name=$block.Groups['name'].Value;Parameters=$params;Ports=$ports.Trim()}
    }
    $expected=if($group.Kind -eq 'ring'){@(0..24)+@(26,27)}else{@(0..23)}
    if($seen.Count-ne$expected.Count){throw 'Unexpected mapped live-bit count'}
    foreach($bit in $expected){if(!$seen.ContainsKey($bit)){throw 'Missing live mapped bit'}}
}
if((Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ne $hash){throw 'Netlist changed during review'}
foreach($item in $inputs){if((Get-FileHash -LiteralPath $item.Path -Algorithm SHA256).Hash -ne $item.SHA256){throw "Audit input changed: $($item.Path)"}}
[ordered]@{
    Candidate=$Candidate;BuildTag="chroma_${Candidate}_r1";
    Result='PASS';ReadFirstVerified=$true;MappedSamePortReadFirst=$true;OfficialPrimitiveDynamicSimulation=$false;
    Method='Static same-port-A physical READBEFOREWRITE configuration, disabled port B, complete 24-bit identical data ordering, exact address/clock/WE/CS connectivity';
    Inputs=$inputs;
    Netlist=[pscustomobject]@{Path=$source;SHA256=$hash};
    ChromaERAMCount=$core.Count;Row1ERAMCount=$rows.Count;Row2ERAMCount=$row2.Count;RingERAMCount=$ring.Count;Row1OutputBits=@(0..23);
    Row1=$rowItems;Row2AndRing=$otherItems;RingLiveOutputBits=@(0..24)+@(26,27);
    RingHsyncBit25OptimizedAway=$true;RingReadAddressEncoding=$ringReadAddress;
    Scope='Static TD gate-netlist configuration and connectivity: row1 same-port read-first; row2/ring separate read/write addresses and ordered live bits. Ring next-address aliases not independently Boolean-equivalence proved here; no official encrypted primitive dynamic simulation';
    CheckedUtc=[DateTime]::UtcNow.ToString('o')
}|ConvertTo-Json -Depth 8|Set-Content -LiteralPath $result
Write-Output "Mapped ERAM static configuration PASS: $Candidate, 3 row1 blocks, 24 bits, same-port READBEFOREWRITE"
