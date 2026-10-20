# 正式路径RAW回归

`tb_raw_quality.v`保持已验收实验夹具原字节。使用交付包`validation/raw_vectors.zip`中的独立逐像素金值，验证正式路径的RAW核、旁路、tone三种模式及组合。结果目录必须新建，不能覆盖历史证据。

运行`./run_raw_quality.ps1 -IcarusBin C:/iverilog/bin -RunTag <唯一名>`。源码与zip SHA、编译及执行日志输出到`fpga/sim/work/<RunTag>/`。本次迁入检查结果记录在26号检查点及`promotion_check.json`；仿真不替代实拍效果。
