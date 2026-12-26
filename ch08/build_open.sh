#!/usr/bin/env bash
# build_open.sh - Project 8 on the Tang Nano 20K with the open tools.
set -euo pipefail
SLANG_OPTS=${SLANG_OPTS:-}   # YoWASP builds need: --threads 1
mkdir -p build/open
yosys -q -p "read_verilog -sv pll_50.sv; \
             read_slang gray_pkg.sv sync_2ff.sv reset_sync.sv \
               async_fifo.sv cdc_tester.sv handshake_sync.sv \
               top_tangnano20k.sv --top top_tangnano20k $SLANG_OPTS; \
             synth_gowin -top top_tangnano20k -json build/open/top.json"
nextpnr-himbaechel --json build/open/top.json \
  --write build/open/top_pnr.json \
  --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
  --vopt cst=tangnano20k.cst --freq 51 2>&1 | tee build/open/pnr.log
gowin_pack -d GW2A-18C -o build/open/top.fs build/open/top_pnr.json
