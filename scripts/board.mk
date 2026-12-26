# board.mk - the bit and prog targets shared by the chapter Makefiles.
# A chapter Makefile sets BASYS_SRC and TANG_SRC (and optionally TANG_MHZ),
# then includes this file.
BOARD    ?= basys3
TANG_MHZ ?= 27
CST      ?= tangnano20k.cst   # or your own copy with the header pins
SCRIPTS  := $(dir $(lastword $(MAKEFILE_LIST)))

ifeq ($(BOARD),basys3)
bit:
	vivado -mode batch -nojournal -source $(SCRIPTS)vivado_build.tcl \
	  -tclargs top_basys3 basys3.xdc $(BASYS_SRC)
prog:
	openFPGALoader -b basys3 build/vivado/top_basys3.bit
else ifeq ($(BOARD),tangnano20k)
bit:
	bash $(SCRIPTS)open_build.sh top_tangnano20k $(CST) $(TANG_MHZ) \
	  $(TANG_SRC)
prog:
	openFPGALoader -b tangnano20k build/open/top.fs
else
$(error BOARD must be basys3 or tangnano20k)
endif
.PHONY: bit prog
