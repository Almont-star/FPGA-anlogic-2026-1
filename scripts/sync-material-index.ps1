#requires -Version 7.0
[CmdletBinding()]
param([string]$MaterialsRoot = (Join-Path $PSScriptRoot '../../嵌入式'))

$ErrorActionPreference = 'Stop'
$sourceRoot = (Resolve-Path -LiteralPath $MaterialsRoot).Path.TrimEnd('\', '/')
$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$snapshotRoot = Join-Path $repoRoot 'docs/materials/snapshot'
$gowinRoot = Join-Path $sourceRoot '03_高云赛道_赛题1（候选）'
if (-not (Test-Path -LiteralPath $gowinRoot -PathType Container)) {
    throw "Missing Gowin material directory: $gowinRoot"
}

function Get-MaterialMarkdown([string]$Directory) {
    foreach ($item in Get-ChildItem -LiteralPath $Directory -Force | Sort-Object Name) {
        if ($item.Name.StartsWith('.') -or
            ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { continue }
        if ($item.PSIsContainer) {
            if ($item.Name -in @('node_modules', '98_下载过程缓存', '_未完成下载', '99_重复文件（可删除）')) { continue }
            Get-MaterialMarkdown $item.FullName
        } elseif ($item.Extension -eq '.md') {
            $item
        }
    }
}

$sourceFiles = @(
    Get-ChildItem -LiteralPath $sourceRoot -File -Filter '*.md'
    Get-MaterialMarkdown $gowinRoot
    $commonReadme = Join-Path $sourceRoot '_archive/README.md'
    if (Test-Path -LiteralPath $commonReadme -PathType Leaf) { Get-Item -LiteralPath $commonReadme }
)
$copiedPaths = @()
foreach ($file in $sourceFiles) {
    if ($file.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
    $relative = [IO.Path]::GetRelativePath($sourceRoot, $file.FullName)
    $destination = [IO.Path]::GetFullPath((Join-Path $snapshotRoot $relative))
    if (-not $destination.StartsWith($snapshotRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Destination outside snapshot directory: $destination"
    }
    $null = New-Item -ItemType Directory -Force -Path (Split-Path $destination -Parent)
    Copy-Item -LiteralPath $file.FullName -Destination $destination -Force
    if ((Get-FileHash -LiteralPath $file.FullName).Hash -ne (Get-FileHash -LiteralPath $destination).Hash) {
        throw "Copy verification failed: $relative"
    }
    $copiedPaths += $destination
}

Get-ChildItem -LiteralPath $snapshotRoot -Recurse -File -Filter '*.md' | Where-Object {
    $_.FullName -notin $copiedPaths
} | ForEach-Object {
    Write-Warning "Source was removed or renamed; review old snapshot manually: $($_.FullName)"
}
Write-Output "Synced and hash-verified $($copiedPaths.Count) Markdown files. Original assets remain local."
