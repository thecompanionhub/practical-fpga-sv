// tb_blinky.sv - a quick look at blinky in simulation (not self-checking).
`timescale 1ns/1ps
module tb_blinky;
  logic clk = 1'b0;
  logic led;

  always #5 clk = ~clk;   // 100 MHz

  // Tiny parameters: the LED toggles every 5 clocks instead of every 50 M.
  blinky #(.CLK_HZ(10), .BLINK_HZ(1)) dut (.clk(clk), .led(led));

  initial begin
    $dumpfile("tb_blinky.vcd");
    $dumpvars(0, tb_blinky);
    repeat (40) @(posedge clk);
    $display("Simulation finished at %0t ns, led=%b", $time, led);
    $finish;
  end
endmodule
