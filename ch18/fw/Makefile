# fw/Makefile - Project 18 firmware: C for an RV32I core with no C library.
#   make            build firmware.hex for the RAM
#   make dis        disassemble it, to see what the compiler made
CROSS  ?= riscv64-unknown-elf-
CC      = $(CROSS)gcc
CFLAGS  = -march=rv32i -mabi=ilp32 -O2 -ffreestanding -nostdlib \
          -Wall -Wextra -fno-builtin
LDFLAGS = -T link.ld -Wl,--gc-sections -Wl,--no-warn-rwx-segments
SRC     = start.S main.c matmul.c uart_print.c

firmware.hex: firmware.bin
	python3 bin2hex.py $< $@

firmware.bin: firmware.elf
	$(CROSS)objcopy -O binary $< $@
	$(CROSS)size $<

firmware.elf: $(SRC) soc.h matmul.h link.ld
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $(SRC) -lgcc

dis: firmware.elf
	$(CROSS)objdump -d $< | less

clean:
	rm -f firmware.elf firmware.bin firmware.hex
.PHONY: dis clean
