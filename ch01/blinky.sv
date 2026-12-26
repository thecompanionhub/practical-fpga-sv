// blinky.sv - toggle an output at BLINK_HZ using a free-running counter.
// Synthesizable. Used unchanged on every board; only the parameters differ.
module blinky #(
  parameter int unsigned CLK_HZ   = 100_000_000, // board clock, in Hz
  parameter int unsigned BLINK_HZ = 1            // on/off cycles per second
) (
  input  logic clk,
  output logic led
);
  // Number of clock cycles in half a blink period.
  localparam int unsigned HALF = CLK_HZ / (2 * BLINK_HZ);
  localparam int unsigned W    = $clog2(HALF);

  logic [W-1:0] count = '0;   // power-up value, stored in the bitstream
  logic         state = 1'b0;

  always_ff @(posedge clk) begin
    if (count == W'(HALF - 1)) begin
      count <= '0;
      state <= ~state;
    end else begin
      count <= count + 1'b1;
    end
  end

  assign led = state;
endmodule
