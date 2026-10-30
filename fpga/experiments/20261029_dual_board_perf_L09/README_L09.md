# L09：等价软件提速候选

本目录独立于 L08。当前实现只修改 AI 固件中的 uint8 量化计算，以及实时 wire 输入的检测预处理；视频板继续使用 L08。

**测试候选不是已完成实板测速的正式放行版本。** 以 `qualification/L09_summary.json` 的最新证据为准；未完成实板 A/B/A 和运行验收前，不宣称实测提速。

## 实施结果

- 量化由原公式等价替换为 `v - 127 - (v >> 7)`，仅作用于 0～255 输入，不改变量化参数。
- 启用原两行缓冲融合算法，保留双线性、每像素 uint8 舍入、2×2 平均舍入及量化顺序；只初始化上下黑边。
- 量化候选：固件 22,812 字节，BSS 末端 24,124，栈上界 1,920 字节。
- 融合候选：固件 23,100 字节，BSS 末端 24,412，栈上界 4,736 字节；距 `0x6000` 边界 164 字节。
- 保持 32 KiB BRAM、8 KiB 栈预留及原链接断言。两行版已能链接，因此不引入坐标递推或压缩缓冲，也不叠加灰度/裁剪/CRC 优化。

模型 SHA-256：`c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66`。

## 使用顺序

1. 先读 `docs/L09_performance.md` 和 `docs/L09_program_and_rollback.md`。
2. 候选只能在离线资格通过、文件哈希核对后进入 SRAM 测试；不写配置 Flash，不写模型 Flash。
3. 实板采样按 `docs/L09_sampling.md` 的构建/运行清单执行，不能只看屏幕上“似乎更快”。
4. `docs/L09_board_acceptance.md` 尚未登记通过的项目保持 NOT_RUN。

`BASELINE_L08.json` 记录升级前的 L08 哈希；`candidates/` 保留成功链接的独立软件候选，不表示它们都已通过完整验证。

## 复现入口

使用本机 Python、Zig 0.13.0、GCC 及安路 TD。命令均从本目录运行：

```powershell
python ai_model/build_firmware.py --zig C:/Users/35087/Desktop/FPGA-local-tools/toolchains/zig-windows-x86_64-0.13.0/zig.exe --fused-preprocess
python ai_model/build_native.py --gcc "C:/Program Files/mingw64/bin/gcc.exe"
python ai_model/build_native.py --gcc "C:/Program Files/mingw64/bin/gcc.exe" --fused-preprocess
python l09/test_math.py
python l09/validate_numerical.py --run
python l09/test_host_performance.py
python l09/run_regressions.py --help
python scripts/build_ai.py --tag L09_fused_r2 --firmware ai_model/build/firmware.hex --bram-kib 32
python l09/build_report.py
python l09/export_rtl_profile.py
python l09/qualify.py
```

测试与构建需使用新 tag；示例中的 r2 不会覆盖首次 r1 构建。资格脚本绑定本轮 r1 证据，重建新 tag 后应同步更新明确的证据入口并重新验证，不修改旧哈希来维持通过。

复制保留的 L06/L07/L08 脚本及报告是历史材料，不是 L09 资格入口；不要运行旧实施脚本或旧打包脚本。
