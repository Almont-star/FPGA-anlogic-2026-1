# 保存、恢复与重新编译

## 保存范围

源码、约束、构建脚本、验证记录和竞赛资料均保存于 GitHub。`资料/` 与 `归档/` 中的压缩包、视频、安装辅助工具、PPTX、7Z、RAR 和录音由 Git LFS 管理。Gowin IDE、驱动、许可证和编译输出不上传。

## 日常保存

在仓库根目录运行：

```powershell
git status --short
git add -A
git diff --cached --stat
git commit -m "填写本次进度"
git push origin main
```

资料新增后先确认它位于对应赛道目录，再执行上述命令。LFS 会自动处理匹配的资料文件。

## 换电脑恢复

在英文路径下安装 Git、Git LFS、PowerShell 7、Gowin V1.9.12.03 和有效许可证：

```powershell
git lfs install
git clone https://github.com/Almont-star/FPGA-gaoyun-2026-1.git FPGA-gaoyun-2026-1
cd FPGA-gaoyun-2026-1
git lfs pull
pwsh -File ./工程/01_高云赛题一/scripts/build-key-led.ps1 -GowinShellPath 'D:/Gowin/IDE/bin/gw_sh.exe'
```

把 Gowin 路径替换为本机实际位置。构建完成后，在输出目录打开 `key_led/key_led.gprj`；下载文件位于 `key_led/impl/pnr/key_led.fs`。旧生成工程可能含绝对路径，换电脑后应重新运行脚本。

## 历史版本

在另一个目录克隆后执行 `git switch --detach <提交编号>`、`git lfs pull`，再重新编译。不要在当前工作目录直接切换历史版本，以免影响正在进行的工程。
