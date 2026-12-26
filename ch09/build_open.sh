#!/usr/bin/env bash
# build_open.sh - Project 9 on the Tang Nano 20K with the open tools.
set -euo pipefail
SLANG_OPTS=${SLANG_OPTS:-}   # YoWASP builds need: --threads 1
SRC="sync_2ff.sv reset_sync.sv ram_sdp.sv fifo_sync.sv baud_gen.sv \
     uart_rx.sv uart_tx.sv console.sv uart_console.sv top_tangnano20k.sv"
mkdir -p build/open
yosys -q -p "read_slang $SRC --top top_tangnano20k $SLANG_OPTS; \
             synth_gowin -top top_tangnano20k -json build/open/top.json"
nextpnr-himbaechel --json build/open/top.json \
  --write build/open/top_pnr.json \
  --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
  --vopt cst=tangnano20k.cst --freq 27 2>&1 | tee build/open/pnr.log
gowin_pack -d GW2A-18C -o build/open/top.fs build/open/top_pnr.json
