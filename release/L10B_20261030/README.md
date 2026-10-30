# L10B 双板工程进度：2026-10-30

当前配对：视频板 VIDEO_L10B_2kHz，AI 板复用 AI_L09，模型沿用 L07 的相同 ABI5 文件。用户已确认 SW1、K1 正常，以及新的 UNKNOWN 蜂鸣“能听到，响度正常”。

## 下载和操作

1. 下载器连接视频板，BitWriter 选择 PROGRAM_SRAM，加载 bits/VIDEO_L10B_2kHz.bit 或同目录压缩 bit，二选一。该普通 bit 已在本次实板成功下载。
2. AI 板继续使用 bits/AI_L09.bit；已正常运行时不必重新下载。SRAM 配置掉电丢失，重上电需按各板原文件恢复。不要把两种板卡的文件混用。
3. 模型已经正确写入时，正常升级不重写模型 Flash，也不自动固化 FPGA 配置。首次部署所需模型和原安装说明见 [L07](../L07_20261028/README.md)；MODEL_REFERENCE.json 记录不变的哈希。
4. SW1 下拨开启 AI 自动识别；K1 请求下一完整帧，忙时最多保留一张最新手动快照，当前事务完成后优先识别。K1 不会中断正在进行的推理，也不会加速模型。
5. SW1 上拨关闭新 AI 事务、AI 显示和 AI 蜂鸣，当前事务在后台安全收尾；SW4 保留图像增强。SW5 下拨接通蜂鸣器。
6. 当前会话的有效新 UNKNOWN 启动 2 kHz、50% 占空比音调，计时 5 秒；新 UNKNOWN 续满 5 秒，重复/坏包、旧会话和 LAST 不续时。登记 WARN、NO FACE、QUALITY 不启动新报警；后续非 UNKNOWN 不提前结束既有计时。AI 音调期间优先使用音频驱动，防止旧运动报警将方波压成直流。

结果 0–2 秒为新鲜结果；2–10 秒保留上次身份和框，使用琥珀虚线、LAST 与接收年龄；10 秒清除。LAST 表示上次识别，不是实时跟踪。原图像 v2、结果 v4、LPF1、模型、阈值与输入尺寸不变。

## 验证和实际进度

L10B 新运行协议/显示 6、应用 27、扩展 9、专项 7，共 49 项回归通过；新路由 setup +0.130 ns、hold +0.020 ns、TNS=0，STA coverage 96.40%。旧自动后检查未通过的原始记录保留，使用新路由网表、实际物理 Q 引脚及 FF 槽位完成独立核验；未将旧失败改写为通过，也未声称完整物理 CDC/MTBF 签核。

PROGRAM_SRAM 实际下载成功与用户发声/响度反馈分别记录于 board_records。五秒实际持续时间、关模式/复位静音及至少十分钟运行仍待逐项实板确认。L09 的正式分场景 A/B/A、median/P95 和更新间隔性能验收仍未完成，因此本次不宣称实测提速倍率。

原封存包里的 NOT_RUN/未下载字段描述封存时状态；后续实板反馈另记，不能倒改封存证据，也不能从本次反馈推定未执行项目通过。

## 源码和回退

- [L10B 当前视频源码与工作记录](../../fpga/experiments/20261030_dual_board_buzzer_L10B/README.md)
- [L10 模式/快照实现与封存交付](../../fpga/experiments/20261029_dual_board_ai_control_L10/PUBLICATION_NOTE.md)
- [L09 AI 软件候选与性能验收范围](../../fpga/experiments/20261029_dual_board_perf_L09/README_L09.md)
- [L08 结果保留与测速基线](../../fpga/experiments/20261029_dual_board_ux_perf_L08/README_L08.md)

rollback/L10 保留原 L10 视频 bit，AI 仍用 L09；该回退会恢复原直流报警输出。L08/L09 历史候选及其哈希也随各自实验目录保留。人脸图像/张量、Flash 备份和大型原生构建文件继续留在本机，公开源码需要外部工具和原夹具才能重新完成完整资格检查，不能沿用历史通过标记。

RELEASE_MANIFEST.json 与 SHA256SUMS.txt 校验本目录。仓库根 PUBLICATION_L10B_20261030.json 绑定本次公开快照与明确省略项。
