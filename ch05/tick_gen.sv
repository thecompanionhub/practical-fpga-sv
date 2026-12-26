// tick_gen.sv - a one-clock pulse TICK_HZ times per second.
// Use it as a clock enable instead of making a slower clock.
module tick_gen #(
  parameter int unsigned CLK_HZ  = 100_000_000,
  parameter int unsigned TICK_HZ = 1_000
) (
  input  logic clk,
  input  logic rst,
  output logic tick
);
  localparam int unsigned DIV = CLK_HZ / TICK_HZ;
  localparam int unsigned W   = (DIV > 1) ? $clog2(DIV) : 1;

  // Integer division: say so at elaboration if the rate is not exact.
  initial if (CLK_HZ % TICK_HZ != 0)
    $warning("tick_gen: %0d Hz does not divide %0d Hz exactly",
             TICK_HZ, CLK_HZ);

  logic [W-1:0] count = '0;
  always_ff @(posedge clk) begin
    if (rst || tick) count <= '0;
    else             count <= count + 1'b1;
  end
  assign tick = (count == W'(DIV - 1));
endmodule
