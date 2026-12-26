# Makefile - Project 13. "make" builds the class-based testbench with
# Verilator 5.054 or later, runs the four regression tests, and merges
# their coverage. "make limit" runs the test that finds the FIFO limit.
VERILATOR ?= verilator
VFLAGS = --binary --timing --assert --coverage-user --timescale 1ns/1ps \
         -Wno-fatal -Wno-ZERODLY -CFLAGS -std=c++20 -CFLAGS -fcoroutines
RTL  = sync_2ff.sv baud_gen.sv uart_rx.sv uart_tx.sv ram_sdp.sv \
       fifo_sync.sv uart_echo.sv
TB   = uart_if.sv uart_pkg.sv tb_top.sv
SVH  = $(wildcard *.svh)
TESTS = random burst errors skew
SEED ?= 1

all: $(TESTS:%=build/%.log)
	python3 cov_report.py $(TESTS:%=build/%.dat) --holes
	@echo "ALL CHAPTER 13 TESTS PASSED"

build/Vtb_top: $(RTL) $(TB) $(SVH)
	@mkdir -p build
	$(VERILATOR) $(VFLAGS) $(RTL) $(TB) --top-module tb_top \
	  -Mdir build/obj -o ../Vtb_top > build/compile.log

build/%.log: build/Vtb_top
	./build/Vtb_top +UART_TEST=$* +verilator+seed+$(SEED) \
	  +verilator+coverage+file+build/$*.dat > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

# expected to fail: a fast sender overruns the echo's 16-entry FIFO
limit: build/Vtb_top
	-./build/Vtb_top +UART_TEST=fastburst +verilator+seed+$(SEED)

clean:
	rm -rf build
.PHONY: all limit clean
