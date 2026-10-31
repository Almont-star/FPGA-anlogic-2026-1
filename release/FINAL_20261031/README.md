# 双板工程最终源码版：AI L11 + VIDEO L10B

版本日期：2026-10-31（Asia/Shanghai）；固定标签：`dual-board-final-20261031`。本次冻结两板当前代码和配对文件作为最终源码版；实板验证范围按下面的证据记录，未补写未执行项目。

## 两板源码

- [AI L11 源码与构建说明](../../fpga/experiments/20261031_dual_board_perf_L11/README_L11.md)：firmware、硬件 RTL、DDR/IP、引脚/时钟约束、模型打包、维护串口、数值和系统验证工具一并提供。
- [视频板 L10B 源码](../../fpga/experiments/20261030_dual_board_buzzer_L10B/README.md)：video/integration/video_source 是视频顶层、ISP、IP 与工程约束；video/rtl 是 AI 模式、双 bank 快照、显示、协议和蜂鸣实现；workflow 是构建及资格入口。
- [源码位置与 bit 对应关系](SOURCE_MAP.json)。L11 本轮只重建 AI，视频 bit 复用既有 L10B，不冒充重新构建。

## 下载和操作

1. 两块 FPGA 同型号，先确认下载器接哪块板。AI 板加载 `bits/AI_L11.bit`；视频板加载 `bits/VIDEO_L10B_2kHz.bit` 或同目录压缩版，二选一。BitWriter 使用 **PROGRAM_SRAM**，5 MHz；不使用 PROGRAM_FLASH/ERASE_FLASH，不自动固化。
2. 模型/模板/阈值/量化参数未改，ABI5 模型 SHA256 为 `c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66`。已有正确模型时不用重传，也不要擦写模型 Flash。首次部署模型与原写入流程见 [L07](../L07_20261028/README.md)；本目录 model 为相同原文件。
3. SRAM 配置掉电丢失，重新上电需要重新加载两板正确 bit；模型 Flash 内容不会因 SRAM 下载被重写。AI 回退文件为 rollback/AI_L09.bit；视频历史回退见 [L10B](../L10B_20261030/README.md)。
4. 视频板 SW1 下拨开启 AI 自动识别，K1 请求下一完整帧；忙时只保留最新一张手动快照，当前事务结束后优先识别。K1 不会中断推理。SW1 上拨停止新事务、隐藏 AI 显示并停止 AI 蜂鸣；SW4 保留增强，SW5 下拨接通蜂鸣器。
5. 新鲜结果保持 2 秒，之后以琥珀虚线、LAST 和接收年龄保留，10 秒清除；LAST 不表示实时跟踪。当前会话有效新 UNKNOWN 触发 2 kHz 音调、5 秒计时；新 UNKNOWN 续时，重复/坏包和 LAST 不续时。

## 构建和复现

在 AI L11 实验目录，使用原工具链 Zig 0.13、GCC 和 TD，编译 `ai_model/build_firmware.py --fused-preprocess --accel-opt Oz`，运行 `ai_model/audit_stack.py`，再用 `scripts/build_ai.py --tag 新标签 --firmware ai_model/build/firmware.hex --bram-kib 32 --td-home 本机TD目录` 重新综合布局布线。`--zig`/`--gcc`/`--td-home` 使用实际安装位置。保留 32 KiB BRAM 和 8 KiB 栈预留，原链接断言不变；当前代码/静态数据只剩 12 字节边界余量，不能直接增加代码而跳过链接与完整栈审计。

视频重建从既有 video/integration/video_source 和 video/rtl 出发，按 L10B workflow/qualification_tools_r6 使用新构建目录；不要覆盖封存输入，也不要重跑用于从旧基线生成初始目录的 prepare_video.py。依赖外部 TD、Verilator/Icarus 及原私有夹具；公开子集省略项见 [PUBLICATION_NOTE](../../fpga/experiments/20261031_dual_board_perf_L11/PUBLICATION_NOTE.md)。不把历史资格标记当作新机器上的重跑通过。

维护串口为 AI 板实际 COM，921600/8N1。`python host/network_performance.py query --port COM14` 是新增只读 0x0C；`python host/performance.py query --port COM14` 是保持兼容的 0x0B/LPF1。两板图像 v2、结果 v4 与原耗时含义不变。

## 验证范围

AI L11 通过新数值回归、身份逐层/裁剪验证、真实 CPU/GPIO/CNN/缓存联合验证、重复/CRC 冲突/超时/复位/模型启动负例、新综合布局布线与 STA，以及所选真实 CDC Q/捕获引脚核对。setup +0.104 ns、hold +0.020 ns；完整物理 CDC/MTBF 未宣称签核。视频 L10B 沿用其已封存的 49 项回归及时序，用户已确认 SW1/K1 正常、UNKNOWN 能发声且响度正常。

本次无人场景完成 L09 → L11 → L09 A/B/A，每轮预热 5 次、正式 30 次，90 条均完整无故障。AI 总处理 median 为 6.156889 / 5.327719 / 6.161925 秒，P95 为 6.156910 / 5.327766 / 6.161975 秒；减少约 0.829–0.834 秒（13.47–13.54%）。检测预处理约 1.970 → 1.137 秒，减少 42.3%。原始记录、失败轮次和恢复凭据见 [性能报告](board_records/AI_L11/L11_performance.md)。

对照后已恢复 AI L11 SRAM，模型状态和 0x0C 完整记录通过检查。视频板最近一次重新上电后的运行版本未核实，本轮没有重刷视频板；仓库最终配对明确指定 L10B。有人脸完整识别耗时、各身份/陌生人/质量场景正式对照、屏幕 CAP/TX/WAIT/UPD、冷启动及至少 10 分钟完整功能验收仍待完成。既有陌生人误接受反馈未在本轮修复；软件等价提速不代表准确率提高。

原封存包中 NOT_RUN/测试候选字段描述封存当时状态，保持其历史含义。公开的数值报告已将原始人脸特征向量替换为哈希，并标注原文件 SHA256；本机完整封存包不变。最终源码标签不把这些历史记录改写为全面实板验收通过。SHA256SUMS.txt 与 RELEASE_MANIFEST.json 校验本目录。
