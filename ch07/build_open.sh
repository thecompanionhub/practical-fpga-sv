#!/usr/bin/env bash
# build_open.sh MODE - Project 7 on the Tang Nano 20K, at 216 MHz.
# Vendor primitives (rPLL) are read with read_verilog, everything else
# with read_slang.
set -euo pipefail
MODE=${1:-0}
SLANG_OPTS=${SLANG_OPTS:-}   # YoWASP builds need: --threads 1
mkdir -p build/open
yosys -q -p "read_verilog -sv pll_216.sv; \
             read_slang lfsr16.sv sum8.sv top_tangnano20k.sv \
               --top top_tangnano20k -G MODE=$MODE $SLANG_OPTS; \
             synth_gowin -top top_tangnano20k -json build/open/top.json"
nextpnr-himbaechel --json build/open/top.json \
  --write build/open/top_pnr.json \
  --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
  --vopt cst=tangnano20k.cst --freq 216 2>&1 | tee build/open/pnr.log
gowin_pack -d GW2A-18C -o build/open/top.fs build/open/top_pnr.json
