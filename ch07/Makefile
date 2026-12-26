# Makefile - Project 7.
#   make                           the sum8 testbench (Icarus Verilog)
#   make bit  BOARD=basys3         bitstream; MODE=0, 1 or 2 picks the
#   make bit  BOARD=tangnano20k    version of sum8 (Tang: build_open.sh)
#   make prog BOARD=...            load it into the FPGA
BOARD ?= basys3
MODE  ?= 0

sim:
	@mkdir -p build
	iverilog -g2012 -o build/tb_sum8.vvp sum8.sv tb_sum8.sv
	vvp -n build/tb_sum8.vvp | tee build/sim.log
	@grep -q "TEST PASSED" build/sim.log

ifeq ($(BOARD),tangnano20k)
bit:
	bash build_open.sh $(MODE)
prog:
	openFPGALoader -b tangnano20k build/open/top.fs
else
bit:
	GENERICS="MODE=$(MODE)" vivado -mode batch -nojournal \
	  -source ../scripts/vivado_build.tcl -tclargs top_basys3 basys3.xdc \
	  mmcm_200.sv lfsr16.sv sum8.sv top_basys3.sv
prog:
	openFPGALoader -b basys3 build/vivado/top_basys3.bit
endif

clean:
	rm -rf build
.PHONY: sim bit prog clean
