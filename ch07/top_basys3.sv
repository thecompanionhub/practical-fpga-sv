// top_basys3.sv - Project 7 on the Basys 3. An MMCM makes 200 MHz
// from the 100 MHz clock; LFSRs feed sum8; the result's parity drives an
// LED so that synthesis cannot remove the logic. Change MODE and rebuild.
module top_basys3 #(
  parameter int MODE = 0
) (
  input  logic        clk,     // 100 MHz
  output logic [15:0] led
);
  logic clk_fast, locked;
  mmcm_200 u_mmcm (.clk_in(clk), .clk_out(clk_fast), .locked(locked));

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

  assign led = {14'd0, locked, parity};
endmodule
