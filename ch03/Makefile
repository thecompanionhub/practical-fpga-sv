# Makefile - Project 3: one testbench, three simulators.
#   make                lint, then the test on Verilator
#   make sim            Verilator (default)
#   make sim SIM=icarus Icarus Verilog
#   make sim SIM=xsim   Vivado simulator (needs Vivado on the PATH)
SIM ?= verilator
RTL  = alu_pkg.sv alu.sv
TB   = tb_alu.sv
TOP  = tb_alu
OUT  = build/$(SIM)

.PHONY: all sim lint vectors clean
all: lint sim


# Strict lint of the design only; testbenches use looser rules.
lint:
	verilator --lint-only -Wall --top-module alu $(RTL)

vectors: vectors.txt
vectors.txt vectors_rom.hex: gen_vectors.py
	python3 gen_vectors.py

sim: vectors.txt
	mkdir -p $(OUT)
ifeq ($(SIM),verilator)
	verilator --binary --timing --timescale 1ns/1ps -j 0 \
	  --top-module $(TOP) -Mdir $(OUT) $(RTL) $(TB)
	./$(OUT)/V$(TOP) | tee $(OUT)/sim.log
else ifeq ($(SIM),icarus)
	iverilog -g2012 -o $(OUT)/$(TOP).vvp $(RTL) $(TB)
	vvp $(OUT)/$(TOP).vvp | tee $(OUT)/sim.log
else ifeq ($(SIM),xsim)
	xvlog -sv $(RTL) $(TB) -log $(OUT)/xvlog.log
	xelab $(TOP) -s $(TOP)_sim -log $(OUT)/xelab.log
	xsim $(TOP)_sim -R -log $(OUT)/sim.log
else
	$(error Unknown SIM=$(SIM))
endif
	@grep -q "TEST PASSED" $(OUT)/sim.log || (echo "*** FAILED ***"; exit 1)

clean:
	rm -rf build

# bitstreams: make bit BOARD=basys3 (or BOARD=tangnano20k), then make prog
BASYS_SRC = display_pkg.sv alu_pkg.sv seg7_scan.sv alu.sv top_basys3.sv
TANG_SRC  = alu_pkg.sv alu.sv alu_selftest.sv top_tangnano20k.sv
include ../scripts/board.mk
