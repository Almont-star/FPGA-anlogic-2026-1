# L09 主机软件比较与场景级 A/B/A

本工具仅使用 Python 标准库和既有 `model_flash.Client/PacedSerial/WinSerial`。
维护链路只发送空 payload 的 `0x0B`；不上传图像、不复位、不修改阈值、不写 Flash。
本轮仅执行 fake serial / 合成记录测试，**实板采样和实板性能资格均为 NOT_RUN**。
旧的单次 state2、AI 9.04s 数据可用于定位，不能作为本轮基线或通过证据。

## CLI

以下命令均在 L09 根目录执行。原 `query`、`collect`、`summarize`、`video` 和
`compare reference.jsonl candidate.jsonl` 入口保持兼容。原 compare 仍限定参考/融合标志，
仅提供比较，不授予资格。新的软件比较通过 `--kind software` 显式选择。

离线检查两个软件 run（永远 `qualified: false`，有效时 `status: comparison_only`）：

```powershell
python -B host/performance.py compare evidence/before.jsonl evidence/candidate.jsonl --kind software --reference-manifest evidence/before.run.json --candidate-manifest evidence/candidate.run.json
```

场景级 A/B/A 验收：

```powershell
python -B host/performance.py aba evidence/before.run.json evidence/candidate.run.json evidence/after.run.json --out evidence/state2_aba.json
```

退出码：通过/有效的探索比较为 0；证据不足或门槛失败为 2，输出 `notqualified`。
缺清单、错参数走 argparse 错误；文件写入错误不会伪装成已保存报告。
清单损坏、哈希不符、缺视频等证据问题会进入结构化 `errors`。
`qualified` 仅指**当前场景的性能门槛**；`accuracy_qualification` 始终为 false。
数值等价、模型准确率、TD 与实板功能验收另行完成，不由测速脚本推断。

## 后续获得实板采样授权后

本轮不要执行下面的串口采样示例。每个场景独立做原基线 A、软件候选 B、恢复原基线 A；
三次运行的 phase 分别为 `baseline_before`、`candidate`、`baseline_after`。
候选标签填写实际变体，例如 `fused_rows`。每次换构建/启动后重新预热五个不同的完成事务，
再采至少 30 个不同的完整事务。不得拼接多个进程、复位前后或不同场景的记录。

```powershell
python -B host/performance.py collect --port COM14 --out evidence/before.jsonl --warmup 5 --samples 30 --run-id state2_A1 --scenario unknown_fixed --identity unknown
python -B host/performance.py collect --port COM14 --out evidence/candidate.jsonl --warmup 5 --samples 30 --run-id state2_B --scenario unknown_fixed --identity unknown
python -B host/performance.py collect --port COM14 --out evidence/after.jsonl --warmup 5 --samples 30 --run-id state2_A2 --scenario unknown_fixed --identity unknown
```

三个 context 参数须同时提供；此模式强制 warmup=5、samples>=30，以排他创建方式保存原始文件。
保留每次查询的 `raw_hex`，包括五次预热、重复轮询和全零响应；额外记录 run_id、scenario、identity
以及 sample_role（warmup/sample/duplicate/empty）。无效 ABI 先保留原字节再中止，超时保留部分文件。
每个正式样本在 stderr 打印 `n/30 frame=... state=...` 并 flush；raw 只含 JSON，stdout 为最终汇总。
旧 collect 不带 context 时仍只写预热后的样本，不能作为新 A/B/A 的预热证据。
旧 summarize/load 仍拒绝重复记录；包含重复轮询的审计 raw 应通过新的清单入口分析。

采样同时记录视频板屏幕上同一 FID 的 CAP/TX/WAIT/UPD/FLAGS；可用原六列 CSV：

```csv
frame_id,capture_cycles,tx_cycles,wait_cycles,interval_cycles,flags
0x123,0x100,0x200,0x300,0x600,3
```

这里仅展示格式，不是真实数据。周期按 50MHz 换算，不能填入毫秒。
每个计时样本都必须有同帧 CSV 行；预热行可有可无，不能额外混入未采到的帧。
可附加 run_id、scenario、identity、state 列；存在时必须与清单一致。
原六列通过“文件 SHA256 + run 清单 + FID”绑定，不要求更改视频协议。
录不清、缺帧、首次间隔无效、发生重试时不得估填；保留异常证据并判不合格。

## 外部运行与构建清单

每个 run 一份独立 JSON，采集结束后由操作者封存。路径相对于清单目录，支持绝对路径。
run 的 artifacts 必须包含 model、firmware、ai_bit、video_bit、build_manifest、raw、video_csv。
每项均为 `{ "path": "实际文件路径", "sha256": "64位小写SHA256" }`；工具重算全部哈希。
firmware 必须是 `firmware.hex`，与 `build.json.firmware_hex_sha256` 对应；模型使用 `model.bfb`。
不要手填构建哈希，先用以下**离线**命令从真实来源生成独立封存的 build manifest。

```powershell
$staPath = (Resolve-Path builds/ai_L09_fused_r1/sta_signoff.json).Path
$sta = Get-Content -LiteralPath $staPath -Raw | ConvertFrom-Json
# $videoBit 是实际沿用的 L08 视频交付 bit 的完整路径；仅读取，不修改 L08。
python -B host/performance.py make-build-manifest --software-type software_candidate --software-label fused_rows --model ai_model/model.bfb --firmware ai_model/build/firmware.hex --ai-bit $sta.bit --video-bit $videoBit --firmware-build ai_model/build/build.json --sta-signoff $staPath --input-manifest builds/ai_L09_fused_r1/input_manifest.json --out evidence/fused_rows.build.json
```

先创建 evidence 目录并指定实际 `$videoBit`。命令只读取来源并新建输出，已有输出拒绝覆盖。
基线以 `--software-type reference --software-label original` 和真实基线的对应来源另封存。
build manifest schema 为 `l09.performance.build.v1`，包含 software_type、software_label，
artifacts 为四个部署文件加 firmware_build、sta_signoff、input_manifest；所有路径与哈希自动提取。
工具在封存和每次 run 分析时均核对：

- 编译 build.json 的 firmware_hex_sha256 等于实际 firmware.hex 哈希，fused_preprocess 必须是布尔值。
- STA passed=true、bit_sha256 等于实际 ai_bit，STA 中 bit 指向的实际文件也重新计算哈希。
- STA 与 input manifest 属于同一构建目录；input sources 的 build/core/firmware.hex 和
  build/core/build.json 必须分别匹配实际固件与编译 build.json。
- 重新读取该构建 inputs/build/core 下两个冻结文件，不能只相信清单文字。
- input manifest 的 cnn_capacity.model_sha256 等于实际 model.bfb。
- run 的四个部署哈希及软件类型/标签与封存 build 一致；**每条 LPF1，包括预热/重复记录，
  fused 标志都须等于编译元数据**。fused 本身仍不用于判定候选身份。

任何不一致均拒绝封存或判 notqualified，不能仅凭“候选哈希不同”推断 bit 包含候选固件。
该链校验构建来源的一致性，不代替对板上实际部署的操作者确认，也不重新执行 STA。

下面是**完整 run 模板生成例子**：四个部署文件和 build manifest 从封存结果提取，
raw/video/固定场景证据的哈希由文件计算。仅环境、实际运行时间和事件计数由操作者如实填写；
未进行采样时不要执行或编造这些文件。LPF1 不携带人物身份，因此场景声明需要录像佐证。

```powershell
function Artifact([string]$file) {
    $resolved = (Resolve-Path -LiteralPath $file).Path
    @{ path = $resolved; sha256 = (Get-FileHash -LiteralPath $resolved -Algorithm SHA256).Hash.ToLowerInvariant() }
}
$buildPath = (Resolve-Path evidence/fused_rows.build.json).Path
$build = Get-Content -LiteralPath $buildPath -Raw | ConvertFrom-Json
$artifacts = @{}
foreach ($name in @('model','firmware','ai_bit','video_bit')) { $artifacts[$name] = $build.artifacts.$name }
$artifacts['build_manifest'] = Artifact $buildPath
$artifacts['raw'] = Artifact evidence/candidate.jsonl
$artifacts['video_csv'] = Artifact evidence/candidate.csv
$fixture = Artifact evidence/unknown_fixed_scene.json
$run = @{
    schema = 'l09.performance.run.v1'; run_id = 'state2_B'; phase = 'candidate'
    software_type = $build.software_type; software_label = $build.software_label
    optimized_stage = 'det_preprocess'; warmup = 5
    scenario = @{ name = 'unknown_fixed'; identity = 'unknown'; expected_state = 2; fixture_sha256 = $fixture.sha256 }
    environment = @{
        ai_board = '<实际AI板编号>'; video_board = '<实际视频板编号>'; power = '<实际供电>'
        lighting = '<实际照明>'; camera = '<实际位置和曝光>'; sampling = '<相同的COM14轮询与录像方案>'
    }
    started_at = '<实际开始时间，ISO8601含时区>'; ended_at = '<实际结束时间，ISO8601含时区>'
    run_events = @{ resets = 0; scene_changes = 0; link_errors = 0; retries = 0 }
    artifacts = $artifacts
}
$run | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath evidence/candidate.run.json -Encoding utf8
```

前后基线使用其封存 build、对应 raw/video、唯一 run_id、实际时间，phase 分别为
baseline_before/baseline_after。不要把例子的零事件计数当作已取得的证据。

三份清单的 scenario（含身份、expected_state、fixture_sha256）、environment、optimized_stage 必须完全相同。
extra 环境字段也参与完全比较。不同身份、陌生人、无人、质量不足分别建立独立三元组，禁止汇总授予跨场景资格。
前后基线的 firmware、ai_bit、software_label 必须恢复一致；三次 model 和 video_bit 相同，
候选 firmware 和实际 ai_bit 必须有变化（本候选固件随 FPGA 配置部署）。原始 raw 与 video_csv 不得复用同一内容冒充独立 run。
run_id 必须唯一，时间需带时区，开始早于结束，三个 run 按时间依次且不重叠。

`run_events` 是操作者对整个运行窗口的声明，四项均必填，任何非零都不合格。
LPF1 没有板卡身份、模型 SHA、人物身份或全部瞬态链路错误，因此本工具不能从 0x0B 自证
“板上确实加载了这些文件”或“同 state 的人没有换过”。操作者需将部署记录、原始录像和场景证据
与该清单对应；fixture_sha256 作为声明参与三组相同检查，不是自动场景识别。
任何已知的复位/换人/换环境都应如实记录，不能靠重写标签消除。

## 门槛与异常

对 optimized_stage、AI total、视频 UPD 三项分别执行：

- `D = abs(median(A_before) - median(A_after))`。
- 候选相对**前、后各自基线**的中位数改善均必须严格大于 D；等于不通过。
- 候选 P95 不得超过两个基线 P95 中的较大值；相等允许。
- 三项全部满足才可 qualified；不能只挑有改善的一项。

统计使用每个 run 全部预热后完整样本，不截取较快的 30 条。
P95 在 `(n-1)*0.95` 位置线性插值；门槛在整数周期上以 median×2/P95×20 比较，
避免浮点舍入把“等于波动”判成通过，报告显示毫秒。

按 `(generation, frame_id)` 去重。连续轮询同一完整快照允许，重复数明确报告；同 key 内容不同、
旧 key 再出现、generation 非连续、FID 倒退或回绕均不合格。generation 跳号意味着审计缺口，
不冒称未观察到的事务正常。回绕与复位无法可靠区分时保守重采。
启动前的全零响应仅计数；首条完整记录之后再出现全零判疑似复位。
预热中的故障同样不合格。混合 state、错场景/身份标签、异常 state、无效记录、混合实现标志、
缺视频、帧号未关联、重复视频行、重试标志、无效间隔或饱和计数器均列在 errors，**不静默剔除后通过**。
原 video CLI 的排除统计仅用于历史兼容分析，不能授予资格。

## 离线测试与父级报告

```powershell
python -B l09/test_host_performance.py
```

测试在内存构造 raw/CSV/构建文件与 BFP1 fake serial，实际运行既有 Client/PacedSerial，
检查 CRC、sequence、碎片读取与空 payload 的 0x0B。不会打开 COM，也不生成临时 CSV/bin。
唯一输出为 `tests/l09/host_performance.json`，包含 status、tests、failures、errors、
serial_opened=false、source_sha256（L09 根目录相对路径）及明确的 NOT_RUN 实板资格。
其中 PASS 只表示本套主机测试通过。
