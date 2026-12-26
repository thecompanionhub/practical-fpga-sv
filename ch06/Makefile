# Makefile - Project 6. From this chapter on, a run fails if the log has
# any ERROR line (from a check or an assertion), not only if PASSED is
# missing.
SIM ?= verilator
RTL  = ram_sdp.sv fifo_sync.sv
TB   = fifo_checks.sv tb_fifo_sync.sv
TOP  = tb_fifo_sync
OUT  = build/$(SIM)

.PHONY: all sim lint clean
all: lint sim

lint:
	verilator --lint-only -Wall --top-module fifo_sync $(RTL)

sim:
	mkdir -p $(OUT)
ifeq ($(SIM),verilator)
	verilator --binary --timing --assert --timescale 1ns/1ps -j 0 \
	  --top-module $(TOP) -Mdir $(OUT) $(RTL) $(TB)
	./$(OUT)/V$(TOP) 2>&1 | tee $(OUT)/sim.log
else ifeq ($(SIM),icarus)
	iverilog -g2012 -o $(OUT)/$(TOP).vvp $(RTL) $(TB)
	vvp $(OUT)/$(TOP).vvp 2>&1 | tee $(OUT)/sim.log
else ifeq ($(SIM),xsim)
	xvlog -sv $(RTL) $(TB) -log $(OUT)/xvlog.log
	xelab $(TOP) -s $(TOP)_sim -log $(OUT)/xelab.log
	xsim $(TOP)_sim -R -log $(OUT)/sim.log
endif
	@grep -q "TEST PASSED" $(OUT)/sim.log && \
	 ! grep -qE "ERROR|%Error" $(OUT)/sim.log || \
	 (echo "*** FAILED ***"; exit 1)

clean:
	rm -rf build

# bitstreams: make bit BOARD=basys3 (or BOARD=tangnano20k), then make prog
BASYS_SRC = display_pkg.sv sync_2ff.sv debounce.sv ram_sdp.sv fifo_sync.sv \
            seg7_scan.sv top_basys3.sv
TANG_SRC  = sync_2ff.sv debounce.sv lfsr16.sv ram_sdp.sv fifo_sync.sv \
            top_tangnano20k.sv
include ../scripts/board.mk
