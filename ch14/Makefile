# Makefile - Project 14. Needs Python 3 with cocotb 2.1 and pytest (see
# requirements.txt), Icarus Verilog, and Verilator 5.036 or later.
#   make            all 16 configurations
#   make quick      mode 0 on Icarus only, for a fast check while editing
test:
	pytest -v run_tests.py

quick:
	SIMS=icarus pytest -v run_tests.py -k "mode0"

clean:
	rm -rf build __pycache__ .pytest_cache
.PHONY: test quick clean
