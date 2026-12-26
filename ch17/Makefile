# Makefile - Project 17.
#   make            lint, the signed-arithmetic demo, and the cocotb tests
#                   of both filters on Verilator and Icarus
#   make coeffs     redesign the filter (needs NumPy and SciPy)
# Power-up values in declarations are intended (Chapter 2). Newer Verilator
# releases warn about them and older ones reject the option, so test it.
NOINIT := $(shell verilator -Wno-PROCASSINIT --version >/dev/null 2>&1 \
            && echo -Wno-PROCASSINIT)
LINT = verilator --lint-only -Wall -Wno-PINCONNECTEMPTY $(NOINIT)
FIR  = fir_coeffs_pkg.sv fir_round_sat.sv

all: lint build/pitfalls.log
	pytest -v run_tests.py
	@echo "ALL CHAPTER 17 TESTS PASSED"

lint:
	$(LINT) $(FIR) fir_direct.sv --top-module fir_direct
	$(LINT) $(FIR) fir_pipe.sv --top-module fir_pipe
	$(LINT) $(FIR) fir_direct.sv fir_pipe.sv tone_gen.sv sync_2ff.sv \
	  reset_sync.sv ram_sdp.sv baud_gen.sv uart_rx.sv uart_tx.sv \
	  uart_la.sv fir_demo.sv top_tangnano20k.sv --top-module top_tangnano20k

build/pitfalls.log: signed_pitfalls.sv
	@mkdir -p build
	iverilog -g2012 -o build/pitfalls.vvp $<
	vvp -n build/pitfalls.vvp | tee $@

coeffs:
	python3 gen_coeffs.py
	python3 gen_sine.py

clean:
	rm -rf build __pycache__ .pytest_cache
.PHONY: all lint coeffs clean
