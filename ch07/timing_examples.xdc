## timing_examples.xdc - the constraint commands used most often.

## 1. A clock entering on a pin: 100 MHz, 50% duty cycle
create_clock -name sys_clk -period 10.000 [get_ports clk]

## 2. A clock made by your own logic, declared relative to its source
##    (only for clocks you cannot avoid, such as a forwarded clock pin)
create_generated_clock -name spi_sck -source [get_ports clk] \
    -divide_by 4 [get_pins u_spi/sck_reg/Q]

## 3. Inputs from a chip clocked by sys_clk: data is valid 2 ns to 6 ns
##    after the clock edge at the pin (max and min input delay)
set_input_delay -clock sys_clk -max 6.0 [get_ports adc_data[*]]
set_input_delay -clock sys_clk -min 2.0 [get_ports adc_data[*]]

## 4. Outputs to a chip that needs 3 ns setup and 1 ns hold
set_output_delay -clock sys_clk -max  3.0 [get_ports dac_data[*]]
set_output_delay -clock sys_clk -min -1.0 [get_ports dac_data[*]]

## 5. Paths that need no timing check: slow human-facing pins
set_false_path -from [get_ports btn*]
set_false_path -to   [get_ports led*]

## 6. Two clocks with no fixed phase relationship (see Chapter 8)
set_clock_groups -asynchronous \
    -group [get_clocks sys_clk] -group [get_clocks video_clk]
