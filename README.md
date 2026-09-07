# FPGA 竞赛工作区

当前选择高云赛题一：基于 FPGA 的实时姿态控制系统，使用 J280 / GW2A-55 平台，处于参赛准备阶段。

2026-09-07 进度：许可证已获取，Gowin 按键/LED 例程已完成离线综合、布局布线和下载文件生成；板卡尚未到货，未烧录。见 [离线编译记录](notes/2026-09-07_key_led离线编译.md)。

日常从以下位置进入：

- [高云总入口](gowin_candidate/README.md)
- [高云赛题一工程骨架](gowin_candidate/topic_1/README.md)
- [资料索引与同步方式](docs/materials/README.md)
- [阅读与实验笔记](notes/README.md)
- [完整原始资料](嵌入式/00_资料总览.md)
- [保存、恢复与重新编译指南](docs/save-and-restore.md)
- 本地原始资料：`../嵌入式/03_高云赛道_赛题1（候选）/`

## 两个目录的分工

| 目录 | 用途 | GitHub 保存范围 |
| --- | --- | --- |
| `qianrushi/` | 工程代码、实验笔记、资料索引副本 | 工程、Markdown 笔记和索引；本地 EDA、驱动和编译输出不上传 |
| 桌面的 `嵌入式/` | 高云官方/QQ 群原始资料、比赛公共通知 | 完整复制到本仓库的 `嵌入式/`；视频、ZIP、EXE、PPTX 使用 Git LFS 保存 |

桌面两个目录继续并列存放。GitHub 仓库根目录是 `qianrushi`，其中 `嵌入式/` 是资料库的完整上传副本。资料和工程属于同一个比赛项目；资料源文件仍在桌面的 `嵌入式/` 中维护。

`gowin_candidate` 和资料目录中的“候选”是沿用的路径名称；当前已确定高云方向，保留名称以维持已有路径。

## 保存进度

在 `qianrushi` 中运行（PowerShell 7）：

```powershell
pwsh -File ./scripts/sync-materials.ps1
git add -A
git commit -m "填写本次进度"
git push
```

同步脚本复制全部原始资料并校验 SHA256，同时更新 Markdown 索引副本。它不会自动删除旧副本；资料改名或删除后，请核对脚本提示并用 `git rm` 删除仓库中对应的旧文件。工程笔记直接写入 `notes/`。

## 换电脑恢复

安装 Git 和 Git LFS 后，克隆本仓库，在仓库中执行 `git lfs install` 和 `git lfs pull`，取得视频和安装包等完整文件。仅下载网页上的指针文件不能恢复原始大文件。若继续使用两个桌面目录，把仓库内的 `嵌入式/` 复制到仓库旁边即可。

安装并授权 Gowin 后，使用 `scripts/build-key-led.ps1` 从源码重新生成按键/LED 工程及下载文件。逐步命令、历史版本恢复方法及保存范围见 [恢复指南](docs/save-and-restore.md)。

本仓库的 `.gitattributes` 记录 LFS 规则。Gowin EDA 已安装目录、USB 驱动已安装目录和编译临时输出仍由 `.gitignore` 排除，资料库内原始安装包会保存。

2026-09-07 已清理安路、其他赛道归档及下载缓存，详情见 [整理记录](docs/cleanup-2026-09-07.md)。

高云代码骨架继续使用英文路径，避免 EDA、综合脚本和 IP 工具对中文路径兼容性不稳定。
