# 重建与证据使用

正式工程已经整合 17，使用 `fpga/scripts/build_td.ps1 -TDHome <本机TD目录> -BuildTag <新的唯一名称>`；TD 版本 V6.2.178840，器件 PH1P35MDG324、speed 3。构建工具禁止覆盖已有输出。`fpga/sim/run_iverilog.ps1` 提供完整应用回归；Questa 需要自己的有效本地许可证，包内不含许可证或厂商原语仿真库。

`source/` 是构建时字节级冻结输入及测试/构建入口，`package_manifest.json` 是本包字节 SHA。本包 `.gitattributes` 禁止冻结文件的文本换行规范化，使Git发布/checkout保留原始SHA；正式工程根目录源文件仍按仓库原规则处理。不能把换行转换当作 RTL 算法变化。binary bit 的 SHA 不受文本换行影响。

`reference/16_chroma_trimmed_gate.bit` 是用户已接受的原 16 回退 bit，SHA256 为 `8ACD6EA204BF7D409CE606D94BB2836F0CAD705590FA5FC11C7E1232E1E46A68`；包内原16核心和09旁路参考模块供独立比较。

历史执行脚本保留原工作区绝对路径/目录布局以便追踪证据，不声称跨机直接一键执行。重新运行核心测试时，可将 `evidence/verify/` 复制到新工作目录，并在其四级父目录下建立只读参照布局 `bitstream_archive/test_versions/chroma_gate_20261007/sources/trim16/fpga/rtl/app/xt_chroma_denoise_hdmi.v`，内容使用包内 `reference/16_xt_chroma_denoise_hdmi.v`。随后分别调用 `run_gate.ps1`、`run_gate_questa.ps1`，显式提供 CaseRoot、CorePath（17）、BaselinePath（包内09参考）、Robust 1、AllModes、Kind Unit/Native、唯一 RunTag。不得覆盖本轮 all_r3 证据，不需要安装旧实验全部目录。

源模块默认 `ALL_MODES=0` 保持兼容；正式 wrapper 明确为 1。原16参照仅模块名改为 `xt_chroma_board16_hdmi`，运行脚本会验证没有其他改动。Unit 覆盖24组合，Native仅两帧两组合，生产 wrapper/OSD与原语映射另有独立证据。原始路由数据库和物理完整签核不在Git发布包内；若要独立重复映射审计，应先从正式源重新生成本地TD数据库，调整导出脚本指向该新构建，保存新证据目录。
