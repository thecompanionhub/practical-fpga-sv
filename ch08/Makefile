# Makefile - Project 8 tests. "make" runs them all; any ERROR fails.
SIMS = build/fifo.log build/blocks.log build/tester.log

all: $(SIMS) build/ratios.log
	@echo "ALL CHAPTER 8 TESTS PASSED"

build/fifo.log: gray_pkg.sv async_fifo.sv tb_async_fifo.sv
build/blocks.log: pulse_sync.sv handshake_sync.sv tb_cdc_blocks.sv
build/tester.log: gray_pkg.sv async_fifo.sv cdc_tester.sv tb_cdc_tester.sv

$(SIMS):
	@mkdir -p build
	iverilog -g2012 -o $(@:.log=.vvp) $^
	vvp -n $(@:.log=.vvp) > $@
	@grep -q "TEST PASSED" $@ && ! grep -q "ERROR" $@ \
	  || { cat $@; exit 1; }

build/ratios.log: gray_pkg.sv async_fifo.sv tb_async_fifo.sv run_ratios.sh
	@mkdir -p build
	bash run_ratios.sh 12 > $@

clean:
	rm -rf build
.PHONY: all clean
