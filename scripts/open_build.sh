#!/usr/bin/env bash
# open_build.sh - Tang Nano 20K bitstream with the open flow, used by the
# chapter Makefiles. Run from a chapter folder:
#   bash ../scripts/open_build.sh TOP CST MHZ file1.sv file2.sv ...
# Writes build/open/top.fs and the place-and-route log.
set -euo pipefail
TOP=$1; CST=$2; MHZ=$3; shift 3
SLANG_OPTS=${SLANG_OPTS:-}          # YoWASP builds need: --threads 1
mkdir -p build/open
yosys -q -p "read_slang $* --top $TOP $SLANG_OPTS; \
             synth_gowin -top $TOP -json build/open/top.json"
nextpnr-himbaechel --json build/open/top.json \
  --write build/open/top_pnr.json \
  --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
  --vopt cst=$CST --freq $MHZ 2>&1 | tee build/open/pnr.log
gowin_pack -d GW2A-18C -o build/open/top.fs build/open/top_pnr.json
