# 03 Pinmap — 约束来源真源

本文件只记载本地资料已确认的来源；不依据猜测新增任何管脚。

| 类别 | 已确认来源 | 使用原则 |
|---|---|---|
| P0 视频、系统时钟、复位 | `fpga/p0_baseline/user_source/constraints_source/pin.adc` | 沿用 P0；`I_rst_n` 为 **R10** |
| 按键/LED | `参考代码/外设验证/2_key_led/AA.adc` | 使用对应的 key/LED 约束；不采用该示例自身复位脚 |
| 蜂鸣器 | `参考代码/外设验证/9_MUX_buzz/AAA.adc` | 使用对应蜂鸣器约束；不采用该示例自身复位脚 |

## 已确认自定义外设约束

- 按键：D5、A9、B9、C7。
- LED：D10、E10、C6、D6。
- 蜂鸣器：C12。
- 系统时钟：C4（官方示例/P0）。
- 系统低有效复位：R10（P0 约束，优先于外设示例）。

## 待确认

- `TODO(阶段3)`：在 TD 内复核 `fpga/xt_vision/user_source/constraints_source/pin.adc` 与实际板卡版本一致后，才验证自定义外设。
- 新外设或端口必须有资料文件和行号，才可纳入本表。
