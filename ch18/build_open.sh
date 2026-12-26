#!/usr/bin/env bash
# build_open.sh - Project 18 on the Tang Nano 20K with the open tools.
# Build the firmware first (make -C fw): its words go into the RAM's
# initial contents, so the bitstream boots straight into main().
# NODSP=1 builds the multipliers from LUTs, so that nextpnr times every
# path (see Chapter 17).
set -euo pipefail
SLANG_OPTS=${SLANG_OPTS:-}   # YoWASP builds need: --threads 1
NODSP=${NODSP:-0}
OUT=build/open_nodsp$NODSP
DSPOPT=$([ "$NODSP" = 1 ] && echo -nodsp || true)
R=rtl
SRC="$R/sync_2ff.sv $R/reset_sync.sv $R/baud_gen.sv $R/uart_tx.sv \
     $R/uart_rx.sv $R/soc_ram.sv $R/periph_uart.sv $R/periph_timer.sv \
     $R/periph_gpio.sv $R/matmul_accel.sv $R/rv32i_core.sv $R/soc.sv \
     board/top_tangnano20k.sv"
[ -f fw/firmware.hex ] || make -C fw
mkdir -p $OUT
yosys -q -l $OUT/synth.log -p "read_slang $SRC --top top_tangnano20k \
             $SLANG_OPTS; \
             synth_gowin -top top_tangnano20k $DSPOPT -json $OUT/top.json"
nextpnr-himbaechel --json $OUT/top.json --write $OUT/top_pnr.json \
  --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
  --vopt cst=board/tangnano20k.cst --freq 27 2>&1 | tee $OUT/pnr.log
gowin_pack -d GW2A-18C -o $OUT/top.fs $OUT/top_pnr.json
