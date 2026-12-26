#!/usr/bin/env bash
# run_ratios.sh [N] - run the async FIFO test at N random clock ratios.
# Periods are drawn between 3 ns and 40 ns; any failure stops the loop.
set -euo pipefail
N=${1:-20}
mkdir -p build
iverilog -g2012 -o build/tb_async_fifo.vvp \
  gray_pkg.sv async_fifo.sv tb_async_fifo.sv
for i in $(seq 1 "$N"); do
  w=$(( 3000 + RANDOM % 37000 ))
  r=$(( 3000 + RANDOM % 37000 ))
  out=$(vvp build/tb_async_fifo.vvp +wper=$w +rper=$r)
  echo "$out" | grep -q "TEST PASSED" && ! echo "$out" | grep -q ERROR \
    || { echo "FAILED at wper=$w rper=$r"; echo "$out" | head; exit 1; }
  echo "ok  wper=$w ps  rper=$r ps"
done
echo "TEST PASSED: $N clock ratios"
