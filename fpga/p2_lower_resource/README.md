# P2 lower resource：风格修复与资源优化版

日期：2026-10-02。基线提交 `b247fcf2b0827b21f378d76c95d258281d9c1aa9`，开发分支 `opt/p2_lower_resource_20261002`。

## 工程入口与目录

- 本轮唯一优化版 TD 入口：`fpga/p2_lower_resource/td_project/camera_to_dsi_display.al`。
- 顶层仍是 `design_top_wrapper`，器件 PH1P35MDG324、speed -3。项目源路径均在本目录；不是改动未例化的 `vision_app_top`。
- `user_source/`：本轮专用官方链路副本；AWB、行缓冲和 HDMI mixer 的优化实际在这里生效。
- `rtl/app/`、`rtl/reference/`：现有功能的独立副本及新增 `awb_gain_pipe.v`。
- `sim/reference/`：仅用于仿真的冻结旧实现，不加入 TD。
- `sim/models/`：明确标识的 RAM 行为替身，不加入 TD。
- `scripts/`：仅本轮构建入口；`td_project/<BuildTag>/` 和 `sim/work/` 是忽略的临时产物。
- 下载候选和报告：仓库根的 `release/p2_lower_resource/`。用户本轮明确指定该路径；目录名**不代表已经通过板级验收**。

旧 `fpga/xt_vision`、`fpga/rtl`、`fpga/sim`、P0 和旧 bit 保持原样，用于对照。

## 功能和优化边界

按键和模式数量不变，操作继续参照 `docs/P2_STYLIZATION_USER_GUIDE.md`：
SW1=1 时 K1 切 M0～M3，K2 切 S0～S5；SW1=0 时保留四键第二用途事件；
SW4=1 关闭增强，SW4=0 开启原有约 1.25 倍 RGB 对比度增强。红色目标填绿、目标/ROI 框、OSD 全部保留，报警保持撤防。

上一版的字体小范围精确缩放、AWB饱和增益除法、行缓冲缩深全部保留。本次根据实机反馈把S2/S5固定阈值改为72，S3/S4展开低动态范围；目标统计四像素串行更新改成一次popcount和一对边界比较。未修改官方PHY/DDR/PLL/HDMI TX或时钟约束。
RGB96 仍每拍四像素。AWB 增益保持 50 级对齐，后级风格/增强流水不变；没有宣称提高摄像头帧率或实测端到端延迟。

## 复现（仓库根执行）

```powershell
& fpga/p2_lower_resource/sim/run_iverilog.ps1 `
  -IcarusBin 'C:/path/to/icarus/bin' `
  -TDHome 'D:/Anlogic/TD_6.2.1_SP1_6.2.178.840'

& fpga/p2_lower_resource/scripts/build_td.ps1 `
  -TDHome 'D:/Anlogic/TD_6.2.1_SP1_6.2.178.840' `
  -BuildTag 'lower_my_unique_run'
```

构建目录不得重用；脚本检查源文件存在、工程顶层/器件和构建期间源哈希。脚本不调用下载器。
Icarus 执行新增等价测试及原功能回归；复制的 Questa 入口仅针对原有 17 项 app/ref 测试，本轮未执行 Questa。

最终布线实测：Slice **14,151/21,216（66.70%）**，较原风格版释放 **2,711（16.08%）**；LUT6 12,664、FF 11,563、ERAM 33、DSP 8。相对上一优化构建再少58 Slice、144 LUT6；最终布局高扇出复制使FF增加3。
最终Icarus **24/24 PASS**，TD `lower_20261002_r2_stylefix` 综合/布局/布线/bitgen完成，setup **+195ps**、hold **+20ps**、TNS0、0违例；STA95.57%、原I2C/DDR告警保留。

本轮最终回归日志位于 `sim/work/final_v2_pass/`（忽略目录），归档版本在 `release/p2_lower_resource/validation/sim/`。
`scripts/collect_release.py --build-tag lower_20261002_r2_stylefix --sim-tag final_v2_pass --bit-name p2_lower_resource_20261002_stylefix.bit` 只收集已通过最终时序/全部测试且源哈希一致的候选。

## 验证边界

厂商 divider 门级参考使用 TD 公开可读的原语模型；只在临时目录省略未使用的加密块，未解密或改写其公开行为。
安装版 PH1P_LOGIC_ERAM 的行为被加密，Icarus 无法执行。RAM 对照采用相同的限制性同步读行为模型，并显式禁止旧 wrapper 未连接的 B 写端口；不能据此宣称验证了真实 ERAM 时延/电气行为。
正式 wrapper 回归仍使用理想时钟、注入 ISP 流和厂商黑盒。资源、时序和 bit 以实际 TD 构建报告为准；所有新 bit 的画面、拨码方向、稳定性和端到端时延仍待上板。

最终结果及 SHA-256 见 `md/12_stylefix_lower_resource_validation.md`、`release/p2_lower_resource/README.md`。
本轮不操作板卡、不写 SRAM/Flash、不推送，也不自动创建 Git 提交。
