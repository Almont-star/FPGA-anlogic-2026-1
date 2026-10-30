# L09 SRAM 测试、掉电与回退

## 下载前

- 仅使用当前资格通过并与交付 manifest 哈希一致的 `AI_L09.bit`，不要拿量化中间快照或旧目录中的同名 bit 代替。
- 视频板保持 L08，使用 L08 交付 manifest 中的 VIDEO_L08.bit 或 VIDEO_L08_compress.bit，两者择一。
- 下载器先确认接 AI 板；使用 **PROGRAM_SRAM**，保持已验证的下载速度和两板连接。不选 PROGRAM_FLASH、ERASE_FLASH、SPIBIN、双启动，也不自动固化配置。
- 不运行模型 provision/upload/erase/commit。L09 模型及 ABI 未变，**不需要重写串口写入的模型 Flash**。

## 测试顺序

1. 保留基线 bit 的哈希、下载器完成日志及模型状态；关闭占用 AI 维护 COM14 的串口助手。
2. 用户确认正确板卡和候选文件后，临时下载 AI_L09.bit；视频板不需重烧。
3. 等待初始化，检查模型 ready、原识别和返回结果，再只读查询 `0x0B`：LPF1 有效、bit2=true；无完成事务时允许零记录，不能算测速样本。
4. 采用 A/B/A 分场景采样。读取维护数据的工具只使用 0x0B，不上传模型、不复位、不写 Flash。
5. 用已登记者/陌生人/离开/换人确认身份、警示及 LAST 保留一致，再完成至少 10 分钟运行。记录实际操作者、时间、板卡、bit 哈希及结果。

SRAM 配置掉电会丢失，上电可能加载 Flash 中的旧 bit。每次上电或配置重载后重新核对实际下载文件和 `0x0B`；不识别命令时先检查固件版本，不反复上传模型。

## 回退

原 L08 交付目录：
`C:\Users\35087\Desktop\FPGA-anlogic-2026-1\fpga\experiments\20261029_dual_board_ux_perf_L08\deliveries\L08_candidate_20261029\bits`

- AI：AI_L08.bit，SHA-256 `563c5d78b182836fb079aab031e900c4c1bbc0f413ae328180313c75f3c16b26`。
- VIDEO_L08.bit：`2347ec88b9dc274ab915a2f451e7e10f9fda571d18248dfcddfafefae8179377`。
- VIDEO_L08_compress.bit：`ec75c66e4a7c71fec5ebe677d66ac5a14b09858a0580ca34dc10f0184ed09409`。

视频板已保持 L08 时，只需恢复 AI_L08.bit 的 SRAM 配置。模型没有变化，回退也不擦写模型 Flash。

本次实施不代表已替用户下载。持久化配置烧录不属于本轮操作；若以后需要，必须另行确认保留模型分区的烧录方式，禁止全片擦除。
