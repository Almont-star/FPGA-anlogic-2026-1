# 保存、恢复与重新编译指南

## 保存了哪些内容

本仓库的 `main` 保存高云参赛工程及资料。每次提交都有唯一提交编号，GitHub 上可通过提交历史查看对应版本。

| 内容 | 保存方式 | 恢复方法 |
| --- | --- | --- |
| Verilog、CST/SDC、Tcl 和 PowerShell 脚本、笔记、来源哈希 | 普通 Git 文件 | 克隆仓库或切换到指定提交 |
| 仓库内 `嵌入式/` 的普通文档、手册和其他资料 | 普通 Git 文件 | 克隆后取得 |
| `嵌入式/` 中的视频、ZIP、EXE、PPTX | Git LFS，目前 25 个文件 | 克隆后执行 `git lfs pull` |
| 已安装的 Gowin EDA 和驱动目录 | 不上传 | 按原始安装包重新安装 |
| 许可证及本机授权配置 | 不上传 | 在目标电脑配置有效许可证 |
| 生成工程、编译日志、时序报告和下载文件 | 留在本地 output，不上传 | 使用恢复后的源码和脚本重新生成 |

本次按键/LED 工程保持 `GW2A-LV55PG484C8/I7`、器件版本 C、顶层 `led_ctrl` 和 20 ns 时钟约束。原始两个 RTL 文件及 CST 的 SHA-256 记录在工作副本的 `source-manifest.json` 中，原资料包未改动。

## 日常保存进度

在英文项目目录 `qianrushi` 中打开 PowerShell 7。仅修改代码或笔记时，直接检查、提交并推送：

```powershell
git status --short
git diff
git add -A
git diff --cached --stat
git commit -m "填写本次进度"
git push origin main
```

如果还修改了仓库旁边的中文资料源目录，先执行下面的同步命令，再执行上述保存命令：

```powershell
pwsh -File ./scripts/sync-materials.ps1
```

同步脚本把资料源完整复制到仓库的 `嵌入式/`，校验 SHA-256 并更新索引。删除、改名后的旧副本只会被提示，需核对后自行处理。不要在准备保存前把许可证等本机私密配置复制到仓库中。

提交保存在本地，`git push` 成功后才同步到 GitHub；LFS 对象也必须上传成功。无变化时不需要重复提交。若推送因远程有新提交而拒绝，先获取并整合远程修改，不使用强制推送覆盖历史。

## 换电脑恢复完整工程

准备 Git、Git LFS、PowerShell 7、Gowin V1.9.12.03 和有效许可证。选择英文工作路径，例如 `D:/FPGA`，避免覆盖现有工程目录。

```powershell
git lfs install
git clone https://github.com/Almont-star/FPGA-gaoyun-2026-1.git qianrushi
cd qianrushi
git lfs pull
git lfs fsck
```

恢复资料需要下载数 GB 文件，确保网络和磁盘空间足够。只有几行 `version`、`oid`、`size` 的文件是 LFS 指针，不是实际视频或压缩包；应先完成 `git lfs pull`。不要依赖网页下载 ZIP 作为完整恢复方式。

在同一 PowerShell 中编译；把下面的路径替换成自己的 Gowin 安装路径：

```powershell
pwsh -File ./scripts/build-key-led.ps1 -GowinShellPath 'D:/Gowin/IDE/bin/gw_sh.exe'
```

若 Gowin 安装在本仓库约定的 `Gowin/Gowin_V1.9.12.03_x64/`，可以省略 `-GowinShellPath`。

编译脚本会打印 `Build artifacts:`，其后的路径是本次输出根目录。每次编译独立保存，之前的结果不会被覆盖：

- 在 Gowin 中打开该输出根目录下的 `key_led/key_led.gprj`，即可查看生成工程。
- 下载文件位于 `key_led/impl/pnr/key_led.fs`。
- 布局布线报告为 `key_led/impl/pnr/key_led.rpt.txt`。
- 时序入口为 `key_led/impl/pnr/key_led.tr.html`，需与同目录的 `_tr_content.html`、`_tr_cata.html` 一起保留。
- `console.log` 记录编译过程；`build-summary.json` 记录配置和下载文件哈希。

旧生成工程中可能有绝对路径，因此搬家后应重新运行脚本，不直接复用旧 `.gprj`。只需仓库内源码即可编译；不要求先把原始资料复制到仓库外。

若继续使用两个并列目录，在仓库旁边没有 `嵌入式` 目录时，将仓库内的整个 `嵌入式` 目录复制过去。已有同名目录时先核对文件，不能直接覆盖。之后把仓库外目录作为日常资料源，通过同步脚本保存回仓库。

## 恢复某次历史版本

为保留当前工作，另外克隆到一个新的英文目录，再选择历史提交：

```powershell
git clone https://github.com/Almont-star/FPGA-gaoyun-2026-1.git qianrushi-history
cd qianrushi-history
git log --oneline
git switch --detach <提交编号>
git lfs pull
```

`<提交编号>` 是占位符，执行前替换为实际编号，不保留尖括号。选择包含本次离线编译脚本的提交，然后按上一节重新编译。更早、尚未包含脚本的提交只能恢复当时的工程内容。

分离 HEAD 适合查看和复现。若要基于该版本继续开发，先执行 `git switch -c recovery-work` 创建一个未使用的新分支，再修改和提交；不直接重写 `main` 历史。

## 恢复验收边界

完整恢复应满足：提交编号正确、LFS 文件下载校验成功、工程从新位置生成非空下载文件、50 MHz 时钟约束生效，内部 Setup/Hold 无违例。

编译通过不等于已通过硬件测试。当前板卡未到货；按键同步、异步复位、板卡实际时钟、引脚、电压和 SSPI 复用仍需核对。现有结果见 [离线编译记录](../notes/2026-09-07_key_led离线编译.md)。
