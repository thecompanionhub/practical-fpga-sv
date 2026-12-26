# Makefile - Project 2.
#   make                      run the decoder testbench (Icarus Verilog)
#   make lint                 Verilator lint of every design file
#   make bit  BOARD=basys3    bitstream (or BOARD=tangnano20k)
#   make prog BOARD=basys3    load it into the FPGA
LINT      = verilator --lint-only -Wall -Wno-PINCONNECTEMPTY
BASYS_SRC = display_pkg.sv hex7seg.sv seg7_scan.sv top_basys3.sv
TANG_SRC  = display_pkg.sv hex7seg.sv top_tangnano20k.sv

sim:
	@mkdir -p build
	iverilog -g2012 -o build/tb_hex7seg.vvp display_pkg.sv hex7seg.sv \
	  tb_hex7seg.sv
	cd build && vvp -n tb_hex7seg.vvp | tee sim.log
	@grep -q "hex=f seg(gfedcba)=1110001" build/sim.log

lint:
	for f in mux_assign latch_fixed priority_enc reg_en; do \
	  $(LINT) $$f.sv || exit 1; done
	$(LINT) reg_en.sv shift_gen.sv --top-module shift_gen
	$(LINT) display_pkg.sv pkg_demo.sv --top-module pkg_demo
	$(LINT) $(BASYS_SRC) --top-module top_basys3
	$(LINT) $(TANG_SRC) --top-module top_tangnano20k

clean:
	rm -rf build
.PHONY: sim lint clean
include ../scripts/board.mk
