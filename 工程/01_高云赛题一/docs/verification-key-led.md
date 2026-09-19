# 高云按键与 LED 离线验证

许可证已获取，Gowin V1.9.12.03 可完成 `GW2A-LV55PG484C8/I7` 的综合、布局布线和下载文件生成。

| 项目 | 结果 |
| --- | --- |
| 顶层 | `led_ctrl` |
| 时钟约束 | `sys_clk`，20 ns / 50 MHz |
| 综合、布局布线、下载文件 | 成功 |
| Setup / Hold 违例端点 | 0 / 0 |
| 硬件烧录 | 未执行，板卡尚未到货 |

异步按键输入尚未经过专用同步器；`sys_rstn` 使用异步复位，板级输入输出延迟、实际时钟、引脚、电压和 SSPI 复用需在板卡到货后核对。本记录仅证明离线工具链可重建工程。

复现命令：

```powershell
pwsh -File ./工程/01_高云赛题一/scripts/build-key-led.ps1 -GowinShellPath 'D:/Gowin/IDE/bin/gw_sh.exe'
```
