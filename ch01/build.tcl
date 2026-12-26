# build.tcl - Vivado non-project build for Project 1 on the Basys 3.
# Run from the chapter folder:  vivado -mode batch -source build.tcl
set top    top_basys3
set part   xc7a35tcpg236-1
set outdir ./build/vivado
file mkdir $outdir

read_verilog -sv [list blinky.sv top_basys3.sv]
read_xdc basys3.xdc

synth_design -top $top -part $part
opt_design
place_design
route_design

report_utilization    -file $outdir/utilization.rpt
report_timing_summary -file $outdir/timing.rpt
write_bitstream -force $outdir/$top.bit
