#!/usr/bin/env bash
# build_open.sh - Project 1 on the Tang Nano 20K with the open-source flow.
set -euo pipefail
mkdir -p build/open

# 1. Synthesis: read SystemVerilog with the slang front end, map to Gowin
yosys -q -p "read_slang blinky.sv top_tangnano20k.sv \
               --top top_tangnano20k; \
             synth_gowin -top top_tangnano20k -json build/open/top.json"

# 2. Place and route for the GW2AR-18 on the Tang Nano 20K
nextpnr-himbaechel --json build/open/top.json \
  --write build/open/top_pnr.json \
  --device GW2AR-LV18QN88C8/I7 \
  --vopt family=GW2A-18C \
  --vopt cst=tangnano20k.cst \
  --freq 27

# 3. Pack the routed design into a bitstream
gowin_pack -d GW2A-18C -o build/open/top.fs build/open/top_pnr.json

echo "Bitstream: build/open/top.fs"
