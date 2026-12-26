// fir_pipe.sv - Project 17: the same filter in transposed form, pipelined.
// Each new sample is multiplied by every coefficient at once; each tap
// adds its product to the partial sum from the tap after it. No path
// holds more than one multiplier or one adder, and the structure matches
// a chain of DSP slices. Latency: 4 clocks from in_valid to out_valid.
module fir_pipe
  import fir_coeffs_pkg::*;
(
  input  logic               clk,
  input  logic               rst,
  input  logic               in_valid,
  input  logic signed [15:0] x,
  output logic               out_valid,
  output logic signed [15:0] y
);
  localparam int unsigned AW = 32 + $clog2(NTAPS);

  logic signed [15:0]   x_q = '0;       // stage 1: the input, registered
  logic signed [31:0]   m   [NTAPS];    // stage 2: the products
  logic signed [AW-1:0] acc [NTAPS];    // stage 3: the partial sums
  logic                 v1 = 1'b0, v2 = 1'b0, v3 = 1'b0;

  always_ff @(posedge clk) begin
    v1 <= in_valid && !rst;
    v2 <= v1 && !rst;
    v3 <= v2 && !rst;
    if (in_valid) x_q <= x;
    if (v1)
      for (int k = 0; k < NTAPS; k++) m[k] <= $signed(H[16*k +: 16]) * x_q;
    if (v2) begin
      for (int k = 0; k < NTAPS - 1; k++) acc[k] <= acc[k + 1] + AW'(m[k]);
      acc[NTAPS - 1] <= AW'(m[NTAPS - 1]);
    end
    if (rst)                          // empty the partial sums
      for (int k = 0; k < NTAPS; k++) acc[k] <= '0;
  end

  fir_round_sat #(.AW(AW)) u_out (.clk(clk), .rst(rst), .in_valid(v3),
    .acc(acc[0]), .out_valid(out_valid), .y(y));
endmodule
