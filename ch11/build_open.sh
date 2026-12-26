#!/usr/bin/env bash
# build_open.sh - Project 11 on the Tang Nano 20K with the open tools.
set -euo pipefail
SLANG_OPTS=${SLANG_OPTS:-}   # YoWASP builds need: --threads 1
PRIM="video_clocks.sv tmds_serdes_gowin.sv"   # Gowin primitives
SRC="sync_2ff.sv reset_sync.sv debounce.sv video_timing.sv \
     sprite_ctrl.sv frame_buffer.sv renderer.sv video_core.sv \
     tmds_encoder.sv dvi_encode.sv top_tangnano20k.sv"
mkdir -p build/open
yosys -q -p "read_verilog -sv $PRIM; \
             read_slang $SRC --top top_tangnano20k $SLANG_OPTS; \
             synth_gowin -top top_tangnano20k -json build/open/top.json"
nextpnr-himbaechel --json build/open/top.json \
  --write build/open/top_pnr.json \
  --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
  --vopt cst=tangnano20k.cst --sdc tangnano20k.sdc \
  2>&1 | tee build/open/pnr.log
gowin_pack -d GW2A-18C -o build/open/top.fs build/open/top_pnr.json
