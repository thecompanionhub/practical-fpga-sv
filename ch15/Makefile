# Makefile - Project 15 formal checks with SymbiYosys. Needs sby, Yosys
# and Z3 (all in the OSS CAD Suite). SBY can be set to another command,
# such as yowasp-sby. Each task writes a directory named after it; its
# file PASS, FAIL or UNKNOWN gives the result.
SBY ?= sby

all: pass fail
	@echo "ALL CHAPTER 15 CHECKS GAVE THE EXPECTED RESULTS"

# must pass: the counter, and the FIFO with 4 and with 512 entries
pass:
	$(SBY) -f counter10.sby
	$(SBY) -f fifo.sby bmc cover prove prove_512

# must fail: the FIFO with its overflow check removed
fail:
	-$(SBY) -f fifo.sby bmc_bug prove_bug_512
	@test -f fifo_bmc_bug/FAIL || { echo "bmc_bug should FAIL"; exit 1; }
	@test -f fifo_prove_bug_512/UNKNOWN || \
	  { echo "prove_bug_512 should end UNKNOWN"; exit 1; }

# slow (about two minutes): BMC to depth 30 misses the bug at 512 entries
limit:
	$(SBY) -f fifo.sby bmc_bug_512

clean:
	rm -rf counter10_prove counter10_cover fifo_bmc fifo_cover fifo_prove \
	  fifo_prove_512 fifo_bmc_bug fifo_bmc_bug_512 fifo_prove_bug_512
.PHONY: all pass fail limit clean
