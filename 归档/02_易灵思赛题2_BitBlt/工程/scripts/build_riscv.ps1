param([string]$ToolchainBin='C:\Users\35087\Desktop\FPGA-local-tools\Efinity\efinity-riscv-ide-2026.1\toolchain\bin')
$root=Split-Path -Parent $PSScriptRoot;$gcc=Join-Path $ToolchainBin 'riscv-none-elf-gcc.exe';$out=Join-Path $root 'build\riscv'
New-Item -ItemType Directory -Force -Path $out | Out-Null
foreach($file in 'bitblt_full_driver.c','bitblt_demo.c','asset_loader.c'){
  & $gcc -march=rv32im -mabi=ilp32 -ffreestanding -Wall -Wextra -Werror -O2 -I (Join-Path $root 'sw') -c (Join-Path $root "sw\$file") -o (Join-Path $out ($file -replace '.c','.o'))
  if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
}
Write-Host "RISC-V source compilation passed: $out"
