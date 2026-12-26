# Makefile - Project 18: the RISC-V system with its accelerator.
#   make            firmware, lint, accelerator unit tests, the firmware
#                   on the simulated system, and the RV32I ISA tests
#   make run        just run the firmware in simulation (Verilator)
#   make icarus     the same on Icarus Verilog (slower)
VERILATOR ?= verilator
CROSS     ?= riscv64-unknown-elf-
RTL = rtl/sync_2ff.sv rtl/baud_gen.sv rtl/uart_tx.sv rtl/uart_rx.sv \
      rtl/soc_ram.sv rtl/periph_uart.sv rtl/periph_timer.sv \
      rtl/periph_gpio.sv rtl/matmul_accel.sv rtl/rv32i_core.sv rtl/soc.sv
SIM = build/vsoc/Vtb_soc
NOINIT := $(shell $(VERILATOR) -Wno-PROCASSINIT --version >/dev/null 2>&1 \
            && echo -Wno-PROCASSINIT)

all: lint fw/firmware.hex
	pytest -v tests/run_tests.py
	$(SIM) | tee build/run.log
	grep -q "^EXIT 0" build/run.log
	bash isa/run_isa.sh
	@echo "ALL CHAPTER 18 TESTS PASSED"

fw/firmware.hex: $(wildcard fw/*.c fw/*.h fw/*.S fw/*.ld)
	$(MAKE) -C fw CROSS=$(CROSS)

$(SIM): $(RTL) sim/tb_soc.sv
	@mkdir -p build
	$(VERILATOR) --binary --timing -Wno-fatal -Wno-TIMESCALEMOD $(VFLAGS) \
	  $(RTL) \
	  sim/tb_soc.sv --top-module tb_soc -Mdir build/vsoc -j 4
lint: $(SIM)
	$(VERILATOR) --lint-only -Wall $(NOINIT) $(RTL) rtl/reset_sync.sv \
	  board/top_tangnano20k.sv --top-module top_tangnano20k
	$(VERILATOR) --lint-only -Wall $(NOINIT) $(RTL) rtl/reset_sync.sv \
	  board/top_basys3.sv --top-module top_basys3

run: $(SIM) fw/firmware.hex
	$(SIM)

icarus: fw/firmware.hex
	@mkdir -p build
	iverilog -g2012 -o build/isoc.vvp $(RTL) sim/tb_soc.sv
	vvp -n build/isoc.vvp

clean:
	rm -rf build; $(MAKE) -C fw clean
.PHONY: all lint run icarus clean
