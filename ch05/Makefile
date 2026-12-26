# Makefile - Project 5.
#   make                      PWM test at three widths, then the servo test
#   make lint                 Verilator lint of both board designs
#   make bit  BOARD=basys3    bitstream (or BOARD=tangnano20k)
#   make prog BOARD=basys3    load it into the FPGA
LINT      = verilator --lint-only -Wall -Wno-PINCONNECTEMPTY
LEDS      = sync_2ff.sv debounce.sv gamma_pkg.sv pwm.sv servo_pwm.sv \
            breathe.sv tick_gen.sv
BASYS_SRC = display_pkg.sv seg7_scan.sv $(LEDS) top_basys3.sv
TANG_SRC  = $(LEDS) top_tangnano20k.sv

sim:
	@mkdir -p build
	for w in 4 8 10; do \
	  iverilog -g2012 -Ptb_pwm.W=$$w -o build/tb_pwm_$$w.vvp tb_pwm.sv \
	    pwm.sv && vvp -n build/tb_pwm_$$w.vvp | grep TEST || exit 1; \
	done | tee build/sim.log
	iverilog -g2012 -o build/tb_servo.vvp tb_servo_pwm.sv servo_pwm.sv \
	  tick_gen.sv
	vvp -n build/tb_servo.vvp | tee -a build/sim.log
	@test $$(grep -c "TEST PASSED" build/sim.log) = 4

lint:
	$(LINT) $(BASYS_SRC) --top-module top_basys3
	$(LINT) $(TANG_SRC) --top-module top_tangnano20k

clean:
	rm -rf build
.PHONY: sim lint clean
include ../scripts/board.mk
