// divided_clock_bad.sv - DON'T: a counter bit used as a clock.
module divided_clock_bad (
  input  logic       clk,
  input  logic [7:0] d,
  output logic [7:0] q
);
  logic [3:0] div = '0;
  always_ff @(posedge clk) div <= div + 1'b1;

  // div[3] is ordinary logic. Using it as a clock puts a slow, skewed,
  // unconstrained clock on general routing.
  always_ff @(posedge div[3]) q <= d;
endmodule
