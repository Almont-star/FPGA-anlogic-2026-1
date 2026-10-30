# L07 新模型完整联调候选工程

状态：离线资格检查 15 项通过，已打包为待上板验收的完整候选版。最终通过情况以交付包内 qualification/L07_summary.json 为准；尚未进行本版实板验收。

## 更新依据

外部《给联调AI的模型更新说明_20261028.md》是本次更新依据，副本为 update/AUTHORITATIVE_MODEL_UPDATE_20261028.md。incoming/fpga2 仅是队友原始输入，不是本项目的构建入口。不要直接使用里面的 r17_reference.bit。

沿用 L06 视频工程、检测器、通信协议和已修复的硬件 CNN，整体接入新模型的网络、偏置、量化参数及 12 个模板。阈值维持 tau_q15=19660、delta_q15=1638，warning_mask=12；ai_test=1 绿框，wangyao=2、zhoujinhao=3 及陌生人红框。上电、模型错误、通信错误和质量不足保留独立状态。

## 识别输入的必要变化

队友这次模型按中央固定区域、无关键点对齐训练。本工程仍自动检测人脸并报告动态框，但身份网络直接取原始 RGB160×90 中央 68×68，即半开区间 [46,11,114,79)，再按 Pillow BILINEAR 放大到 RGB112×112，保持 RGB 通道顺序和新版整数归一化。检测关键点不再用于身份对齐。检测框中心必须落在这个中央区域，否则返回 QUALITY，不把旁边人脸与中央内容的身份混用。

首轮请单人、正面、近距离、脸位于画面中央。160×90 快照仍限制细节；这不是连续人脸跟踪，结果间歇更新，超过原有两秒有效期会清框。新版没有降低阈值来保证绿框，也没有预设身份或方框。

## 模型 ABI 和兼容性

队友原始包是 ABI3、1,117,232 字节，仅身份网络。本项目需要已有检测器与固定裁剪身份网络，因此定义 ABI5/FAC2，完整包 1,833,952 字节：128 字节外层头 + 原检测器 + 原 ABI3 文件完整字节。原 ABI3 的图、权重、量化和模板未修改，原内部 CRC 也保留并在启动时校验。

交付 model/model.bfb 必须与 AI_L07.bit 配套。不要把 incoming/fpga2/deploy/model.bfb 直接写入，也不要只更换模板或权重。旧 AI_L06.bit 与旧 ABI4 模型一起保留回退；新旧 ABI 均明确拒绝错配。板间图像协议 v2、结果协议 v4 与 12 根连线保持兼容，不需要更换当前正常的视频板程序。

## 包内内容和离线证据

- `bits/AI_L07.bit`：本次重新构建的 AI 板配置；`bits/VIDEO_L07.bit` 与压缩版是原 L06 视频程序副本。
- `model/model.bfb`、`model/model.json`：与新 AI bit 配套的完整模型和元数据。
- `source_and_evidence.zip`：两板完整运行工程、构建入口、通信定义、测试夹具与哈希绑定的验证记录。队友改代码时先解开这份内部压缩包；可移植构建说明为 `update/BUILD_PORTABLE_L07.md`。
- `docs/通信与模型联调_L07.md`：现行图像／结果协议、识别输入和队友修改入口。
- `qualification/L07_summary.json`、`manifest.json`、`SHA256SUMS.txt`：本版通过状态、文件来源与校验信息。
- `rollback/L06`：更新前的配对文件；回退流程的限制见下文。

本次身份网络已通过 20 组输入、每组 97 层的独立整数比对；260 组裁剪缩放与 Pillow 逐字节一致。最终固件的真实 GPIO／RV32／硬件 CNN 联合仿真，以及硬件输出 raw128 对照、真实推理超时、Flash 冷启动和损坏模型检查均通过。视频 Icarus 27 项、Questa 20 项通过；这不表示整条 CNN 链路完成了两个模拟器的重复验证。

AI 最终构建为 `L07_ai_r3`：两角 setup 最低 0.104 ns、hold 最低 0.020 ns，STA 覆盖率 98.57%，TNS 和违例数为零。原约束、引脚保持一致，综合与布局布线告警与 L06 相同。视频 bit 沿用 L06 已通过的布局布线及原始时序证据，并核对源文件和约束一致；本次没有重新生成一个不同的视频 bit。

模型元数据中的 `MODEL_COMPOSED_VALIDATION_PENDING` 是生成脚本的阶段标记，不能替代最终资格报告。是否允许作为测试候选交付，以 `qualification/L07_summary.json` 中 `qualified_for_test_bit_delivery` 为准；`board_verified=false` 表示仍需本版上板验收。

## 工程与烧录入口

- AI 生产工程：extracted/fpga2/firmware、extracted/fpga2/fpga、extracted/fpga2/third_party。
- 视频完整工程：video/integration/video_source、video/rtl、video/s。
- 新模型生成：update/prepare_model.py，只组合新模型，不重新训练或重新登记。
- 固件构建：ai_model/build_firmware.py --zig <Zig0.13.0路径>。
- AI 综合与时序：scripts/build_ai.py --tag <新tag> --firmware <当前firmware.hex> --bram-kib 32 --td-home <TD工具目录>。
- 请勿运行 ai_model/prepare_l06.py 生成模型；这是原版本工具，不能用于 L07。

AI 板需要固化新 AI_L07.bit，之后用 host/model_flash.py 写入新模型到普通用户 Flash。只有固化 bit 不会替换原来的旧模型；新 bit 遇到旧模型会显示模型错误，写完新模型并断电重启后恢复。电脑只参与准备和烧录，两板运行仍可脱离电脑。

视频板若已运行本包相同 SHA 的 L06 程序，可以继续使用。交付的 VIDEO_L07.bit 是原 VIDEO_L06.bit 的逐字节副本，文件名用于配对管理；compressed 版本是同一视频程序的压缩编码，二选一，不需要同时烧录。

## 模型写入

关闭占用 AI 板串口的程序，在交付目录的 PowerShell 中运行（COM14 是此前本机端口，换电脑后按实际设备修改）：

```powershell
$l07Python = "C:\ProgramData\anaconda3\python.exe"
$l07Port = "COM14"
& $l07Python -u host/model_flash.py --port $l07Port inspect
& $l07Python -u host/model_flash.py --port $l07Port write --model model/model.bfb --backup-directory flash_backups --confirm-user-flash
```

write 命令会先完整备份 16 MiB，再核对已提交的旧 ABI4/新 ABI5 模型区域、CRC/SHA，之后只在用户 Flash 高 8 MiB 的预留分区擦写，最后读回并提交。保留原 UART 分段节流与超时保护。不要把上次成功备份当成这次写入前备份，也不要在超时后盲目重发写入。工具保留低 8 MiB；完整备份请保存在本机，不要放进发给队友的工程包。烧录 AI FPGA 配置时仍使用当前已验证的 BitWriter 固化流程。

## 上板记录

先检查新模型启动及 LED 状态，再分别观察无人、ai_test、wangyao、zhoujinhao、陌生人。记录名字、框颜色、位置、推理耗时、取景方式和误识别。脸移出中央区域时可能显示质量不足；移动后等下一份有效结果。随后检查全部视频模式、按键、AE、两板复位和断电自动启动，连续运行至少十分钟。离线数值一致不代表摄像头识别准确率已验收。

## 回退文件

rollback/L06 保留此次更新前的 VIDEO／AI bit、ABI4 模型和原工具，全部有哈希。L06 AI 与 ABI4 模型需要配套恢复。升级前由新工具生成的完整 Flash 备份请另外保存。原 L06 工具不支持直接覆盖已提交的 ABI5 分区；不要强行擦除整片 Flash。此目录提供可恢复的旧文件，不把降级过程记为已经实板验证。

source_and_evidence.zip 内保留部分原 L06 工具和报告供追溯。它们不作为 L07 通过依据；请以 qualification/L07_summary.json 和本说明指定的新入口为准。
