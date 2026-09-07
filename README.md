# FPGA 竞赛工作区

当前选择高云赛题一：基于 FPGA 的实时姿态控制系统，使用 J280 / GW2A-55 平台，处于参赛准备阶段。

日常从以下位置进入：

- [高云总入口](gowin_candidate/README.md)
- [高云赛题一工程骨架](gowin_candidate/topic_1/README.md)
- [资料索引与同步方式](docs/materials/README.md)
- [阅读与实验笔记](notes/README.md)
- 本地原始资料：`../嵌入式/03_高云赛道_赛题1（候选）/`

## 两个目录的分工

| 目录 | 用途 | GitHub 保存范围 |
| --- | --- | --- |
| `qianrushi/` | 工程代码、实验笔记、资料索引副本 | 工程、Markdown 笔记和索引；本地 EDA、驱动和编译输出不上传 |
| `嵌入式/` | 高云官方/QQ 群原始资料、比赛公共通知 | 通过同步脚本复制 Markdown 索引和笔记；PDF、视频、安装包、压缩包等原始资料只保存在本地 |

两个目录继续并列存放。GitHub 仓库根目录是 `qianrushi`；克隆仓库不会自动恢复本地原始资料。原始资料应另行备份到移动硬盘或个人网盘。

`gowin_candidate` 和资料目录中的“候选”是沿用的路径名称；当前已确定高云方向，保留名称以维持已有路径。

## 保存进度

在 `qianrushi` 中运行（PowerShell 7）：

```powershell
pwsh -File ./scripts/sync-material-index.ps1
git add -A
git commit -m "填写本次进度"
git push
```

同步脚本只复制资料库中的 Markdown，新增或修改的索引需运行脚本后再提交。工程笔记直接写入 `notes/`。

2026-09-07 已清理安路、其他赛道归档及下载缓存，详情见 [整理记录](docs/cleanup-2026-09-07.md)。

高云代码骨架继续使用英文路径，避免 EDA、综合脚本和 IP 工具对中文路径兼容性不稳定。
