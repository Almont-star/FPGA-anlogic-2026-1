# 星瞳双板视觉系统：最终源码版

2026-10-31 固定配对：**AI L11 + 视频 L10B**。两板代码、约束、构建与验证工具、bit、原始性能记录已统一归档；模型内容不变。

- [最终版下载、操作、两板源码入口与验收范围](release/FINAL_20261031/README.md)
- [配对 bit、相同模型及主机工具 ZIP](release/FINAL_20261031_runtime.zip)
- [AI L11 源码](fpga/experiments/20261031_dual_board_perf_L11/README_L11.md)
- [视频 L10B 源码](fpga/experiments/20261030_dual_board_buzzer_L10B/README.md)
- [无人场景 A/B/A 原始性能报告](release/FINAL_20261031/board_records/AI_L11/L11_performance.md)

固定标签 `dual-board-final-20261031` 可下载两板完整公开源码快照。无人 AI 处理约 6.16 → 5.33 秒，耗时减少约 13.5%；有人脸完整识别与视频更新间隔未实测，完整实板验收尚未完成。最终版指源码冻结范围，详细证据和省略项见发布说明。升级先用 PROGRAM_SRAM，不重写模型 Flash。

<details>
<summary>历史 L07–L10B 版本记录（当前入口以以上最终版为准）</summary>

# 星瞳实时视觉系统：L10B 当前工程进度

2026-10-30 已将 L08–L10B 的源码、配对 bit、哈希、验证与实板反馈同步。用户确认视频板 SW1 切换、K1 优先抓拍正常，UNKNOWN 蜂鸣“能听到，响度正常”。当前只临时下载 SRAM，模型内容未变。

- [当前 VIDEO + AI 文件、操作及回退说明](release/L10B_20261030/README.md)
- [当前运行文件 ZIP](release/L10B_20261030_runtime.zip)
- [L10B 视频源码及最新工作记录](fpga/experiments/20261030_dual_board_buzzer_L10B/README.md)
- [L09 AI 软件候选与性能验收边界](fpga/experiments/20261029_dual_board_perf_L09/README_L09.md)
- [实板进度 JSON](release/L10B_20261030/BOARD_PROGRESS_20261030.json)

SW1 下拨开启 AI，K1 请求下一完整帧并优先排队；SW1 上拨关闭 AI，SW5 下拨接通蜂鸣器。有效新 UNKNOWN 以 2 kHz 音调报警五秒。结果两秒后转 LAST 保留查看，十秒清除；不表示实时跟踪。AI 板复用 L09，模型沿用 L07 ABI5，正常升级无需重写模型 Flash。

本次视频板 49 项新回归及新路由时序通过。用户已确认发声和响度；五秒实板计时、关模式/复位停止及十分钟运行未逐项确认。L09 正式性能 A/B/A 仍未完成，不宣称实测提速倍数。完整验证边界、历史失败记录及公开快照省略项见发布说明。

以下为保留的 L07 及更早历史检查点；当前工程以以上链接为入口。

---

# 星瞳实时视觉系统：L07 双板完整工程

2026-10-28 用户确认本人和一位队友在实拍中成功识别，并确认本工程完成。本次 main 检查点整合 L04 AE56 视频功能、双板通信和队友更新后的硬件 CNN 模型。

- [下载文件、固化和模型写入步骤](release/L07_20261028/README.md)
- [配对 VIDEO / AI bit、ABI5 模型和工具 ZIP](release/L07_20261028_runtime.zip)
- [完整源码、构建入口和验证记录](fpga/experiments/20261028_dual_board_model_L07/README.md)
- [2026-10-28 实际上板反馈](fpga/experiments/20261028_dual_board_model_L07/BOARD_RESULT_20261028.md)
- [板间通信及模型联调协议](fpga/experiments/20261028_dual_board_model_L07/update/PROTOCOL_L07.md)

视频板保留 SC500 画质、AE56、白平衡、四种模式、六种风格、按键和 HUD；AI 板完成检测、身份识别、动态框及姓名回传。ai_test 绿框，wangyao、zhoujinhao 和陌生人红框。首版支持单人、正面、近距离、画面中央取景，每隔数秒识别一次，框两秒过期；不宣称连续跟踪或远距离效果。

当前已确认两名登记人员识别成功；其余负样本、独立复位、最终断电自启动和十分钟稳定性未获逐项反馈。15 项离线资格检查原始记录保留，上板反馈另记。人脸图像夹具和原始 Flash 备份只在本机保存，模型和登记模板按本次授权随工程发布。

根目录旧 fpga/xt_vision 和以下 README 段落为历史阶段；当前工程入口以本段链接的 L07 目录为准。

---

## 历史检查点记录（以下为原文）

# 星瞳实时视觉系统：L04 AE56

## 当前检查点：除ai内容均已完成

2026-10-24 用户确认 L04_r4_AE56 自动调节效果明显，并反馈光照稳定性、明暗切换及调节期间通信/显示没有问题。以本次版本作为后续开发基线，AI 模型及最终 AI 内容仍待继续完成。

- [最新工程与控制说明](fpga/experiments/20261024_video_extensions_L04/README.md)
- [已板测视频板压缩 bit](fpga/experiments/20261024_video_extensions_L04/delivery/L04_r4_AE56/L04_AE56_video_candidate_compress.bit)
- [板测反馈及范围](fpga/experiments/20261024_video_extensions_L04/BOARD_ACCEPTANCE_20261024.md)
- [发布、构建和字节校验说明](fpga/experiments/20261024_video_extensions_L04/REPOSITORY_RELEASE.md)
- [仿真、构建及时序证据](fpga/experiments/20261024_video_extensions_L04/AE56_VERIFICATION.md)

本次包含 RAW/GRAY/EDGE/独立 FILL、模式/风格切换与 HUD、处理链路延迟可视化、自动曝光/增益，并保留视频板与 AI 板通信。AE 目标 56，保持区间 50..62。

**工程入口为 `fpga/experiments/20261024_video_extensions_L04/integration/build_video.ps1`，配套使用同目录 video_source 与上级 rtl；根目录旧 fpga/xt_vision 工程保留作历史基线，不是最新 L04。**

新增仿真 9/9、原有回归 27/27、独立顶层复测 1/1、候选审计 16/16 通过；当前约束下 SWNS +0.123ns / HWNS +0.020ns，TNS 0，STA coverage 96.26%。用户功能反馈不等于完整 CDC/MTBF 签核、仪器级延迟标定或所有异常场景测试完成。交付内历史离线审计保留原值，后续板测反馈另记，不倒改证据。

## 以下为 20 及更早的历史记录

# 星瞳实时视觉系统：SC500 20

main当前为 **20：温和RAW提亮＋同色RAW降噪**。2026-10-20用户上板确认“20有很大进步”，以此作为下一阶段AI讨论的视频基线。

- [当前20 bit](bitstream_archive/test_versions/sc500_quality_20261019/20_sc500_mild_raw_denoise.bit)（HUD F20，仅PROGRAM_SRAM）
- [版本差异、板测反馈与复现](md/26_sc500_20_board_checkpoint.md)
- [SHA256与19/20源码快照](bitstream_archive/test_versions/sc500_quality_20261019/)
- [17回退与历史报告](bitstream_archive/releases/optimized_20261007/)

正式工程仍为`fpga/xt_vision/td_project/camera_to_dsi_display.al`。保留17的曝光、增益、AWB、模式、按键和末级色度滤波。Icarus/Questa和原生720p流验证通过；20布线setup +0.330ns、hold +0.020ns、TNS/违例0、STA覆盖96.27%。全部模式与长时板级稳定性尚未完整验收，AI逻辑尚未加入。

## 以下为17及更早的历史记录

# 星瞳实时视觉系统：优化版

2026-10-07的main为 **17 全模式色度降噪整合版**，以用户已上板认可的16为画质基线，将同一算法扩展到全部M/S显示组合。按键、目标检测、RAW提亮、曝光和AWB保持原有功能，对焦暂缓。

- [优化版说明](OPTIMIZED_VERSION.md)
- [17 bit、SHA与源码快照](bitstream_archive/releases/optimized_20261007/)
- [独立验证报告](bitstream_archive/releases/optimized_20261007/REPORT.md)
- [上板验证表](bitstream_archive/releases/optimized_20261007/BOARD_CHECK.md)

16自然画面获用户认可；17已完成独立仿真/综合布线，全部模式与长期稳定性仍待上板验证。灰度/黑白不含色度，本版不消除其亮度颗粒。已保留原16回退bit和08历史分支。

## 以下为08历史检查点记录（非当前main状态）

此分支 `codex/image-clarity-correction` 保存2026-10-06用户实测改善明显的08/C8版本。实现是RAW黑位扣除＋阴影提亮，不是自动调焦或最终赛题发布版。**未合入main，也未替换最新队友全功能工程。**

## 先看哪里

- [本次板测结果与后续整合建议](md/24_clarity_correction_checkpoint.md)
- [详细下载教程](bitstream_archive/test_versions/blacklevel_tone_20261006/README.md)
- [实现、仿真和时序报告](md/23_blacklevel_tone_experiment.md)
- [当前项目进度](md/05_progress.md)

## 直接测试的文件

| 文件 | 用途 |
|---|---|
| [08_blacklevel_shadow_lift.bit](bitstream_archive/test_versions/blacklevel_tone_20261006/08_blacklevel_shadow_lift.bit) | 本次成功提亮检查点，屏幕C8 |
| [06_raw_bypass.bit](bitstream_archive/test_versions/blacklevel_tone_20261006/06_raw_bypass.bit) | 等延迟原始旁路，屏幕C6 |
| [07_blacklevel_only.bit](bitstream_archive/test_versions/blacklevel_tone_20261006/07_blacklevel_only.bit) | 仅扣黑位的控制版，预计更暗，屏幕C7 |

08 SHA-256：`EF5FBA8DE4975FEF184FF803041BD535118B33DE4615AC93871785FFDB5B451D`。在本地BitWriter选PH1P35MDG324、PROGRAM_SRAM、5MHz，**不要Flash**。固定镜头/光照/显示器参数，每版等3秒；先06→08拍同一场景，08遮镜头看黑底。此隔离版不提供K1模式切换，不能按键选择三个bit。

用户确认08“非常大的提升”。本组HDMI RGB均值：06正常21/22/21，08正常63/64/58，08暗场0/1/0。门板文字、箱包细节明显更可见；颗粒/偏色、高光和长期稳定仍待优化/验收。房间照片仅保留本地，公开仓库记录数值与结论。

## 源码与验证

成功版源码位于 `fpga/experiments/20261006_blacklevel_tone/black_tone/`，核心位于该批common/xt_raw_blacklevel_tone.v；保留06/07、control4x参考源及回归脚本。不覆盖P0或正式工程。唯一正式开发入口仍为 `fpga/xt_vision/td_project/camera_to_dsi_display.al`；这不是最新全功能版已经获得提亮功能的声明。

Icarus/Questa各5/5；三版完成综合、布局布线及bitgen，C8 setup+1.055ns/hold+0.020ns、TNS/违例0。STA95.75%不是完整签核；行为RAM/除法器和首训练帧限制、所有已知告警保留。详情和冻结SHA在测试包内，TD运行产物/仿真工作库/许可证不提交。

复现需要已安装本地TD、Icarus或授权Questa；详细命令与移植边界见24号报告。克隆位置改变后新建BuildTag/RunTag和日志，不篡改旧绝对路径清单或source freeze。测试包关键快照不是独立完整工程，完整构建使用实验源码目录。

## 接下来

建议先把已验证RAW core最小迁入最新全功能工程，保留K1/风格/OSD/检测逻辑，旁路旧HDMI提亮曲线，避免双重增强；再回归/TD/板测。随后针对偏色、噪点和高光调整曲线与降噪，暂不追加锐化。当前只保存成功回退点与建议，未执行迁移或main合并。

</details>
