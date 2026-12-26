# vivado_build.tcl - Vivado non-project build for the Basys 3, used by the
# chapter Makefiles. Run from a chapter folder:
#   vivado -mode batch -nojournal -source ../scripts/vivado_build.tcl \
#          -tclargs TOP XDC file1.sv file2.sv ...
# Set GENERICS="MODE=1" in the environment to override top-level
# parameters. Writes build/vivado/TOP.bit and the reports.
set top    [lindex $argv 0]
set xdc    [lindex $argv 1]
set files  [lrange $argv 2 end]
set part   xc7a35tcpg236-1
set outdir ./build/vivado
file mkdir $outdir

read_verilog -sv $files
read_xdc $xdc

set gen {}
if {[info exists ::env(GENERICS)] && $::env(GENERICS) ne ""} {
  foreach g $::env(GENERICS) { lappend gen -generic $g }
}
synth_design -top $top -part $part {*}$gen
opt_design
place_design
route_design

report_utilization    -file $outdir/utilization.rpt
report_timing_summary -file $outdir/timing.rpt
write_bitstream -force $outdir/$top.bit
