# 按键与 LED 离线编译工程

2026-09-07 已在 Gowin V1.9.12.03（64-bit）完成综合、布局布线、时序分析和下载文件生成。许可证支持本次目标器件编译；J280 板卡尚未到货，未执行烧录或实物测试。

## 工程配置

- 器件：`GW2A-LV55PG484C8/I7`，器件版本 C。
- 顶层：`led_ctrl`。仅使用 `src/key_filter.v` 和 `src/led_ctrl.v`。
- 原例程的两个 RTL 文件和 `src/key_led.cst` 原样复制，来源与 SHA-256 见 `source-manifest.json`。未导入压缩包中的其他旧代码及历史产物。
- 新增并启用 `src/key_led.sdc`，将 `sys_clk` 约束为 20 ns、50% 占空比。50 MHz 来自例程注释，是离线假设。
- `build.tcl` 明确使用 `gowinsynthesis` 和 `led_ctrl`，并启用 SSPI 引脚作为 GPIO。该设置与原包 `impl/key_led_process_config.json` 中的 `SSPI: true` 一致，解决 T20 / key3 的配置专用脚冲突。

## 编译入口

在仓库根目录使用 PowerShell 7：

```powershell
pwsh -File ./qianrushi/scripts/build-key-led.ps1 -GowinShellPath 'D:/Gowin/IDE/bin/gw_sh.exe'
```

其他 Gowin 安装路径可以通过 `-GowinShellPath 'D:/Gowin/IDE/bin/gw_sh.exe'` 指定。脚本需要在已配置许可证的本机用户环境运行。

每次编译新建 `qianrushi/01_gowin/topic_1/output/key_led/<运行编号>/`，保留之前的结果。目录内包含：

- `console.log`：编译控制台记录，失败时也保留。
- `key_led/key_led.gprj`：可在 Gowin GUI 中打开的生成工程，引用本目录源码。
- `key_led/impl/pnr/key_led.fs`：下载文件；同时生成 `.bin` 和 `.binx`。
- `key_led/impl/pnr/key_led.rpt.txt`：布局布线与资源报告。
- `key_led/impl/pnr/key_led.tr.html`：时序报告入口，需要与同目录的 `_tr_content.html`、`_tr_cata.html` 一起保留。
- `build-summary.json`：命令成功退出且产生非空 `.fs` 后写入的构建摘要及 SHA-256；它不代表硬件验证或完整 I/O 时序验收。

完整生成工程、日志和下载文件按现有规则留在本地，不进入 Git。源码、脚本及[本次验证记录](../../../../../docs/verification-key-led.md)进入版本管理。更换位置后重新运行脚本生成工程，不复用旧输出中的绝对路径。

## 上板前的待办

- 对照实际 J280 板卡版本核对时钟、管脚、Bank 电压、按键/LED 极性和 SSPI 引脚复用对启动方式的影响。
- 原始按键输入直接进入去抖逻辑，尚无两级同步；复位为异步复位，尚未设计同步释放。这些问题不由本次内部时钟时序通过来证明可靠。
- 未添加虚构的 I/O 延迟，也未用全局 false path 隐藏问题；输入输出边界及复位恢复/移除检查仍待硬件信息完善后处理。
