// fir_direct.sv - Project 17: a direct-form FIR filter, the obvious way.
// All the products and the whole sum are one combinational path, which
// limits the clock rate. Q1.15 in, Q1.15 coefficients, Q1.15 out with
// rounding and saturation. Latency: 2 clocks from in_valid to out_valid.
module fir_direct
  import fir_coeffs_pkg::*;
(
  input  logic               clk,
  input  logic               rst,
  input  logic               in_valid,
  input  logic signed [15:0] x,
  output logic               out_valid,
  output logic signed [15:0] y
);
  localparam int unsigned AW = 32 + $clog2(NTAPS);  // 36 bits: no overflow

  logic signed [15:0]   d [NTAPS];    // the delay line: x[n] ... x[n-15]
  logic signed [AW-1:0] sum;
  logic                 v1 = 1'b0;

  always_ff @(posedge clk) begin
    v1 <= in_valid && !rst;
    if (rst) begin
      for (int k = 0; k < NTAPS; k++) d[k] <= '0;
    end else if (in_valid) begin
      d[0] <= x;
      for (int k = 1; k < NTAPS; k++) d[k] <= d[k - 1];
    end
  end

  // sum of h[k] * x[n-k]: 16 multipliers and 15 adders in one clock
  always_comb begin
    sum = '0;
    for (int k = 0; k < NTAPS; k++)
      sum += AW'($signed(H[16*k +: 16]) * d[k]);
  end

  fir_round_sat #(.AW(AW)) u_out (.clk(clk), .rst(rst), .in_valid(v1),
    .acc(sum), .out_valid(out_valid), .y(y));
endmodule
