# 05 Progress — 当前状态

## 已完成

- P0：PH1P35MDG324 + SC500CS + HDMI 已完成一次 JTAG `PROGRAM_SRAM` 真实画面验证；此结论仅表示基础链路短时通过，不代表长期稳定性签核。
- 仓库已将 P0、正式 xt_vision 工程、自定义 RTL、仿真和 release 分层。
- 赛题二资料、板卡与外设约束来源已记录。

## 进行中（本轮）

- 建立 `md/` 文档真源。
- 自定义 RTL 同步复位/参数化、帧级 CDC、OSD 重构和 testbench 补齐。

## 待办

1. TD 中为新增 app RTL / testbench 核对工程文件列表。
2. xt_vision 完整综合、布局布线与时序签核。
3. JTAG `PROGRAM_SRAM` 上板完成切换、OSD、检测和报警验收。

## 已知问题

- 本开发环境未发现命令行 Verilog 仿真器；本轮采用静态审查，TD/仿真工具验证待执行。
- P0 的 `.al` 有用户未提交工作树状态，必须保持原样，不能纳入本轮提交。
