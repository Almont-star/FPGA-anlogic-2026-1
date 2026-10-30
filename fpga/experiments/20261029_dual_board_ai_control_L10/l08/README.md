# L08 实施脚本说明

`implement_*.py`、`extend_*_tests.py`、`prepare_validation.py`、`preserve_reference.py`、`record_reference.py`、`wire_display.py` 是本轮实施过程中留下的修改日志脚本，不是可重复执行的验证入口，请勿重跑。

可重复使用的入口：
- `qualify.py`：只读核对本轮证据并生成资格记录，不烧板。
- `validate_numerical.py`：检测输入和完整 CPU 数值回归。
- `test_performance.py`：维护性能工具单元测试，不打开串口。
- `export_rtl_profile.py`：从联合仿真记录导出单次计时。
- `build_report.py`：资源及未关闭构建警告汇总。
- `package.py`：资格通过后首次生成交付，不覆盖既有交付目录。

注意：重新生成证据会更新其哈希/时间；已有交付中的证据是封存副本，不会自动刷新。改源码后必须重新验证和新建版本，不能只改 manifest。
