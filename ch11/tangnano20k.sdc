# tangnano20k.sdc - timing targets for nextpnr: each clock at its own
# frequency. The names are the clock nets inside the design.
create_clock -name clk_serial -period 7.937 [get_nets clk_serial]
create_clock -name clk_pixel -period 39.683 [get_nets clk_pixel]
