#!/usr/bin/env bash
# build_open.sh - Project 17 on the Tang Nano 20K with the open tools.
# PIPE=0 builds the direct-form filter, for comparison. NODSP=1 builds
# the multipliers from LUTs, so that nextpnr times every path (see 17.3).
set -euo pipefail
SLANG_OPTS=${SLANG_OPTS:-}   # YoWASP builds need: --threads 1
PIPE=${PIPE:-1}
NODSP=${NODSP:-0}
OUT=build/open_pipe${PIPE}_nodsp$NODSP
DSPOPT=$([ "$NODSP" = 1 ] && echo -nodsp || true)
SRC="fir_coeffs_pkg.sv fir_round_sat.sv fir_direct.sv fir_pipe.sv \
     tone_gen.sv sync_2ff.sv reset_sync.sv ram_sdp.sv baud_gen.sv \
     uart_rx.sv uart_tx.sv uart_la.sv fir_demo.sv top_tangnano20k.sv"
mkdir -p $OUT
yosys -q -l $OUT/synth.log -p "read_slang $SRC --top top_tangnano20k \
             -G PIPE=$PIPE $SLANG_OPTS; \
             synth_gowin -top top_tangnano20k $DSPOPT -json $OUT/top.json"
nextpnr-himbaechel --json $OUT/top.json --write $OUT/top_pnr.json \
  --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
  --vopt cst=tangnano20k.cst --freq 27 2>&1 | tee $OUT/pnr.log
gowin_pack -d GW2A-18C -o $OUT/top.fs $OUT/top_pnr.json
