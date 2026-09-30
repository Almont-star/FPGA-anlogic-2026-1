# 星瞳实时视觉系统：队友快速开始

> **P0 历史操作参考。** 赛题二当前基础功能请直接阅读 [P1 基础功能使用教程](P1_BASIC_USER_GUIDE.md)。需求、架构、接口、约束和当前状态以 [`../md/`](../md/) 的项目记忆文件为准。

本指南让队友从 GitHub 克隆后复现 P0 摄像头到 HDMI 画面。赛题二已另有 K1 模式切换的短时板级检查点；其 bit、按键说明和后续计划见上面的 P1 教程。

## 0. 前置条件

- Windows；TangDynasty 6.2.1；按课程/官方渠道配置许可证。
- PH1P35MDG324 开发板、SC500CS 摄像头、HDMI 显示器、下载 USB 线。
- 安装 FTDI `0403:6042` 的驱动：Interface `00` 供 JTAG 使用 WinUSB；Interface `01` 显示为 COM 串口是正常现象。

## 1. 获取仓库

在一个**全英文路径**中执行：

```powershell
git clone https://github.com/Almont-star/FPGA-anlogic-2026-1.git
cd FPGA-anlogic-2026-1
```

不要把仓库放进含中文、空格过多或同步盘的目录。`C:\fpga\FPGA-anlogic-2026-1` 是推荐位置。

## 2. 打开并理解 P0

在 TD 中选择 **File → Open Project**，打开：

```text
fpga\p0_baseline\td_project\camera_to_dsi_display.al
```

如果出现 Project Upgrade，选择 **Ignore**，不要升级 IP。顶层模块为 `design_top_wrapper`。

## 3. P0 JTAG 下载

1. 断电连接摄像头、HDMI、下载 USB；确认摄像头排线方向。
2. 上电后打开 BitWriter。
3. Debug Server 选择本机可用的 `AL-LINK-FT (Local Host)`；点击 Refresh，确认当前下载器与器件 `PH1P35MDG324` 已识别。下载器序号因设备而异，不使用示例序号代替实际结果。
4. Add 以下文件：

   ```text
   release\p0_baseline\p0_camera_to_dsi_display.bit
   ```

5. 模式保持 `PROGRAM_SRAM`，速度可选此前成功使用的 `5 MHz`，选中正确的 bit 行后点击 Run。
6. 成功标志：日志出现 `Chip validation success`、`Downloading succeeded!`、`PROGRAM_SRAM success!`，HDMI 显示实时摄像头画面。

`PROGRAM_SRAM` 断电后自动失效，不会覆盖板上 Flash 中原有程序。未经团队明确决定与 Flash 格式核对，禁止使用 Flash 擦写/烧录功能。

## 4. 当前代码与开发边界

P0 的视频链路为：

```text
SC500CS → MIPI → ISP → video_in → DDR → video_out → hdmi_mixer → hdmi_tx → HDMI
```

P1/P2 的自定义模块位于 `fpga/rtl/app/`。当前正式工程的模式图像处理接在 `isp_top` 内、DDR 写入之前；OSD 位于 `hdmi_mixer` 与 `hdmi_tx` 之间。不要把 P0 的原始链路图当作 P1 现状，也不要随意修改 MIPI、DDR、`hdmi_tx` 或官方时钟 IP。

`fpga/xt_vision` 是赛题二的唯一正式开发工程。当前可用的短时板级检查点是 [`xt_k1_only_20260930.bit`](../fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit)，必须按 [P1 教程](P1_BASIC_USER_GUIDE.md) 核对哈希与 `PROGRAM_SRAM` 后使用。它尚未完成完整赛题和长时稳定性签核，不在 `release/`。

## 5. 阅读顺序与求助信息

按这个顺序熟悉源码：

1. `fpga/p0_baseline/user_source/hdl_source/design_top_wrapper.v`
2. `video_in.v`、`video_out.v`
3. `hdmi_mixer.v`、`hdmi_tx.v`
4. `fpga/rtl/app/xt_video_pipeline_96.v`

遇到问题时，附上 TD 版本、打开的 `.al` 路径、BitWriter 日志末尾、板卡/HDMI 现象和截图。当前状态参见 [`../md/05_progress.md`](../md/05_progress.md)；历史操作细节参见 [当前工程与上板交接指南.md](当前工程与上板交接指南.md)。
