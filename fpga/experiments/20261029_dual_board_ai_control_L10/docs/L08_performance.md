# L08 性能记录与优化决策

## 决策：本轮不交付融合优化

交付显示改进与测速，继续使用原实时预处理。融合版本在 312 个检测输入上逐字节一致，12 个固定输入的完整 CPU 结果、身份裁剪和 embedding 一致；但 32 KiB BRAM 固件链接报 `Firmware overlaps reserved 8KiB stack`。不减少预留栈、不扩 BRAM、不改硬件。源码保留作诊断，不交付融合 bit，不声称已经提速。

融合源码 `extracted/fpga2/firmware/l08_preprocess.c` 保留 Q8 双线性边界处理、每个像素 uint8 舍入、2×2 平均舍入再量化的顺序，使用两行 384×3 字节缓冲；不是普通直接缩放。仅 wire 输入可选；384 诊断输入仍用参考路径。原路径重建需要 `--zig` 指定 Zig 0.13.0，完整命令见 `docs/L08_build_and_validation.md`。仅复现失败的开关是 `--fused-preprocess`，请在单独拷贝中执行，避免覆盖参考固件。

## 单次仿真定位数据，不是实板测速

来源：真实 RV32 main／GPIO／CNN／cache／arbiter、行为 DDR 的登记固定输入一例，50 MHz 周期换算。不是物理 DDR、相机准确率或 30 次统计，不给单次数据冒充 median/P95。

| 阶段 | 单次仿真 ms |
|---|---:|
| 图像读取与 CRC | 102.81940 |
| 检测预处理（letterbox、2×2 平均、量化） | 2542.68466 |
| 检测网络 | 2586.42662 |
| 后处理、身份裁剪、质量和身份输入量化 | 760.89236 |
| 身份网络 | 953.74892 |
| 特征归一化 | 3.12650 |
| 模板匹配 | 3.19190 |
| AI 总处理 | 6952.96048 |
| 返回结果传输（总处理之外） | 3.47538 |

证据：`tests/l08/rtl_reference_profile.json`，保留原始 80 字节与仿真来源哈希。检测预处理和检测网络是主要候选瓶颈；不能据此承诺实板加速倍数。总处理包含控制开销，不强令分段和等于总数。屏幕更新间隔还包含采图、图像发送、返回等待和下一视频帧的排队。

## 维护 UART，只读命令 0x0B

沿用 BFP1 封装，请求 payload 必须为空，非空返回错误 11。回复最近一次**完成**的 wire 事务性能记录；推理过程中不打印、不写 Flash。主循环串行完成后再答查询，拿到上一次或刚完成的一次，不是半条记录。复位后无完整记录时回复 80 个零字节（主机解释为 null）。重复 replay 和冲突不生成新记录。

小端 20×uint32，共 80 字节：

| word | 含义 |
|---|---|
| 0–2 | `0x3146504c`（LPF1）、版本 1、长度 80 |
| 3 | bit0 完整；bit1 异常（state≥4）；bit2 融合路径 |
| 4–7 | wire 帧号、v4 状态、50,000,000 Hz、完成记录 generation |
| 8–14 | read_crc、det_preprocess、det_network、post_crop_quality、id_network、embedding、match 周期 |
| 15–16 | AI 总处理周期 low/high（uint64） |
| 17 | 返回结果传输周期 |
| 18–19 | 保留，必须为 0 |

原结果 v4 的 `inference_ms` 仍是原总处理区间的毫秒换算，不计返回 UART 和视频排队；协议 v2/v4 均未修改。分段 uint32 计数处在既有推理超时范围内。

## 主机采样

切到 L08 根目录后，COM 号替换为实际维护串口：

```powershell
python host/performance.py query --port COM7
python host/performance.py collect --port COM7 --samples 30 --warmup 5 --deadline 1200 --out registered_reference.jsonl
python host/performance.py summarize registered_reference.jsonl
python host/performance.py video video_reference.csv
```

该工具只发送空 payload 的 0x0B，不上传模型/图像、不复位、不擦写 Flash。JSONL 保留原始 raw_hex，按 `(generation, frame_id)` 去重，先丢 5 个不同的预热结果，再收 30 条。每个进程应在连续无复位的场景中运行；发生复位或模型异常则本轮作废重采。失败保留部分文件，不把不足 30 条当通过。

P95 为排序后 `(n-1)*0.95` 位置线性插值。不同身份、陌生人、无人、质量不足分别收集；模型、输入、板卡、供电和环境保持一致。`compare` 要求两组各≥30 条、参考/融合标志正确且无异常，不会自动授予优化资格。本轮没有可交付融合目标固件，因此不做虚假的实板原/融合对比。

## 视频端记录与导出

三行原始十六进制值，周期数单位 50 MHz，不是 ms：

```
CAP:xxxxxxxx TX:xxxxxxxx
WAIT:xxxxxxxx UPD:xxxxxxxx
FID:xxxxxxxx FLAGS:x
```

`ms = cycles / 50000`。

- CAP：释放旧快照到新快照 ready，包括下一帧对齐等待，不是曝光时间。
- TX：事务发送状态累计；WAIT：WAIT_REPLY 累计；重试累计并打标志。
- UPD：相邻成功结果接收/握手完成的间隔；第一次没有有效间隔，显示 0。
- FID：图像事务帧号，不是录像帧号。FLAGS：bit0 完整，bit1 间隔有效，bit2 曾重试。

计时只与同帧身份一起原子发布。内部输出为 O_perf_frame_id、四个 cycles 和 O_perf_flags，没有修改两板协议或额外引入视频 UART。

当前主机入口是**离线 CSV**，不是用 AI 的 0x0B 自动读取视频板。可用屏幕录像抄录同屏四个周期数、FID 和 FLAGS；建议同一条记录跨至少两个录像帧保持一致后再抄录。读不清就标记缺失，不伪造。CSV 列：

```
frame_id,capture_cycles,tx_cycles,wait_cycles,interval_cycles,flags
```

十六进制值加 `0x` 前缀。工具剔除未完成、首次无间隔或重试样本；重试应另行报告，不默默删异常来宣称更快。AI 阶段、视频间隔、帧号均保留原始证据。

## 未取得的实板证据

各典型场景预热后 30 次 median/P95、冷启动加载、屏幕更新间隔、至少 10 分钟持续运行均为 NOT_RUN。保持原计算路径意味着本轮体验主要改善来自结果可读性与新鲜/历史状态的明确区分，不能说实际识别已经加速。
