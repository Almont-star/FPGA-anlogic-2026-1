# L07 通信与模型联调说明

适用版本：L07_ai_r3、ABI5/FAC2 model/model.bfb，视频板沿用已验证的 L06 程序。本说明描述本次最终配对工程；文件名中的 l06 是保留的兼容接口名，不表示仍使用旧身份模型。

## 两板通信保持兼容

现有 12 根线和引脚不变：8 位数据、REQ、ACK、AI 返回 UART、公共 GND。GPIO 发送按四相握手依次执行：数据稳定、REQ 拉高、ACK 拉高、REQ 拉低、ACK 拉低。UART 为 115200、8N1，50 MHz 下每位 434 周期。引脚约束以 video/integration/video_gpio.adc 和 AI 冻结构建的约束文件为准；不按照片方向推断封装管脚。

图像仍为 v2、160×90、RGB888/HWC 紧密排列，共 43,200 字节；源画面为 1280×720。32 字节图像头以 D9 A6 C3 5A 02 20 开始。载荷按最多 512 字节分块，每块有索引、长度及 CRC16；整帧尾部另有 CRC32。完整编码以 video/rtl/image_frame_tx.v 与 image_frame_rx.v 为准。块 CRC16 包含块头和该块像素；整帧 CRC32 包含图像头的第 4..31 字节和全部像素；结果中的 pixel_crc32 只对像素计算。CRC16 为 CCITT-FALSE，CRC32 为标准反射多项式 0xEDB88320、初值及末异或均 0xFFFFFFFF。

只允许一帧在途，快照锁定。AI 完成后返回原有 16 字节图像 ACK 及下表 40 字节结果；视频板只有收到匹配且完整有效的 ACK 和结果才释放快照。计算等待上限 30 秒，保留字节超时、CRC 和重试机制。迟到、重复或 CRC 不符的应答不能套用到下一帧。结果显示仍为两秒有效期，到期清框，数秒一次的识别不作为连续跟踪。

## 结果 v4 字节定义

多字节整数为小端，末尾 CRC16 为大端。普通图像结果 flags=1。

| 偏移 | 字段 | 格式或取值 |
|---|---|---|
| 0..3 | 魔数、版本、长度 | D3 A4 04 28 |
| 4 | state | 0 NO_FACE、1 REGISTERED、2 UNKNOWN、3 QUALITY、4 MODEL_ERROR、5 LINK_ERROR、6 INFERENCE_ERROR |
| 5 | identity | 1 ai_test、2 wangyao、3 zhoujinhao；非 REGISTERED 必须为 0 |
| 6 | warning | REGISTERED 按身份名单；UNKNOWN 为 1；其余为 0 |
| 7 | flags | 普通结果 1；独立故障通知 0x80 |
| 8..11 | frame_id | uint32，与原图像对应 |
| 12..19 | x、y、width、height | 4×uint16，1280×720 坐标，半开范围，裁剪合法 |
| 20..21 | detection | uint16，Q15，0..32767 |
| 22..23 | identity_score | int16，有符号 Q15 |
| 24..25 | margin | uint16，第一与第二身份分差，0..65534 |
| 26..27 | reserved | 必须为 0 |
| 28..31 | inference_ms | uint32 |
| 32..35 | pixel_crc32 | 原快照全部像素的 CRC32 |
| 36..37 | model_generation | uint16，当前兼容字段值仍为 1，不能据此判断加载了哪版模型 |
| 38..39 | CRC16 | 对第 2..37 字节计算，按大端存放 |

仅 REGISTERED 和 UNKNOWN 可携带非零框。ai_test 绿框，wangyao/zhoujinhao 及 UNKNOWN 红框；质量不足、无人脸和故障状态不输出身份框。旧结果 v3 明确拒绝。

独立故障通知 flags=0x80，仅允许 MODEL_ERROR 或 INFERENCE_ERROR；除 state、flags、generation 及 CRC 外，其余载荷字段为零。它约每秒报告一次故障，不能作为图像 ACK，不能释放在途快照。host/result_protocol.py 是独立结果字节参考；extracted/fpga2/firmware/l06_result.c 与 video/rtl/cnn_result_rx.v 是生产两端实现。

## 本次模型输入与识别策略

身份网络改用队友新模型训练时的固定裁剪约定。对线上 160×90 RGB 原图取中央 68×68 半开区域 [46,11,114,79)，以 Pillow 等价整数 BILINEAR 缩放至 112×112，RGB/HWC，不镜像，不在发送端重复量化。检测器仍决定是否有人脸、最高分动态框；身份网络不再用关键点对齐。检测中心不在固定区域则返回 QUALITY。

身份阈值 tau_q15=19660、不同身份分差 delta_q15=1638、warning_mask=12。新模型含 12 个模板；匹配规则、姓名和 warning 与结果协议一致。模型元数据、原始包及参考测试随源码包提供。入板验收先用单人正面近距离并居中，再评估实时相机表现。离线数值一致不等于实拍识别率达标。

## 更新和队友修改入口

必须配套更新 bits/AI_L07.bit 和 model/model.bfb。新模型不是队友裸 ABI3 直接改号，而是保留完整原 ABI3 字节与旧检测器组成、双层校验的 ABI5/FAC2。不要直接写 incoming/fpga2/deploy/model.bfb；不要仅替换模板。

模型写入命令、全 Flash 备份、旧 ABI4 迁移检查与回退限制见先读_L07.md。正常推理不写 Flash。板间协议 model_generation 保持兼容值 1；核验新模型请以模型文件长度、SHA256、Flash 提交头和启动校验为准。

源码解包后：update/prepare_model.py 为组合入口，update/validate_identity.py 和 update/validate_wire.py 为新参考验证入口，update/build_l07.py 为可移植构建入口，update/qualify_l07.py 为本交付资格检查。完整命令及工具版本见 update/BUILD_PORTABLE_L07.md。历史文件名和早期文档不覆盖本说明、外部更新说明及资格报告。