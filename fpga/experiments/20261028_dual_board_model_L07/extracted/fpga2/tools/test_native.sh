#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build evidence/native
for test in native pipeline; do
 gcc -std=c11 -O2 -Wall -Wextra -Werror -fno-strict-aliasing -Ifirmware "tests/test_$test.c" firmware/kernels.c -o "build/test_$test"
 "build/test_$test" | tee "evidence/native/${test}.log"
done
