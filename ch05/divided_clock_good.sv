// divided_clock_good.sv - the same slow register, done with an enable.
module divided_clock_good (
  input  logic       clk,
  input  logic [7:0] d,
  output logic [7:0] q
);
  logic [3:0] div = '0;
  always_ff @(posedge clk) div <= div + 1'b1;

  logic slow_en;
  assign slow_en = (div == 4'd15);  // true one cycle in sixteen

  always_ff @(posedge clk)
    if (slow_en) q <= d;          // same clock, fewer updates
endmodule
