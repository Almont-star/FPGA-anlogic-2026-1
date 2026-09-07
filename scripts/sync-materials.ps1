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
$localOnlyExtensions = @('.mp4', '.zip', '.exe', '.pptx')
$privateExtensions = @('.lic', '.key')
$localOnlyRecords = @()
$copied = @()
foreach ($file in $files) {
    if ($file.Extension.ToLowerInvariant() -in $privateExtensions) { continue }
    $relative = [IO.Path]::GetRelativePath($sourceRoot, $file.FullName)
    $destination = [IO.Path]::GetFullPath((Join-Path $destinationRoot $relative))
    if (-not $destination.StartsWith($destinationRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw "Destination outside material copy: $destination"
    }
    $sourceHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    if ($file.Extension.ToLowerInvariant() -in $localOnlyExtensions) {
        $localOnlyRecords += [pscustomobject]@{
            path=('嵌入式/' + $relative.Replace('\', '/'))
            bytes=$file.Length
            sha256=$sourceHash.ToLowerInvariant()
        }
        continue
    }
    $null = New-Item -ItemType Directory -Force -Path (Split-Path $destination -Parent)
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
    $_.FullName -notin $copied -and $_.Extension.ToLowerInvariant() -notin $localOnlyExtensions -and $_.Extension.ToLowerInvariant() -notin $privateExtensions
} | ForEach-Object { Write-Warning "Source removed or renamed; review old repository copy: $($_.FullName)" }
& (Join-Path $PSScriptRoot 'sync-material-index.ps1') -MaterialsRoot $sourceRoot
$inventory = @(
    '# 本地大文件与资料包提示'
    ''
    '当前策略：下列 MP4、ZIP、EXE、PPTX 只保留本地文件，GitHub 当前版本仅保存此清单，不再使用 Git LFS 跟踪它们。包括此前以 LFS 保存的较小同类资料包。'
    ''
    '本地来源：仓库旁边的 `嵌入式/` 资料源目录。整理时已有的仓库内同路径副本也保留在电脑上，并由 `.gitignore` 忽略。'
    ''
    '换电脑时从自己的备份或原官方/比赛群来源取得文件，按下方路径放回资料源目录，并核对字节数与 SHA-256。文件名中的日期和分类用于寻找原批次；本清单不表示文件已在 GitHub 备份。'
    ''
    '历史提交中的 LFS 指针及已上传对象可能仍然存在；本次只修改当前版本，不改写历史，也不声称已清除历史占用。当前工程编译不需要下载这些文件。'
    ''
    '| 资料路径（相对工作区父目录，也对应仓库内原路径） | 字节数 | SHA-256 |'
    '| --- | ---: | --- |'
)
foreach ($record in $localOnlyRecords | Sort-Object path) {
    $inventory += ('| `{0}` | {1} | `{2}` |' -f $record.path, $record.bytes, $record.sha256)
}
$inventoryPath = Join-Path $repoRoot 'docs/materials/local-only-files.md'
$inventory | Set-Content -LiteralPath $inventoryPath -Encoding utf8
$policyNotice = '> 当前保存策略（2026-09-07 更新）：MP4、ZIP、EXE、PPTX 仅保留本地，GitHub 当前版本只保存文件提示；下文关于完整上传或 LFS 下载的旧说明已被此策略取代。详见仓库 docs/materials/local-only-files.md。'
foreach ($overview in @((Join-Path $destinationRoot '00_资料总览.md'), (Join-Path $repoRoot 'docs/materials/snapshot/00_资料总览.md'))) {
    if (Test-Path -LiteralPath $overview) {
        $content = [IO.File]::ReadAllText($overview)
        if (-not $content.StartsWith($policyNotice)) {
            [IO.File]::WriteAllText($overview, $policyNotice + "`n`n" + $content, [Text.UTF8Encoding]::new($false))
        }
    }
}
Write-Output "Copied and SHA256-verified $($copied.Count) files; retained hints for $($localOnlyRecords.Count) local-only packages. No large-file payloads copied."
