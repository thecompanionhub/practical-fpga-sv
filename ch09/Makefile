# Makefile - Project 9 tests. "make" runs them all in Icarus Verilog.
CORE = sync_2ff.sv ram_sdp.sv fifo_sync.sv baud_gen.sv uart_rx.sv \
       uart_tx.sv uart_bfm.sv
SIMS = build/uart.log build/uart_27M.log build/console.log

all: $(SIMS)
	cmp message.txt received.txt
	@echo "ALL CHAPTER 9 TESTS PASSED"

build/uart.log: $(CORE) uart_echo.sv tb_uart.sv
	@mkdir -p build
	iverilog -g2012 -o build/uart.vvp $^
	vvp -n build/uart.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

# the same test with the Tang Nano's 27 MHz clock at 115200 baud
build/uart_27M.log: $(CORE) uart_echo.sv tb_uart.sv
	@mkdir -p build
	iverilog -g2012 -P tb_uart.CLK_HZ=27000000 -P tb_uart.BAUD=115200 \
	  -o build/uart_27M.vvp $^
	vvp -n build/uart_27M.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

build/console.log: $(CORE) console.sv uart_console.sv tb_console.sv
	@mkdir -p build
	iverilog -g2012 -o build/console.vvp $^
	vvp -n build/console.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

clean:
	rm -rf build received.txt
.PHONY: all clean
