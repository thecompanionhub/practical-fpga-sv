// lfsr16.sv - 16-bit maximal-length Fibonacci LFSR (taps 16,14,13,11).
// Steps through all 65535 non-zero states. Good enough for a game delay.
module lfsr16 (
  input  logic        clk,
  input  logic        step,
  output logic [15:0] value
);
  logic [15:0] r = 16'hACE1;   // any non-zero seed
  always_ff @(posedge clk)
    if (step) r <= {r[14:0], r[15] ^ r[13] ^ r[12] ^ r[10]};
  assign value = r;
endmodule
