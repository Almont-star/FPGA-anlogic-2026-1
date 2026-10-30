"""Create an auditable paired delivery only after current offline qualification passes."""
if not __debug__:
    raise SystemExit("Qualification and packaging require Python without -O/-OO.")

from pathlib import Path
import argparse
import datetime
import hashlib
import json
import subprocess
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ai-build", required=True)
    parser.add_argument("--name", required=True, help="new delivery directory name")
    args = parser.parse_args()
    if not args.name or Path(args.name).name != args.name or args.name in (".", ".."):
        parser.error("--name must be one directory name")
    subprocess.run([sys.executable, str(ROOT / "scripts/qualify_candidate.py"),
                    "--ai-build", args.ai_build], check=True)
    report_path = ROOT / "qualification/summary.json"
    report = json.loads(report_path.read_text(encoding="utf-8"))
    assert report["qualified_for_test_bit_delivery"] is True
    assert report["board_verified"] is False
    final = (ROOT / "deliveries" / args.name).resolve()
    out = (ROOT / "deliveries" / (".staging_" + args.name)).resolve()
    assert final.is_relative_to(ROOT.resolve()) and out.is_relative_to(ROOT.resolve())
    assert not final.exists(), "delivery already exists"
    out.mkdir(parents=True, exist_ok=False)
    files = {}

    def add(path):
        path = path.resolve()
        assert path.is_relative_to(ROOT.resolve()), "source outside candidate"
        assert path.is_file(), str(path)
        files[path.relative_to(ROOT).as_posix()] = digest(path)

    # Explicit source trees plus every source/evidence file checked by qualification.
    roots = ["config", "docs", "host", "scripts", "ai_model",
             "extracted/fpga2/firmware", "extracted/fpga2/fpga",
             "extracted/fpga2/models", "extracted/fpga2/third_party",
             "extracted/fpga2/tests", "extracted/fpga2/tools",
             "video/rtl", "video/s", "video/scripts",
             "video/integration", "tests"]
    ignored_parts = {"__pycache__", ".git", "obj", "validation_tools", "work", "results"}
    ignored_suffix = {".exe", ".dll", ".vvp", ".o", ".pyc", ".bin", ".vcd", ".fst", ".pdb", ".lib", ".bit"}
    for name in roots:
        for path in (ROOT / name).rglob("*"):
            if not path.is_file() or ignored_parts.intersection(path.relative_to(ROOT).parts):
                continue
            if name == "tests" and path.parent != ROOT / "tests" and path.relative_to(ROOT / "tests").parts[0] != "hardware":
                continue
            # Simulation output images can be regenerated; source model and test npy stay.
            if path.suffix.lower() not in ignored_suffix:
                add(path)
    for name, expected in report["evidence_hashes"].items():
        path = ROOT / name
        assert digest(path) == expected, "evidence changed: " + name
        add(path)
    for name in ["README.md", "BASELINE.json", "archive_members.json", "qualification/summary.json",
                 "video/validation_summary.json", "video/STATUS.json", "rollback/manifest.json", "rollback/先读.md"]:
        add(ROOT / name)
    artifacts = []

    def copy(source, relative, role, expected):
        target = out / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        payload = source.read_bytes()
        assert hashlib.sha256(payload).hexdigest() == expected, "source changed while copying"
        target.write_bytes(payload)
        entry = {"role": role, "file": relative, "bytes": target.stat().st_size,
                 "sha256": digest(target)}
        artifacts.append(entry)
        add(source)

    # Preserve proven source files and names in source.zip; simple top-level test names.
    for item in report["artifacts"]:
        source = ROOT / item["path"]
        assert digest(source) == item["sha256"]
        suffix = "_compress" if "compress" in source.stem else ""
        copy(source, "bits/" + item["role"] + "_L06" + suffix + ".bit", item["role"], item["sha256"])
    copy(ROOT / "ai_model/model.bfb", "model/model.bfb", "MODEL", report["evidence_hashes"]["ai_model/model.bfb"])
    rollback = json.loads((ROOT / "rollback/manifest.json").read_text(encoding="utf-8"))
    for item in rollback["files"]:
        source = ROOT / "rollback" / item["file"]
        assert digest(source) == item["sha256"]
        copy(source, "rollback/" + source.name, "ROLLBACK", item["sha256"])
    for name in ["host/model_flash.py", "config/flash_partition.json",
                 "docs/整合与验收说明.md", "docs/模型维护工具.md", "docs/离线验证摘要.md",
                 "docs/构建与验证入口.md", "docs/INTERFACES.md", "rollback/先读.md"]:
        copy(ROOT / name, name, "TOOL_OR_DOCUMENT", digest(ROOT / name))
    archive = out / "source_and_evidence.zip"
    with zipfile.ZipFile(archive, "x", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for name, expected in sorted(files.items()):
            path = ROOT / name
            assert digest(path) == expected, "source changed before archive: " + name
            z.write(path, name)
        z.writestr("SOURCE_SHA256.json", json.dumps(files, ensure_ascii=False, indent=2))
    with zipfile.ZipFile(archive) as z:
        assert z.testzip() is None
        for name, expected in files.items():
            assert hashlib.sha256(z.read(name)).hexdigest() == expected, name
    artifacts.append({"role": "SOURCE_AND_EVIDENCE", "file": archive.name,
                      "bytes": archive.stat().st_size, "sha256": digest(archive)})
    # Final drift check also covers files copied before source archive creation.
    for name, expected in report["evidence_hashes"].items():
        assert digest(ROOT / name) == expected, "evidence changed during packaging: " + name
    for item in artifacts:
        assert digest(out / item["file"]) == item["sha256"], "packaged payload drift"
    manifest = {"status": "OFFLINE_PAIRED_CANDIDATE_PENDING_BOARD", "board_verified": False,
                "created_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
                "qualification_sha256": digest(report_path), "ai_build": args.ai_build,
                "artifacts": artifacts, "source_files": len(files)}
    (out / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    (out / "SHA256SUMS.txt").write_text("".join(x["sha256"] + "  " + x["file"] + "\n" for x in artifacts), encoding="utf-8")
    (out / "先读.md").write_text("""# L06 配对候选：待上板验收

本目录由当前离线门禁通过后生成。VIDEO 与 AI 必须配对切换，保留此前十二根连线。

1. 先解压 source_and_evidence.zip，阅读 docs/整合与验收说明.md、docs/模型维护工具.md 与 qualification/summary.json。
2. bits 下为配对测试程序；模型文件需单独写入用户 Flash。仅固化 FPGA bit 不会自动保存模型。VIDEO_L06.bit 与 VIDEO_L06_compress.bit 是同一视频程序的两种编码，选其一；AI板使用AI_L06.bit。
3. 首次模型维护先 inspect 并完整备份。确认实板 JEDEC、容量及配置占用后再写入；工具会拒绝未知型号和不明非空目标分区。
4. 上板依次验证模型加载、单帧结果、姓名与框、全部视频功能、单板复位、两板断电启动，再脱离电脑运行十分钟。
5. ai_test 绿框；wangyao、zhoujinhao、陌生人红框；无人脸无框。质量、模型、链路及推理故障不能作为身份结果。
6. 回退需成对恢复 rollback 中历史 VIDEO/AI；历史回退不具备本版自动检测链路。

在本交付目录打开终端，可先运行：

```powershell
python host/model_flash.py --port COMx inspect
python host/model_flash.py --port COMx backup --directory flash_backups
```

COMx需替换为AI板的实际板载串口。核实16MiB型号与低8MiB配置占用后，写入命令为：

```powershell
python host/model_flash.py --port COMx write --model model/model.bfb --backup-directory flash_backups --confirm-user-flash
```

write会重新完整备份，再检查目标分区、写入并读回验证。完整源码解压后的模型路径则为ai_model/model.bfb，见docs中的说明。

模型登记样例与回归样例存在重叠，离线匹配通过不能视为识别准确率。Questa通过20项原视频应用测试，完整第二模拟器回归未完成；正式CNN联合仿真使用Verilator。
本交付未执行任何烧录、Flash 写入或 main 推送，也未记录实板验收通过。
""", encoding="utf-8")
    sums = []
    for path in sorted(out.rglob("*")):
        if path.is_file() and path.name != "SHA256SUMS.txt":
            sums.append(digest(path) + "  " + path.relative_to(out).as_posix() + "\n")
    (out / "SHA256SUMS.txt").write_text("".join(sums), encoding="utf-8")
    # Both checked absolute paths stay inside the dedicated candidate directory.
    out.rename(final)
    print(final)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
