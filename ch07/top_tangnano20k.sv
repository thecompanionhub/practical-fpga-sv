// top_tangnano20k.sv - Project 7 on the Tang Nano 20K. A PLL makes 216 MHz
// from the 27 MHz crystal; LFSRs feed sum8; the result's parity drives an
// LED so that synthesis cannot remove the logic. Change MODE and rebuild.
module top_tangnano20k #(
  parameter int MODE = 0
) (
  input  logic       clk,      // 27 MHz
  output logic [5:0] led_n
);
  logic clk_fast, locked;
  pll_216 u_pll (.clock_in(clk), .clock_out(clk_fast), .locked(locked));

  // Eight words of pseudo-random input, from one LFSR and a shift register
  logic [15:0] rnd;
  lfsr16 u_lfsr (.clk(clk_fast), .step(1'b1), .value(rnd));
  logic [15:0] x [8];
  always_ff @(posedge clk_fast) begin
    x[0] <= rnd;
    for (int i = 1; i < 8; i++) x[i] <= x[i-1] ^ {x[i-1][0], x[i-1][15:1]};
  end

  logic [18:0] y;
  sum8 #(.MODE(MODE)) u_sum (.clk(clk_fast), .x(x), .y(y));

  logic parity = 1'b0;
  always_ff @(posedge clk_fast) parity <= ^y;

  assign led_n = ~{4'b0000, locked, parity};
endmodule
