#!/usr/bin/env bash
# PYTHON must point to the existing fpga conda Python (outside env not modified).
set -euo pipefail
cd "$(dirname "$0")/.."
export PYTHONDONTWRITEBYTECODE=1
export TMPDIR="$PWD/build/tmp"
export XDG_CACHE_HOME="$PWD/.tools/cache"
export MPLCONFIGDIR="$PWD/.tools/matplotlib"
mkdir -p "$TMPDIR" "$XDG_CACHE_HOME" "$MPLCONFIGDIR"
PYTHON="${PYTHON:-/mnt/mydrive/users/wangyao/fpga/envs/fpga/bin/python}"
bash tools/build_firmware.sh
"$PYTHON" tools/prepare_models.py "$@"
