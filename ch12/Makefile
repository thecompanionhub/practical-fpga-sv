# Makefile - Project 12 tests. Needs Verilator 5.054 or later (older
# versions, and Icarus Verilog 12, do not run concurrent assertions or
# covergroups). "make" runs both suites, with and without the closure
# tests, and prints the coverage reports.
VERILATOR ?= verilator
VFLAGS = --binary --timing --assert --coverage-user --timescale 1ns/1ps \
         -Wno-fatal -CFLAGS -std=c++20 -CFLAGS -fcoroutines
FIFO = ram_sdp.sv fifo_sync.sv fifo_props.sv fifo_cov.sv fifo_bind.sv \
       tb_fifo12.sv
UART = sync_2ff.sv baud_gen.sv uart_tx.sv uart_rx.sv uart_bfm.sv \
       uart_props.sv uart_cov.sv uart_bind.sv tb_uart12.sv

all: build/fifo_first.log build/fifo_closure.log \
     build/uart_first.log build/uart_closure.log
	python3 cov_report.py build/fifo_closure.dat --holes
	python3 cov_report.py build/uart_closure.dat --holes
	@echo "ALL CHAPTER 12 TESTS PASSED"

build/Vtb_fifo12: $(FIFO)
	$(VERILATOR) $(VFLAGS) $^ --top-module tb_fifo12 -Mdir build/fifo \
	  -o ../Vtb_fifo12 > build/fifo_compile.log

build/Vtb_uart12: $(UART)
	$(VERILATOR) $(VFLAGS) $^ --top-module tb_uart12 -Mdir build/uart \
	  -o ../Vtb_uart12 > build/uart_compile.log

# one rule for all four runs: $* is fifo_first, uart_closure and so on
build/%.log: build/Vtb_fifo12 build/Vtb_uart12
	./build/Vtb_$(word 1,$(subst _, ,$*))12 \
	  $(if $(findstring closure,$*),+closure) \
	  +verilator+coverage+file+build/$*.dat > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

build/Vtb_fifo12 build/Vtb_uart12: | build
build:
	mkdir -p build

clean:
	rm -rf build
.PHONY: all clean
