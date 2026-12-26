# Makefile - Project 1. Every chapter's Makefile has these same targets.
#   make sim                       simulate with Icarus Verilog
#   make bit  BOARD=basys3         bitstream with Vivado (batch mode)
#   make bit  BOARD=tangnano20k    bitstream with the open flow
#   make prog BOARD=...            load the bitstream into the FPGA (SRAM)
BOARD   ?= basys3
YOSYS   ?= yosys
NEXTPNR ?= nextpnr-himbaechel
RTL      = blinky.sv

.PHONY: sim bit prog clean

sim:
	mkdir -p build
	iverilog -g2012 -o build/tb_blinky.vvp tb_blinky.sv $(RTL)
	cd build && vvp tb_blinky.vvp

ifeq ($(BOARD),basys3)
bit:
	vivado -mode batch -nojournal -source build.tcl
prog:
	openFPGALoader -b basys3 build/vivado/top_basys3.bit
else ifeq ($(BOARD),tangnano20k)
bit: build/open/top.fs
build/open/top.fs: $(RTL) top_tangnano20k.sv tangnano20k.cst
	mkdir -p build/open
	$(YOSYS) -q -p "read_slang $(RTL) top_tangnano20k.sv \
	  --top top_tangnano20k; synth_gowin -top top_tangnano20k \
	  -json build/open/top.json"
	$(NEXTPNR) --json build/open/top.json --write build/open/top_pnr.json \
	  --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
	  --vopt cst=tangnano20k.cst --freq 27
	gowin_pack -d GW2A-18C -o $@ build/open/top_pnr.json
prog: build/open/top.fs
	openFPGALoader -b tangnano20k $<
else
$(error BOARD must be basys3 or tangnano20k)
endif

clean:
	rm -rf build
