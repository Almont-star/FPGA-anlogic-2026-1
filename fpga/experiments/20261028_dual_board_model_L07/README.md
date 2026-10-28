# L07 双板完整源码与验证记录

2026-10-28 用户确认两名登记人员实拍识别成功，并确认本工程完成。当前源码来自通过离线验证的 L07_ai_r3，视频程序沿用 L06；本次上传只整理发布，不修改运行逻辑、权重或约束。

- [配套 bit、模型、烧录工具和操作说明](../../../release/L07_20261028/README.md)
- [本次上板结果](BOARD_RESULT_20261028.md)
- [可移植构建入口](update/BUILD_PORTABLE_L07.md)：在本目录运行 update/build_l07.py。
- AI 固件：extracted/fpga2/firmware；AI RTL/DDR/CNN：extracted/fpga2/fpga，依赖 extracted/fpga2/third_party。
- 视频源码：video/integration/video_source、video/rtl、video/s；模型组合：update/prepare_model.py。
- [当前通信与模型说明](update/PROTOCOL_L07.md)。

## 复现和证据范围

qualification/L07_summary.json 是上传前已完成的原始离线检查记录，15 项通过。20×97 层整数参考、260 组 Pillow 逐字节缩放、真实 RV32/CNN/DDR/通信联合仿真和超时/Flash 故障场景，以及视频 Icarus 27 项和 Questa 20 项记录均保留。Questa 20 项不等于 CNN 全链路第二模拟器验证。AI 两角 setup 最低 0.104ns、hold 0.020ns、覆盖 98.57%，视频继承 L06 setup 0.126ns、hold 0.020ns、覆盖 96.32%；TNS 和违例数均为零。

PUBLIC_SOURCE_SHA256.json 绑定这次公开的源码/证据字节；SOURCE_SHA256.json 为原本机完整快照清单。PUBLICATION_OMISSIONS.json 明确列出未公开的图像/张量夹具以及可重新生成的 exe/dll。编译源码和部署模型均已包含，完整图像数值回归则须恢复这些私有夹具；直接运行原 qualifier 会因缺失夹具而拒绝签发新的通过记录，不能跳过检查或沿用旧报告声称重新测试通过。

源码内旧绝对路径和 L06 报告为历史来源；按 update/BUILD_PORTABLE_L07.md 设置本机工具。完整固件和 TD 重建需要相应 Windows FPGA 工具，生成新标签，不覆盖冻结证据。OFFLINE_CANDIDATE_GUIDE.md 保留原始待上板说明，最新实际反馈另见上板记录。
