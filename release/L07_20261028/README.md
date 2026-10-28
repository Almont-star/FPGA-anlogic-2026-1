# L07 双板完整工程：2026-10-28

当前功能完成检查点。用户实拍确认本人和一位队友成功识别，并授权本次发布。详细范围见 [上板记录](../../fpga/experiments/20261028_dual_board_model_L07/BOARD_RESULT_20261028.md)。

## 烧录文件

- 视频板：bits/VIDEO_L07.bit，或同功能压缩配置 bits/VIDEO_L07_compress.bit，二选一。沿用 L06 完整视频功能。
- AI 板：bits/AI_L07.bit，必须配套 model/model.bfb（ABI5）。
- 两板要断电后自动运行，须分别按已验证的 BitWriter 固化流程写入配置；PROGRAM_SRAM 仅本次通电有效。
- AI 模型保存在独立普通用户 Flash 中。只固化 bit 不会写入模型；已成功写入的模型不必每次上电重写。

## 模型写入

先固化 AI_L07.bit，关闭占用串口的其他软件，在本目录运行（Python 和 COM 端口按实际环境替换）：

```powershell
$py = 'C:\ProgramData\anaconda3\python.exe'
$port = 'COM14'
& $py -u host/model_flash.py --port $port inspect
& $py -u host/model_flash.py --port $port write --model model/model.bfb --backup-directory flash_backups --confirm-user-flash
```

write 包含完整 16 MiB 备份、目标检查、擦除高地址模型分区、写入、CRC/提交、全模型读回及低 8 MiB 审计。全部结束并返回 PowerShell 后才断电。保留本机备份，勿提交到仓库。中断写入后先根据日志确认阶段，不盲目重试擦写。原项目不自动修改模型分区或扩大擦除范围。

## 运行范围

两块 HX1P35A/PH1P35 板通过现有 12 根线连接，图像协议 v2、结果协议 v4。视频保留 SC500 画质、AE56、AWB、RAW/GRAY/EDGE/FILL、六种风格、按键和 HUD。AI 在硬件 CNN 上执行检测和身份推理；首版单人、正面、近距离，脸位于画面中央。ai_test 绿框，wangyao、zhoujinhao 及 UNKNOWN 红框，无脸不显示识别框。每隔数秒更新，结果两秒过期后清框，不是连续跟踪。

## 源码、校验与回退

- [源码和复现入口](../../fpga/experiments/20261028_dual_board_model_L07/README.md)
- [通信协议及模型联调](docs/通信与模型联调_L07.md)
- [原始离线候选说明](先读_L07.md)：保留原文，当前板测状态见本发布说明及上板记录。
- SHA256SUMS.txt 校验当前发布目录；RELEASE_MANIFEST.json 绑定当前文件。OFFLINE_CANDIDATE_MANIFEST.json 是原交付清单，其中未公开的 source_and_evidence.zip 仍只在本机保存。
- rollback/L06 保留旧配对文件。ABI5 向 ABI4 降级操作未实板验证，不能直接强行整片擦除。

人脸测试照片和对应 RGB/NumPy 张量、原始 Flash 备份留在本机；GitHub 公开的是运行模型（含登记模板）、源码和验证记录。恢复完整离线回归需要按 PUBLICATION_OMISSIONS.json 补入原文件，不能把缺少私有夹具的公开检出称作已经重新完成全套回归。
