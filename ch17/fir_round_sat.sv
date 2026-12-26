// fir_round_sat.sv - Project 17: turn a wide Q.30 accumulator into Q1.15.
// Rounds to nearest (halves up) by adding half of the last kept bit, then
// clamps to the 16-bit range instead of letting the value wrap around.
module fir_round_sat #(
  parameter int unsigned AW = 36           // accumulator width
) (
  input  logic                 clk,
  input  logic                 rst,
  input  logic                 in_valid,
  input  logic signed [AW-1:0] acc,        // Q(AW-30).30
  output logic                 out_valid,
  output logic signed [15:0]   y           // Q1.15
);
  localparam logic signed [AW-1:0] HALF = AW'(1) <<< 14;
  localparam logic signed [AW-16:0] MAXV = (AW-15)'(32767);
  localparam logic signed [AW-16:0] MINV = -(AW-15)'(32768);

  logic signed [AW-16:0] shifted;           // the value in units of 2**-15
  assign shifted = (AW-15)'((acc + HALF) >>> 15);   // round, then drop

  always_ff @(posedge clk) begin
    out_valid <= in_valid && !rst;
    if (in_valid) begin
      if      (shifted > MAXV) y <= 16'sh7FFF;         // too big: clamp
      else if (shifted < MINV) y <= -16'sh8000;        // too small: clamp
      else                     y <= shifted[15:0];
    end
  end
endmodule
