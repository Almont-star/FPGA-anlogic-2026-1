# FPGA 竞赛工作区

当前选择高云赛题一：基于 FPGA 的实时姿态控制系统，使用 J280 / GW2A-55 平台，处于参赛准备阶段。

2026-09-07 进度：许可证已获取，Gowin 按键/LED 例程已完成离线综合、布局布线和下载文件生成；板卡尚未到货，未烧录。见 [离线编译记录](notes/2026-09-07_key_led离线编译.md)。

日常从以下位置进入：

- [高云总入口](gowin_candidate/README.md)
- [高云赛题一工程骨架](gowin_candidate/topic_1/README.md)
- [资料索引与同步方式](docs/materials/README.md)
- [阅读与实验笔记](notes/README.md)
- [原始资料导航](嵌入式/00_资料总览.md)
- [本地大文件与资料包提示](docs/materials/local-only-files.md)
- [保存、恢复与重新编译指南](docs/save-and-restore.md)
- 本地原始资料：`../嵌入式/03_高云赛道_赛题1（候选）/`

## 两个目录的分工

| 目录 | 用途 | GitHub 保存范围 |
| --- | --- | --- |
| `qianrushi/` | 工程代码、实验笔记、资料索引副本 | 工程、Markdown 笔记和索引；本地 EDA、驱动和编译输出不上传 |
| 桌面的 `嵌入式/` | 高云官方/QQ 群原始资料、比赛公共通知 | 普通资料复制到仓库；MP4、ZIP、EXE、PPTX 只保留本地，仓库保存路径、大小和哈希提示 |

桌面两个目录继续并列存放。GitHub 仓库根目录是 `qianrushi`，其中 `嵌入式/` 保存普通资料副本。资料源文件仍在桌面的 `嵌入式/` 中维护；大文件需另行本地备份。

`gowin_candidate` 和资料目录中的“候选”是沿用的路径名称；当前已确定高云方向，保留名称以维持已有路径。

## 保存进度

在 `qianrushi` 中运行（PowerShell 7）：

```powershell
pwsh -File ./scripts/sync-materials.ps1
git add -A
git commit -m "填写本次进度"
git push origin HEAD:main
```

同步脚本复制普通资料并校验 SHA256，同时更新 Markdown 索引和本地大文件清单。MP4、ZIP、EXE、PPTX 不再复制上传；已有本地副本保留且被忽略。它不会自动删除旧副本；资料改名或删除后请核对提示。工程笔记直接写入 `notes/`。推送命令将当前分支提交正常推送到 main，不会强制覆盖远程历史。

## 换电脑恢复

克隆当前 main 即可取得工程、普通资料和大文件提示；当前版本无需 `git lfs pull`。视频、安装包等按 [本地文件清单](docs/materials/local-only-files.md) 从自己的备份恢复。若继续使用两个桌面目录，可将仓库内普通资料复制到仓库旁边，再补齐本地大文件；已有同名目录时先核对，不直接覆盖。

安装并授权 Gowin 后，使用 `scripts/build-key-led.ps1` 从源码重新生成按键/LED 工程及下载文件。逐步命令、历史版本恢复方法及保存范围见 [恢复指南](docs/save-and-restore.md)。

Gowin EDA 已安装目录、驱动、编译输出和资料库中的 MP4、ZIP、EXE、PPTX 由 `.gitignore` 排除。此前上传过的 LFS 文件仍可能存在于历史中，本次取消当前版本跟踪，不改写历史。

2026-09-07 已清理安路、其他赛道归档及下载缓存，详情见 [整理记录](docs/cleanup-2026-09-07.md)。

高云代码骨架继续使用英文路径，避免 EDA、综合脚本和 IP 工具对中文路径兼容性不稳定。
