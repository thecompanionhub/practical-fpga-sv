## basys3.xdc - Project 7: the board clock and the LEDs.
## Vivado derives the 200 MHz clock from the MMCM settings by itself, so
## only the 100 MHz input clock is declared here.
set_property -dict {PACKAGE_PIN W5 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -name sys_clk_pin -period 10.00 [get_ports clk]

set_property -dict {PACKAGE_PIN U16 IOSTANDARD LVCMOS33} [get_ports {led[0]}]
set_property -dict {PACKAGE_PIN E19 IOSTANDARD LVCMOS33} [get_ports {led[1]}]
## ... led[2] to led[15] as in Project 1

## The LEDs are watched by eyes, not by a chip: no timing requirement.
set_false_path -to [get_ports {led[*]}]

set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
