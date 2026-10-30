# L08 构建与离线验证记录

## 交付范围

本轮选择原预处理路径交付两板候选；行缓冲优化未获得目标链接资格，不包含优化 bit。模型、CNN/DDR、时钟和物理约束原文件不改。`qualification/L08_summary.json` 才是 L08 当前资格，不沿用 L07 通过标记。

## 本轮独立构建

| 项目 | AI L08 | VIDEO L08 |
|---|---:|---:|
| LUT6 | 16,550 / 21,216 (78.01%) | 17,762 / 21,216 (83.72%) |
| Slice | 17,522 / 21,216 (82.59%) | 18,901 / 21,216 (89.09%) |
| ERAM | 78 / 108 | 61 / 108 |
| DSP | 25 / 40 | 8 / 40 |
| Setup WNS | 0.104 ns | 0.104 ns |
| Hold WNS | 0.020 ns | 0.021 ns |
| Setup / Hold TNS | 0 / 0 | 0 / 0 |
| STA 覆盖率 | 98.57% | 96.44% |
| Corner | Slow + Fast | Slow + Fast |

两板均经过综合、布局布线、bitgen。AI 保持 32 KiB BRAM 和 8 KiB 栈预留，固件 22,968 字节，BSS 末端 24,280，距栈边界仅 296 字节；保守静态最坏栈为 1,920 字节。因此不继续塞入融合实现。

## CDC、约束与警告的边界

- 视频原 174 个同步寄存器在综合/布线后逐个查询；640 个 mailbox/ownership 位逐个查询且每个必须唯一。
- payload 从原 89 位扩大为 286 位，因此仅在附加 SDC 增补 89–285 位逐位 10 ns datapath max-delay；原五个物理约束文件保持不变，不用宽泛 wildcard 掩盖缺失对象。
- TD 会把部分 `displayed[n]` 规范化为连续赋值的 `state`、`identity`、`bx` 等别名。后审计只接受 RTL packed assignment 确定的逐位别名，不接受任意非空字符串。
- 仍有继承设计的 vendor warnings、未约束路径/IO、I2C 派生时钟和 PLL 提示。完整逐项记录在 `tests/l08/build_review.json` 及原始 `.logw`、`*_chk.timing`。这些 bit **不是零警告、100% STA 或完整物理 CDC/MTBF 签核**；不能用已有两板拍摄成功记录替代本轮实板确认。

## 本轮回归

- 6 项结果协议/事务/显示仿真：含独立黄金包、2 秒转 LAST、10 秒清除、替换、无人/质量、重复/坏包/错误事务、超时、异常、复位及帧边界/BCD 一致性。
- 原视频应用 27 项、扩展应用 9 项重新运行，原模式、按键与真实顶层 wrapper（PHY/DDR 为仿真黑盒）均纳入。
- 312 个检测输入逐字节一致；12 个固定输入完整非计时结果、裁剪和 embedding 参考/融合一致，并核对 L07 固定黄金输出。
- 260 个裁剪/缩放 Pillow 对照；20 个身份输入 × 97 层独立整数参考，以及 ABI/模型损坏负例。
- 真实 GPIO/CPU/cache/CNN/仲裁联合仿真 178 次 CNN；重复 replay、同帧 CRC 冲突、旧主机图、复位与损坏模型通过。
- 原 14 亿周期推理截止真实运行，未加速替换计数器；SPI 启动 4 场景无写事务。DDR/SPI 是行为模型，不是板上物理控制器。
- 主机工具 7 项只读协议/解码/汇总测试；仿真读取实际 `0x0B`，验证重复/冲突不更新、非空请求拒绝与复位清零。

## 复现入口（L08 根目录）

```
python l08/qualify.py
python l08/test_performance.py
python l08/validate_numerical.py
python video/scripts/run_video_protocol.py
python video/scripts/audit_candidate.py --build-tag L08_video_r3 --apps-tag L08_r3
```

固件原路径重建需明确 Zig 0.13.0：

```
python ai_model/build_firmware.py --zig C:/Users/35087/Desktop/FPGA-local-tools/toolchains/zig-windows-x86_64-0.13.0/zig.exe
```

重跑会产生新的来源哈希/记录；修改源码后必须重新跑受影响的构建与联合仿真，不能手工改旧记录中的哈希来维持通过。完整构建命令与冻结源码清单在各 build manifest / settings 中。`l08/qualify.py` 不执行烧录。

## 未进行的项目

真实下载、模型 Flash 写入、30 次场景实板采样、冷启动计时、原路径/融合的实板 A/B、双板独立复位与断电启动、10 分钟运行全部 **NOT_RUN**。详见实板清单；本轮没有可宣称的实测加速比。
