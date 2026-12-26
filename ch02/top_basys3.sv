// top_basys3.sv - Project 2 on the Basys 3: switches shown as 4 hex digits.
module top_basys3
  import display_pkg::*;
(
  input  logic        clk,     // 100 MHz
  input  logic [15:0] sw,
  output logic [15:0] led,
  output logic [6:0]  seg,     // CA..CG, active LOW on this board
  output logic        dp,      // active low
  output logic [3:0]  an       // digit anodes, active low
);
  seg_t       seg_hi;
  logic       dp_hi;
  logic [3:0] en_hi;

  seg7_scan #(.CLK_HZ(100_000_000)) u_scan (
    .clk      (clk),
    .value    (sw),
    .dp       (4'b0000),
    .seg      (seg_hi),
    .seg_dp   (dp_hi),
    .digit_en (en_hi)
  );

  // The Basys 3 display is common-anode: drive 0 to light a segment.
  assign seg = ~seg_hi;
  assign dp  = ~dp_hi;
  assign an  = ~en_hi;
  assign led = sw;           // echo the switches on the LEDs as well
endmodule
