# Makefile - Project 4.
#   make                      run the reaction-timer testbench (Icarus)
#   make sim SIM=verilator    the same test on Verilator
#   make lint                 Verilator lint of the design
#   make bit  BOARD=basys3    bitstream (or BOARD=tangnano20k)
#   make prog BOARD=basys3    load it into the FPGA
SIM      ?= icarus
LINT      = verilator --lint-only -Wall -Wno-PINCONNECTEMPTY
GAME      = sync_2ff.sv debounce.sv lfsr16.sv bcd_counter.sv \
            reaction_timer.sv
BASYS_SRC = display_pkg.sv seg7_scan.sv $(GAME) top_basys3.sv
TANG_SRC  = $(GAME) top_tangnano20k.sv
TB        = tb_reaction_timer.sv lfsr16.sv bcd_counter.sv reaction_timer.sv

sim:
	@mkdir -p build
ifeq ($(SIM),verilator)
	verilator --binary --timing --timescale 1ns/1ps -j 0 $(TB) \
	  --top-module tb_reaction_timer -Mdir build/obj
	./build/obj/Vtb_reaction_timer | tee build/sim.log
else
	iverilog -g2012 -o build/tb.vvp $(TB)
	vvp -n build/tb.vvp | tee build/sim.log
endif
	@grep -q "TEST PASSED" build/sim.log

lint:
	$(LINT) $(BASYS_SRC) --top-module top_basys3
	$(LINT) $(TANG_SRC) --top-module top_tangnano20k
	$(LINT) detect11_moore.sv
	$(LINT) detect11_mealy.sv

clean:
	rm -rf build
.PHONY: sim lint clean
include ../scripts/board.mk
