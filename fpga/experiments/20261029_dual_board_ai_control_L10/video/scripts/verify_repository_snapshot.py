"""Verify the exact L04 files published with the tested AE56 bitstream."""
from pathlib import Path
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parents[2]

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()

def main():
    manifest = json.loads((ROOT / "REPOSITORY_MANIFEST.json").read_text(encoding="utf-8"))
    failures = []
    for item in manifest["files"]:
        path = REPO / item["path"]
        if not path.is_file() or digest(path) != item["sha256"]:
            failures.append(item["path"])
    if failures:
        raise SystemExit("Snapshot mismatch:\n" + "\n".join(failures))
    print(f"Repository snapshot: {len(manifest['files'])}/{len(manifest['files'])} files PASS")
    print(f"Tested build inputs: {manifest['tested_build_input_count']} covered")
    print("This verifies bytes only; it does not rerun synthesis, simulation or board tests.")

if __name__ == "__main__":
    main()
