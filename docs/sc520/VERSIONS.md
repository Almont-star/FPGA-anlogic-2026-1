# 版本演进与17个实验目录登记

所有原目录均在 `C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/`。下列状态来自对应历史报告和用户反馈；本轮不重新解释历史失败为通过，也不重跑TD。源码是否相同由每文件SHA-256决定，不凭目录版本名推定。

每节的“索引SHA”是该目录**保留文件集合**按原路径排序，以 `sha256 + 两空格 + 原路径 + 换行` 拼接后取UTF-8 SHA-256；不是含缓存的原目录压缩包哈希。文件级原路径、大小、哈希、附件及ZIP内成员位置见[完整索引](archive_manifest.json)。恢复不会省略独有源码和分析，生成缓存及照片排除项另列。

## 1. D1/F1 — 20261011_sc520

- 原路径：`fpga/experiments/20261011_sc520`；用途：首次移植与诊断/全功能工程。

- 源码对应：1099个保留文件、937个排除项；以逐文件哈希映射到[sc520_20261011.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_20261011.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史交付配置/视频/应用仿真通过；见原报告。
- 实现：诊断/full均有独立实现与bit。
- 板测：初始full偏暗，有轮廓。

- 保留集合索引SHA-256：`b9bfa00874f76593112054189a979f1b13a946c3e51a59c0b7a25207b21b6130`。

## 2. F6 — 20261011_sc520_bright_detail

- 原路径：`fpga/experiments/20261011_sc520_bright_detail`；用途：RAW线性预放大与RGB提亮。

- 源码对应：686个保留文件、142个排除项；以逐文件哈希映射到[sc520_F6_bright_detail_20261011.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_F6_bright_detail_20261011.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史RAW预缩放/tone/应用测试通过。
- 实现：历史实现与bit。
- 板测：变亮，闪动彩点仍明显。

- 保留集合索引SHA-256：`ccdc9169ffe9c398bb1747133d48cb1e9cecfee5fe93ec26ed0afe2284cb9c32`。

## 3. F2/F3 — 20261011_sc520_brightness

- 原路径：`fpga/experiments/20261011_sc520_brightness`；用途：扣黑64与不扣黑的提亮对照。

- 源码对应：1488个保留文件、346个排除项；以逐文件哈希映射到[sc520_brightness_20261011.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_brightness_20261011.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史提亮/回归测试通过；不能替代读回。
- 实现：两版本有实现与bit。
- 板测：黑0发雾；黑64彩点；照片C0/V0/E4。

- 保留集合索引SHA-256：`036954d88d785a9336a25fb7cea24165db22ad6f2d81e35b374a7f8da7797f6a`。

## 4. F7 — 20261011_sc520_color_spots

- 原路径：`fpga/experiments/20261011_sc520_color_spots`；用途：显示端色度离群点抑制。

- 源码对应：704个保留文件、141个排除项；以逐文件哈希映射到[sc520_F7_color_spots_20261011.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_F7_color_spots_20261011.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史色度模块/应用测试通过。
- 实现：历史实现与bit。
- 板测：与F6肉眼差异不明显。

- 保留集合索引SHA-256：`b6b933a15f785baff797e1758a443e7a8e6f1b09390b375ed672e5a28f766091`。

## 5. F8/D8 — 20261011_sc520_noise_rootcause

- 原路径：`fpga/experiments/20261011_sc520_noise_rootcause`；用途：传感器图案与实拍CRC对照。

- 源码对应：1334个保留文件、495个排除项；以逐文件哈希映射到[sc520_F8_D8_crc_20261011.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_F8_D8_crc_20261011.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史图案/CRC/应用测试通过。
- 实现：两版本有实现与bit。
- 板测：D8无闪点，F8有；配置非严格单变量。

- 保留集合索引SHA-256：`82301b16443b4b37860ee03847f38c55811e01f9f5692367c80a84ece491b67c`。

## 6. F4/F5 — 20261011_sc520_quality_fix

- 原路径：`fpga/experiments/20261011_sc520_quality_fix`；用途：增益读回及保色提亮。

- 源码对应：1323个保留文件、352个排除项；以逐文件哈希映射到[sc520_quality_fix_20261011.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_quality_fix_20261011.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史增益事务、tone/回归测试通过。
- 实现：两版本有实现与bit。
- 板测：F5 C1/V1/E0；较暗，未解决画质。

- 保留集合索引SHA-256：`1eb06f61358eaf44392d5c606fd31f117da8f081af4740f534f41d51ac533a91`。

## 7. F10 — 20261012_sc520_consensus

- 原路径：`fpga/experiments/20261012_sc520_consensus`；用途：一致邻域平均与脉冲门控。

- 源码对应：1063个保留文件、347个排除项；以逐文件哈希映射到[sc520_F10_consensus_20261012.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_F10_consensus_20261012.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史一致邻域/ISP/应用测试通过。
- 实现：历史实现与bit。
- 板测：效果差距不大。

- 保留集合索引SHA-256：`8bda0e3fb19686fc238544c2d78ef657cd49c8b21efd1f52df76ddbee92e32eb`。

## 8. P3 — 20261012_sc520_frame_awb_p3

- 原路径：`fpga/experiments/20261012_sc520_frame_awb_p3`；用途：完整帧四lane统计与帧内固定AWB。

- 源码对应：445个保留文件、76个排除项；以逐文件哈希映射到[sc520_P3_frame_awb_20261012.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_P3_frame_awb_20261012.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史完整帧四lane AWB/ISP/应用测试通过。
- 实现：历史实现与bit。
- 板测：用户认为没有明显改善，仍有粉边。

- 保留集合索引SHA-256：`8b82a523c4f1b4b5b96511d15556c1c5399515fde228b8cc1d1631fd03c2e63d`。

## 9. 中间验证 — 20261012_sc520_impulse

- 原路径：`fpga/experiments/20261012_sc520_impulse`；用途：F9大偏差门控验证；综合主动停止，无交付bit。

- 源码对应：414个保留文件、300个排除项；以逐文件哈希映射到[独有实验补充包](ASSETS.md)，相同文件可能引用已有交付ZIP。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：保留门控候选测试和失败/停止记录；不归为正式交付。
- 实现：TD主动停止，无交付bit。
- 板测：无对应独立板测。

- 保留集合索引SHA-256：`5c3bd4e1292f6b1513d89108c5d7003c5f6a0b6d10289931f6dfcb67606b27d2`。

## 10. P2 — 20261012_sc520_joint_p2

- 原路径：`fpga/experiments/20261012_sc520_joint_p2`；用途：DDR/FIFO调度修复与联合亮度色度降噪。

- 源码对应：486个保留文件、92个排除项；以逐文件哈希映射到[sc520_P2_joint_20261012.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_P2_joint_20261012.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史FIFO原生3帧、联合滤波/应用测试通过。
- 实现：历史实现与bit。
- 板测：补光有效；固定AWB减轻粉边但偏绿。

- 保留集合索引SHA-256：`b9568c326a70492100d9e1a8d6ec373f1616d9c8f3bd54f6917eba535d2295bb`。

## 11. P1反馈/P2研究 — 20261012_sc520_p1_feedback

- 原路径：`fpga/experiments/20261012_sc520_p1_feedback`；用途：DDR读请求容量与延迟反例、联合降噪候选。

- 源码对应：37个保留文件、12个排除项；以逐文件哈希映射到[独有实验补充包](ASSETS.md)，相同文件可能引用已有交付ZIP。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：保留调度反例、候选行为测试及分析；逐文件状态见日志。
- 实现：研究目录，无独立交付bit。
- 板测：汇总P1反馈，不是新板测版本。

- 保留集合索引SHA-256：`ffa9ca05b203cc2e8108703a82729aa6dece8b799f0c737c9f1f76fb8153767c`。

## 12. P2反馈 — 20261012_sc520_p2_feedback

- 原路径：`fpga/experiments/20261012_sc520_p2_feedback`；用途：联合降噪后板测文字记录。

- 源码对应：1个保留文件、0个排除项；以逐文件哈希映射到[独有实验补充包](ASSETS.md)，相同文件可能引用已有交付ZIP。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：文字/分析目录，不适用统一PASS。
- 实现：无独立交付bit。
- 板测：汇总P2实物反馈。

- 保留集合索引SHA-256：`67a2dfad2002ef04519ddaea5c3170f1fc37628da4305b9a31a56d22e18ddfe1`。

## 13. F9 — 20261012_sc520_raw_denoise

- 原路径：`fpga/experiments/20261012_sc520_raw_denoise`；用途：同Bayer相位RAW降噪。

- 源码对应：1059个保留文件、324个排除项；以逐文件哈希映射到[sc520_F9_raw_denoise_20261012.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_F9_raw_denoise_20261012.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史同相位RAW/ISP/应用测试通过。
- 实现：历史实现与bit。
- 板测：文字更清晰，花斑仍有。

- 保留集合索引SHA-256：`e4fc00cd0fbb9710eaf03bc9bd0601107e92272f1d3e9437a754daff759b4c2f`。

## 14. 根因审核 — 20261012_sc520_root_audit

- 原路径：`fpga/experiments/20261012_sc520_root_audit`；用途：RAW打包、位宽、AWB和传感器参数独立审核。

- 源码对应：24个保留文件、4个排除项；以逐文件哈希映射到[独有实验补充包](ASSETS.md)，相同文件可能引用已有交付ZIP。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：多项独立审查和小测试；不等同硬件通过。
- 实现：无独立交付bit。
- 板测：分析假设，不增加板测结论。

- 保留集合索引SHA-256：`96a0a3cb5af1ee325188d76cdf78717b8cb55382c83cb14a716b20d7be4be162`。

## 15. P1 — 20261012_sc520_stage_probe

- 原路径：`fpga/experiments/20261012_sc520_stage_probe`；用途：分级合成输入与实时旁路。

- 源码对应：818个保留文件、289个排除项；以逐文件哈希映射到[sc520_P1_stage_probe_20261012.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_P1_stage_probe_20261012.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史分级探针/ISP/应用测试通过。
- 实现：历史实现与bit。
- 板测：T1/T3/T4无闪点，实拍有。

- 保留集合索引SHA-256：`bcce6c7926ecae972433d5724d0ddda65b3287f421e7edb630b1534ac7ec6705`。

## 16. P5 — 20261013_sc520_pre_tone_p5

- 原路径：`fpga/experiments/20261013_sc520_pre_tone_p5`；用途：AWB/tone之前的RGB联合邻域降噪。

- 源码对应：576个保留文件、227个排除项；以逐文件哈希映射到[sc520_P5_pre_tone_20261013.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_P5_pre_tone_20261013.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史二维金值、原生720p ISP、应用9项通过。
- 实现：pre_tone_r5实现/bit通过；r1-r4失败保留。
- 板测：尚无确认结论。

- 保留集合索引SHA-256：`9c9f40707750090c7efec9cf5c7ccd3e4bf0d6603e9c95cf8dd095dd6d4a2b9e`。

## 17. P4 — 20261013_sc520_temporal_p4

- 原路径：`fpga/experiments/20261013_sc520_temporal_p4`；用途：RAW/RGB时域ROI测量与实物T0/T4/T2反馈。

- 源码对应：538个保留文件、186个排除项；以逐文件哈希映射到[sc520_P4_temporal_20261013.zip](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/download/sc520-quality-attempts-20261019/sc520_P4_temporal_20261013.zip)及补充包。与正式交付有差异的候选/失败版本仍单独索引。

- 仿真：历史时域ROI、真实ISP、应用测试通过。
- 实现：历史实现与bit。
- 板测：T0/T2 RAW/RGB有帧差，T4全零。

- 保留集合索引SHA-256：`43ff923f327c97a63b5cd813fd65a5724bb4c02cd62d8760d295989d5a2ade9e`。

## 如何追踪一个失败版本

查完整索引的原路径前缀，读取相应`.py/.ps1/.log/.timing/.area/.json`文件；用工具恢复到新目录后再按历史脚本审查。P5 r1/r2/r3缓存推断为逻辑RAM导致容量问题，r4显式ERAM后总Slice仍超限，r5移除P4测量物理逻辑后完成。中间impulse目录的TD主动停止，无交付bit；不能用P5或其他版本报告补成该候选通过。

源快照中的旧README、旧测试预期、许可证依赖及绝对路径是历史记录；可重定位的主入口只针对P5，其他目录恢复后仍需按其原说明适配工具。
