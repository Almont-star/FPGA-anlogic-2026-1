# 赛题二基础功能工程：使用教程与阶段计划

> **历史版本说明（2026-10-01 更新）**：本文只对应 2026-09-30 K1-only 检查点，不说明当前源码。新 K2 风格循环、M3 绿色填充、SW1 按键复用、SW4 增强请阅读 [P2 教程](P2_STYLIZATION_USER_GUIDE.md)；新 bit 与本次实测工具/时序见 [验证记录](../md/10_stylization_validation.md)。以下历史板级证据保留，不用旧 bit 验收新功能。

本指南面向已完成短时板级验证的 K1 模式切换工程。这里的“基础功能完成”指摄像头画面、HDMI 显示和 K1 模式选择在用户测试中符合预期；不代表安防报警、长时间稳定性或最终发布验收通过。项目事实与后续进度以 [`md/`](../md/) 为准。

## 1. 本次应使用的版本

| 项目 | 内容 |
|---|---|
| 正式工程 | [`fpga/xt_vision/td_project/camera_to_dsi_display.al`](../fpga/xt_vision/td_project/camera_to_dsi_display.al) |
| 板级检查点 | [`xt_k1_only_20260930.bit`](../fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit) |
| bit 的 SHA-256 | `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F` |
| FPGA / 板卡 | `PH1P35MDG324` / 用户实物 `HX1P35A V1.0` |
| 摄像头 / 显示 | SC500CS MIPI / HDMI |
| 构建源码 | `codex/k1-only-controls`，bit 生成时 HEAD 为 `c0c0b19` |

仓库中有多份历史 bit。测试本阶段功能时只使用表中的 `xt_k1_only_20260930.bit`；`release/` 目前没有本版正式发布文件。P0 工程 `fpga/p0_baseline/` 是只读基线。

此文档合入 GitHub `main` 后，新机器可执行 `git clone https://github.com/Almont-star/FPGA-anlogic-2026-1.git`，进入仓库后运行 `git switch main`、`git pull --ff-only`，再按上表核对文件与哈希。

## 2. 下载到板卡

1. 断电时连接 SC500CS 排线、HDMI 显示器和板载 USB JTAG，确认排线触点方向，再上电。不要把未知设备或 5 V 信号接到 3.3 V GPIO。
2. 在 Windows 打开 BitWriter，点击 **Refresh**，确认下载器出现，器件显示 `PH1P35MDG324`。此前用户机器显示的 Debug Server 为 `AL-LINK-FT (Local Host)`；实际下载器序号以当前界面为准。
3. 将 Mode 设为 **`PROGRAM_SRAM`**，Speed 可用此前成功使用的 **5 MHz**。不要选择 Flash、擦除或固化选项。
4. 点击 **Add**，选择仓库中的：

   ```text
   fpga\xt_vision\board_checkpoints\20260930_k1_only_controls\xt_k1_only_20260930.bit
   ```

   文件对话框若不便逐层进入，可把仓库根目录加上上述相对路径，粘贴到“文件名”。选中 BitWriter 文件表中这一行。
5. 在仓库根目录打开 PowerShell，先核对文件身份：

   ```powershell
   Get-FileHash .\fpga\xt_vision\board_checkpoints\20260930_k1_only_controls\xt_k1_only_20260930.bit -Algorithm SHA256
   ```

   输出应与第 1 节的 SHA-256 完全一致。若器件型号或哈希不符，停止下载。
6. 核对无误后点击 **Run**，观察下载日志和 HDMI 画面。成功日志通常包含 `Chip validation success`、`Downloading succeeded!` 和 `PROGRAM_SRAM success!`。`PROGRAM_SRAM` 断电后失效，不会把本版写入 Flash。保留日志末尾、使用的 bit 路径和一张显示状态行的照片，便于后续复核。

BitWriter 编程由板卡使用者亲自操作；此仓库的文档或脚本不会自动向 FPGA 写入。

## 3. 画面与按键怎么用

K1 每按一次请求下一个模式；RTL 在帧首提交模式，画面随后更新。上电默认 M0。

| 状态行 | 画面 | 说明 |
|---|---|---|
| `M0` | 原彩 | 默认模式 |
| `M1` | 灰度 | 彩色变为灰度 |
| `M2` | 黑白边缘 | 显示边缘结果，并非普通亮度阈值二值化 |
| `M3` | 原彩 | 安防预留模式；本版保持撤防，画面与 M0 相似 |

循环顺序为 `M0 → M1 → M2 → M3 → M0`。`M0` 与 `M3` 画面相似，判断按键顺序应看右上角状态行的 `M` 数字。用户已反馈本版模式选择正确；旧 bit 曾出现首按画面无明显变化，原因尚未单独定位。

KEY2、KEY3、KEY4 在当前版本中没有系统动作。状态行预计保持默认阈值 `P1`、撤防 `A0`、报警次数 `C0000`；用户已确认按下这三键没有可见反应。青蓝色框是固定 ROI，绿色框是红色像素统计得到的目标范围；框的大小和误检率尚未完成专项验收。

## 4. 如何判断本次功能通过

移动或遮挡镜头，确认 HDMI 是实时画面。依次按 K1，检查原彩、灰度、边缘、原彩画面与状态行 `M0/M1/M2/M3` 是否对应；再分别按 KEY2～KEY4，确认没有可见的模式或报警动作。若黑屏、花屏或按键顺序异常，记录 BitWriter 日志、状态行和使用的 bit 哈希；可用已验证的 P0 bit 隔离摄像头/显示链路问题。

目前证据：用户报告 K1 模式选择正确、其余三键无反应；Questa Starter 2024.3 回归 12/12，通过编译 0 errors/0 warnings；Tang Dynasty 6.2.178840 完成综合、布局、布线和 bitgen，setup WNS +6 ps、hold WNS +20 ps、TNS 均为 0，STA coverage 96.12%。本次没有留存 BitWriter 下载日志、逐次状态行数值或长时间运行记录，所以这里记录的是短时基础功能里程碑。

## 5. 从源码继续开发

只打开第 1 节列出的正式 `.al`；`fpga/p0_baseline/` 和 `工程/` 下的历史工程不能作为赛题二开发入口。正式顶层是 `design_top_wrapper`，当前直接接入按键控制、ISP、统计/报警模块以及 HDMI 域 OSD；`vision_app_top.v` 已列入工程文件表，但尚未替代正式顶层中的这些例化。

行为仿真入口为 `fpga/sim/run_questa.ps1`，需在本机提供有效 Questa 许可证文件和 `vlib.exe`、`vlog.exe`、`vsim.exe` 所在目录。例如从仓库根目录执行：

```powershell
& .\fpga\sim\run_questa.ps1 -QuestaBin 'C:\实际安装目录\win64' -LicenseFile 'C:\实际许可证目录\License.dat'
```

脚本编译参考 RTL、应用 RTL 与 12 个 testbench，并逐项运行到 `PASS`；许可证文件不应提交到 Git。板级测试现成 bit 不需要运行仿真或重新编译。若要从源码重建，在 TD 打开正式 `.al`，核对目标器件后依次完成综合、布局、布线、时序检查和 bitgen；重新生成的 bit 应另取文件名与哈希，不得冒充上表已验证检查点。不能把仅有仿真通过的源码直接当作已上板 bit。

## 6. 当前进展与后续安排

| 阶段 | 当前结论 | 下一步与通过条件 |
|---|---|---|
| 基础视频与模式 | 短时板级反馈通过：实时画面、原彩/灰度/边缘、K1 切换；KEY2～KEY4 无动作符合本版设计 | 保存下载日志、各模式的状态行与照片，完成至少 5 分钟连续画面观察 |
| 显示与目标框 | ROI/目标框可见；绿色框范围曾偏大 | 用空场、单个红色目标、目标移出 ROI 的固定场景测试坐标与误检 |
| 安防与其余按键 | 本版持续撤防，报警/LED/蜂鸣器未验收 | 在独立后续分支逐键确认电平和管脚，再逐项恢复布防、清计数、阈值与报警；仿真和板级测试逐项通过 |
| 时序与稳定性 | 本版 setup 余量仅 +6 ps，STA coverage 96.12%；原时钟/DDR 约束核查项仍在 | 复核时钟与被遮蔽例外，提升时序余量，完成 30 分钟运行、断电重启及异常恢复记录 |
| 最终交付 | 当前 bit 是阶段检查点，未进入 `release/` | 需求、时序、引脚、安防与稳定性全部签核后，再制作 release 包和演示材料 |

详细进度、接口与验收条件分别见 [`05_progress.md`](../md/05_progress.md)、[`02_interfaces.md`](../md/02_interfaces.md)、[`09_board_acceptance.md`](../md/09_board_acceptance.md)。
