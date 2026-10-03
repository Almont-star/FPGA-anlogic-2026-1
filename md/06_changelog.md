# 06 Changelog — 变更记录

## 2026-10-03 — 亮度曲线左右对照诊断候选

- 用户报告 P0 与 K1-only 在人眼已觉明亮的环境中均偏暗。独立分支 `codex/brightness-diagnostic` 在 HDMI OSD 像素末端新增左右对照：左半保持原样、右半施加近似 sRGB 曲线、中央白线；不改变摄像头曝光/增益、目标统计路径、K1 与 KEY2/3/4 逻辑。
- 新增 `tb_brightness_compare`，Questa Starter 2024.3 全量 13/13 通过，编译 0 errors/0 warnings；TD 6.2.178840 综合、布局、布线、bitgen 完成，setup +40 ps、hold +20 ps，TNS 0、0 违例端点，STA coverage 96.13%。候选 bit SHA-256 `3B5B5430AA69966B1732F8D99F6C5981B40A042B13EEC0AB5F4050E3ABC39294`，详见 `fpga/xt_vision/board_checkpoints/20261003_brightness_compare/README.md`。
- 此候选尚未上板，未写 FPGA SRAM 或 Flash，未替代 2026-09-30 K1-only 基础功能检查点；等待用户同帧左右板测证据后再决定是否纳入正式工程。

## 2026-09-23 — P1 模式切换板级反馈与修复候选

- 用户用 18:55 的正式 P1 bit 观察到摄像头实时视频、Logo、状态行和 ROI 框正常；KEY1 使 M0/M1/M2 数字切换，但红色物体在 M1/M2 仍保持红色，灰度/边缘板级测试未通过。
- `video_mode_mux_96` 原先仅在帧首与有效像素同时到达时更新模式。AWB 帧首可能独立于有效像素；定向仿真先复现灰度输出失败，改为帧首脉冲更新模式后通过。Questa Starter 2024.3 全量 12/12 通过，vlog 0 errors、0 warnings。
- 正式 TD 6.2.178840 重跑综合、布局布线和 bitgen：setup +3 ps、hold +20 ps，TNS 0、0 FEP，STA coverage 96.12%，slices 16622/21216。模式修复候选 bit SHA-256 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`，尚未上板。时序余量很小，保留原约束风险；本任务未操作板卡。

## 2026-09-23 — P1 下一版安防语义与上板交接

- 追加上板前管脚审计：新旧 P1 布线报告的 71 项 IO 映射相同。用户照片显示 HX1P35A V1.0，与官方手册第 4 页图相符；手册的 KEY、LED、蜂鸣器、摄像头和 HDMI 引脚表与约束一致。纠正此前仅凭正文 HX1P35C 文字及 HX1P35B 原理图文件名就否定手册适用性的判断；完整 A 板同修订版原理图仍待复核。
- 保存旧候选 bit 及独立报告，记录 SHA-256；生成产物加入忽略规则，保留 P0 既有本地变更。
- 四像素统计新增 ROI 内红色像素计数，并修正最后一行 `frame_done` 判断；有效目标的 ROI 像素连续 3 帧达到门限 16 后置报警，离开或撤防即解除。运动位单独表示框中心位移；KEY3 仅清累计次数，报警上升沿计数一次。
- OSD 状态移至画面右上方，显示 `M0 P1 A0 T0 V0 L0 C0000`，计数为完整 16 位十六进制，避开左上角官方 Logo；CDC 在帧统计更新后发布元数据。
- 增加 ROI 边界、静止目标、离开/重入、清零、撤防和顶层实际输出检查；Questa Starter 2024.3 全量 12/12 通过，vlog 0 errors、0 warnings。
- TD 6.2.178840 对正式工程重新完成综合、布局、路由和 bitgen；新版 setup WNS +5 ps、hold WNS +20 ps，TNS 均为 0，STA coverage 96.13%，slices 16751/21216（78.95%）、ERAM 40、DSP 9。新版 bit SHA-256 为 `B07071ABDB1C6764422B0726341977E1992023FA80552AB8F09EA70D5A4C6E47`。HDMI mixer 的 +5 ps 路径及约束检查警告留作后续风险记录，板级结果待用户提供。
- 用户要求亲自进行板级实验；本轮不运行 JTAG 下载，也不写 FPGA SRAM 或 Flash。操作与验收卡见 `md/09_board_acceptance.md`。

## 2026-09-23 — 正式工程验证与 testbench 兼容修复（本轮）

- 将 `tb_gray_96.v` 与 `tb_video_mode_mux_96.v` 的嵌套位选改为扁平位段比较，兼容 ModelSim Verilog 编译器；app/ref RTL 与全部 12 个 testbench 已 `vlog` 通过（0 errors、0 warnings）。
- ModelSim 执行被本机 `Invalid license environment` 阻断，未把“可编译”误记为 testbench 已通过。
- 使用 Tang Dynasty 6.2.178840 对唯一正式工程 `fpga/xt_vision/td_project/camera_to_dsi_display.al` 完成综合、布局、路由和时序检查：最终 setup WNS +13 ps、hold WNS +20 ps，均为 TNS 0、0 FEP；已生成候选 `camera_to_dsi_display.bit`。
- 仅以 `download -mode jtag` 尝试 `PROGRAM_SRAM`；下载器 USB 打开失败且芯片校验失败，未写入 SRAM，未执行任何 Flash 操作。
- 定位到 `C:\\Users\\35087\\Documents\\Licenses\\Questa\\LR-188613_License.dat` 的 Questa Starter 节点锁定许可证；改用 `SALT_LICENSE_SERVER` 后实际执行 `tb_alert_control`，暴露 45 ns 的 `clear failed` 断言失败，待单独修复。
- 使用 Questa Starter 2024.3 完成 12/12 个 testbench 的实际回归，app/ref RTL 与全部 testbench 最终 `vlog` 为 0 errors、0 warnings。通过时间：alert 50 ns、gray 35 ns、red mask 25 ns、video mode 36 ns、target stats 100 ns、key 95 ns、mode 70 ns、motion 50 ns、metadata CDC 91 ns、OSD 65 ns、video pipeline 60 ns、app top 105 ns。
- 修正五个 testbench 的同步采样契约，未改变应用 RTL：`tb_alert_control` 在下降沿驱动 clear；`tb_video_mode_mux_96` 在非阻塞赋值稳定后检查；`tb_target_stats_96` 与 `tb_xt_video_pipeline_96` 在 `O_frame_done` 单周期脉冲时检查；`tb_key_control` 覆盖两级同步器和两拍去抖延迟。

## 2026-09-22 — 文档真源和工程规范（本轮）

- 新增 `md/` 的九份项目记忆文件，建立赛题、架构、接口、约束、决策、进度、测试和风险真源。
- 明确 P0 只读、xt_vision 唯一正式开发工程、JTAG-only 验证策略。
- 影响：后续任何接口与状态变更必须同步更新 `02_interfaces.md` 与 `05_progress.md`。

## 2026-09-22 — RTL 参数化、CDC 与 OSD 重构（本轮）

- `key_control`、`mode_control`、`motion_intrusion`、`alert_control`、`target_stats_96`、`video_mode_mux_96` 改为同步低有效复位，并参数化图像/阈值/ROI/消抖/蜂鸣器设置。
- 新增 `frame_metadata_cdc`、`xt_status_formatter`、`vision_app_top`；OSD 改为仅使用 HDMI 时钟域快照，删除像素路径除法与取模。
- 新增七个缺失 testbench，并将目标统计 testbench 缩小为 8×4 帧。
- `xt_vision` wrapper 已接入 CDC/OSD；尚未 TD 编译和上板，禁止将该版本视为 release 成品。

## 2026-09-21 — P0 基础链路实测（历史）

- SC500CS MIPI 到 HDMI 经 BitWriter `PROGRAM_SRAM` 成功。
- 影响：P0 可做回归基线；不作为扩展功能开发或 Flash 固化依据。
## 2026-09-30 基础视频检查点与按键收敛

- `codex/p1-basic-functions` 保存用户照片确认的 P1 基础视频、K1 模式切换和对应 bit，SHA-256 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`。长按未解决 K1 首按无变化的问题，原因待查。
- 后续 `codex/k1-only-controls` 保留 K1 模式逻辑，暂停 KEY2/3/4 的布防、清计数和阈值切换；默认阈值 P1，持续撤防。同步更新接口和 testbench，Questa Starter 2024.3 全量 12/12 通过、编译 0 errors/0 warnings。正式 TD 完成综合、布局、布线和 bitgen，setup +6 ps、hold +20 ps、STA coverage 96.12%；bit SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`。用户反馈 K1 模式选择正确，KEY2/3/4 按下无反应，符合本版目标；完整验收仍未完成。

## 2026-09-30 — 基础功能文档交接

- 新增 `docs/P1_BASIC_USER_GUIDE.md`，明确唯一正式工程、唯一 K1-only 板验 bit、SHA-256、JTAG SRAM 使用步骤、模式预期、证据要求与后续阶段安排。
- 更新根目录、FPGA 目录与历史快速上手说明，并同步校正架构、进度、测试计划和板级验收卡中的当前状态；保留 P0 只读基线及旧候选的历史记录。
