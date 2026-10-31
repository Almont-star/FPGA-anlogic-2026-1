param(
 [string]$TDHome = 'D:\Anlogic\TD_6.2.1_SP1_6.2.178.840',
 [ValidatePattern('^[A-Za-z0-9_-]+$')][string]$BuildTag = 'b_board_r9_opt_release'
)
$ErrorActionPreference = 'Stop'
# Read the placed-and-routed DATABASE only; no new synthesis/bit, no board access.
$root = Split-Path $PSScriptRoot -Parent
$db = Join-Path $root "build\td\$BuildTag\phy_1\camera_to_dsi_display_pr.db"
if (!(Test-Path -LiteralPath $db)) { throw 'Routed database is missing.' }
$out = Join-Path $root "evidence\td\$BuildTag\postroute"
New-Item -ItemType Directory -Path $out -Force | Out-Null
$f = $out.Replace('\','/')
$d = $db.Replace('\','/')
$tcl = @"
import_device ph1_35p.db -package PH1P35MDG324 -speed 3
import_db {$d}
puts "REQ1=[get_regs {bridge/req_sync1}]"
puts "REQ2=[get_regs {bridge/req_sync2}]"
puts "ACK1=[get_regs {bridge/ack_sync1}]"
puts "ACK2=[get_regs {bridge/ack_sync2}]"
puts "UART1=[get_regs {soc/uart/rx1}]"
puts "UART2=[get_regs {soc/uart/rx2}]"
puts "CALIB1=[get_regs {calib_pipe[0]}]"
puts "CALIB2=[get_regs {calib_pipe[1]}]"
update_timing
report_timing_path -from [get_regs {bridge/req_sync1}] -to [get_regs {bridge/req_sync2}] -file {$f/req_sync.timing}
report_timing_path -from [get_regs {bridge/ack_sync1}] -to [get_regs {bridge/ack_sync2}] -file {$f/ack_sync.timing}
report_timing_path -from [get_regs {soc/uart/rx1}] -to [get_regs {soc/uart/rx2}] -file {$f/uart_sync.timing}
report_timing_path -from [get_regs {calib_pipe[0]}] -to [get_regs {calib_pipe[1]}] -file {$f/calib_sync.timing}
report_timing_path -from [get_regs {bridge/drst[0]}] -to [get_regs {bridge/drst[1]}] -file {$f/ddr_reset_sync.timing}
report_timing_path -from [get_regs {bridge/crst[0]}] -to [get_regs {bridge/crst[1]}] -file {$f/cpu_reset_sync.timing}
report_timing_ignored -file {$f/ignored.timing}
report_clock_intersection -file {$f/clock_intersection.timing}
check_timing -verbose -file {$f/check.timing}
exit
"@
$file = Join-Path $out 'audit.tcl'
[IO.File]::WriteAllText($file, $tcl, [Text.UTF8Encoding]::new($false))
Push-Location $out
try {
 & (Join-Path $TDHome 'bin\td_commands_prompt.exe') $file.Replace('\','/') 2>&1 | Tee-Object -FilePath (Join-Path $out 'console.log')
 if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath (Join-Path $out 'console.log') -Pattern 'ERROR:|CRITICAL-WARNING:|couldn.t read file|No (clocks|nets|cells|regs|pins|ports) matched' -Quiet)) { throw 'Post-route audit failed; inspect console.log.' }
 foreach ($report in @('req_sync.timing','ack_sync.timing','uart_sync.timing','calib_sync.timing','ddr_reset_sync.timing','cpu_reset_sync.timing','ignored.timing','clock_intersection.timing','check.timing')) {
  if (!(Test-Path -LiteralPath (Join-Path $out $report))) { throw "Missing audit report: $report" }
 }
} finally { Pop-Location }
Write-Output "Database audit reports: $out. This is NOT full STA signoff or a board test."
