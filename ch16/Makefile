# Makefile - Project 16.
#   make          the HDL test that passes, and the cocotb tests that show
#                 the planted bug with the logic analyzer, and the fix
#   make lint     Verilator lint of both versions of the design
LINT = verilator --lint-only -Wall -Wno-PINCONNECTEMPTY
COMMON = sync_2ff.sv baud_gen.sv uart_rx.sv uart_tx.sv ram_sdp.sv \
         uart_la.sv debug_top.sv

all: build/tb.log
	pytest -v run_tests.py
	@echo "ALL CHAPTER 16 TESTS PASSED"

build/tb.log: sync_2ff.sv press_counter.sv tb_press_counter.sv
	@mkdir -p build
	iverilog -g2012 -o build/tb.vvp $^
	vvp -n build/tb.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

lint:
	$(LINT) $(COMMON) press_counter.sv --top-module debug_top
	$(LINT) -Wno-DECLFILENAME $(COMMON) press_counter_fixed.sv \
	  debounce.sv --top-module debug_top

clean:
	rm -rf build __pycache__ .pytest_cache
.PHONY: all lint clean
