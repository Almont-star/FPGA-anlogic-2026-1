#requires -Version 7.0
[CmdletBinding()]
param([string]$MaterialsRoot = (Join-Path $PSScriptRoot '../../嵌入式'))

$ErrorActionPreference = 'Stop'
$sourceRoot = (Resolve-Path -LiteralPath $MaterialsRoot).Path.TrimEnd('\', '/')
$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$destinationRoot = Join-Path $repoRoot '嵌入式'
if ($sourceRoot -eq $destinationRoot -or $sourceRoot.StartsWith($destinationRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Source must be the separate material library, not the repository copy.'
}
if (-not (Test-Path -LiteralPath (Join-Path $sourceRoot '00_资料总览.md') -PathType Leaf)) {
    throw "Material overview not found: $sourceRoot"
}
$items = @(Get-ChildItem -LiteralPath $sourceRoot -Recurse -Force)
if ($items | Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint }) {
    throw 'Material library contains a link or junction; inspect before copying.'
}
if ($items | Where-Object Name -EQ '.git') { throw 'Nested Git metadata must not be copied.' }
$files = @($items | Where-Object { -not $_.PSIsContainer })
$copied = @()
foreach ($file in $files) {
    $relative = [IO.Path]::GetRelativePath($sourceRoot, $file.FullName)
    $destination = [IO.Path]::GetFullPath((Join-Path $destinationRoot $relative))
    if (-not $destination.StartsWith($destinationRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw "Destination outside material copy: $destination"
    }
    $null = New-Item -ItemType Directory -Force -Path (Split-Path $destination -Parent)
    $sourceHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    $existingHash = if (Test-Path -LiteralPath $destination -PathType Leaf) {
        (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash
    } else { $null }
    if ($existingHash -ne $sourceHash) {
        Copy-Item -LiteralPath $file.FullName -Destination $destination -Force
        if ((Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash -ne $sourceHash) {
            throw "Copy verification failed: $relative"
        }
    }
    $copied += $destination
}
Get-ChildItem -LiteralPath $destinationRoot -Recurse -File -Force | Where-Object {
    $_.FullName -notin $copied
} | ForEach-Object { Write-Warning "Source removed or renamed; review old repository copy: $($_.FullName)" }
& (Join-Path $PSScriptRoot 'sync-material-index.ps1') -MaterialsRoot $sourceRoot
Write-Output "Copied and SHA256-verified $($files.Count) material files. Review git status, commit, then push."
