// baud_gen.sv - a tick at RATE ticks per second, from a CLK_HZ clock.
// A phase accumulator adds RATE every clock and ticks each time it passes
// CLK_HZ, so the average rate is exact even when CLK_HZ / RATE is not a
// whole number. Each tick is one clock long.
module baud_gen #(
  parameter int unsigned CLK_HZ = 100_000_000,
  parameter int unsigned RATE   = 115_200 * 16   // 16x oversampling
) (
  input  logic clk,
  input  logic rst,
  output logic tick
);
  initial if (RATE * 2 > CLK_HZ)
    $error("baud_gen: RATE must be at most half of CLK_HZ");

  localparam int unsigned W = $clog2(CLK_HZ + RATE);
  logic [W-1:0] acc = '0;

  always_ff @(posedge clk) begin
    tick <= 1'b0;
    if (rst) begin
      acc <= '0;
    end else if (acc + W'(RATE) >= W'(CLK_HZ)) begin
      acc  <= acc + W'(RATE) - W'(CLK_HZ);
      tick <= 1'b1;
    end else begin
      acc  <= acc + W'(RATE);
    end
  end
endmodule
