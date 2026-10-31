# L11：网络内部计时与等价行复用

以 L09 AI 和 L10B 视频为回退。本轮仅构建 AI；模型、模板、阈值、量化参数、图像 v2、结果 v4、0x0B/LPF1、RTL、引脚和时钟保持不变。准确性问题按用户要求暂不处理。

## 实现

- 新增只读维护命令 0x0C：在同一个回复中返回原 80 字节 LPF1、检测/身份网络内部计数和扩展版本。计时只保存在内存，推理中不打印、不写 Flash。
- 每个网络区分输入准备、前后缓存同步、描述符提交、等待完成，并记录加速器周期、有效 MAC、读写行数和完成算子数。
- 加速器周期和 MAC 为逐层计数，软件逐层汇总；读写行数为上电累计计数，使用网络起止差分。加速器周期包含访存等待，未单独测得 DDR stall 周期。
- 灰度质量检查以三行缓冲复用每个像素的灰度值，保留反射边界与原有门限；有范围证明的中间整数改为较窄类型，完整乘方/方差仍保持 64 位。
- 检测预处理复用两条未舍入的水平插值行。保留完整二维插值后的 uint8 舍入，再做 2×2 平均舍入，最后量化。以精确商余递推生成坐标，不写完整 384×384 中间图。
- 固件选择 accel 编译单元 `-Oz`，不使用 LTO。原 32 KiB BRAM、8 KiB 栈预留及链接断言保持；实际完整调用栈须通过新 ELF 审计。

## 记录边界

`SOURCE_BASELINE.json` 绑定复制的 L09 来源，`baseline/` 保存旧固件/原生库。`candidates/` 为逐步尝试，不能视为通过的可下载版本；失败尝试和日志保留。只有交付目录及其明确资格记录才允许进入 SRAM 测试。

本轮报告分别记录数值回归、真实 CPU/GPIO/CNN/缓存联合仿真、物理构建、实际下载和实板性能观察。单次行为 DDR 仿真不能当作实板速度。没有固定场景 A/B/A、视频端 UPD 及各场景足量样本时，不授予正式端到端提速资格。

## 复现

在本目录执行：

```powershell
python -B ai_model/build_firmware.py --zig C:/Users/35087/Desktop/FPGA-local-tools/toolchains/zig-windows-x86_64-0.13.0/zig.exe --fused-preprocess --accel-opt Oz
python -B ai_model/build_native.py --gcc "C:/Program Files/mingw64/bin/gcc.exe" --fused-preprocess
python -B ai_model/build_native.py --gcc "C:/Program Files/mingw64/bin/gcc.exe"
python -B l11/test_quality.py
python -B l11/test_network_profile.py
```

系统回归必须使用新 tag、冻结输入并重新绑定固件哈希；物理构建必须使用新目录。保留的 L08/L09 资格脚本不是 L11 放行入口。

普通升级只使用 PROGRAM_SRAM，不重写模型 Flash，不自动固化配置。视频板继续使用 L10B。回退 AI 使用原 AI_L09.bit；断电会丢失 SRAM 配置，需要重新加载两板 bit。
