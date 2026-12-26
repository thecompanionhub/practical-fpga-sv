// debounce.sv - clean up a mechanical button.
// The output changes only after the (synchronized) input has been stable
// for STABLE_CYCLES clocks. Also gives a one-clock pulse on each press.
module debounce #(
  parameter int unsigned STABLE_CYCLES = 1_000_000  // 10 ms at 100 MHz
) (
  input  logic clk,
  input  logic btn_sync,   // already through sync_2ff
  output logic level,      // debounced button level
  output logic pressed     // one clock high when level goes 0 -> 1
);
  localparam int unsigned W = $clog2(STABLE_CYCLES + 1);

  logic [W-1:0] count = '0;
  logic         state = 1'b0;

  always_ff @(posedge clk) begin
    pressed <= 1'b0;
    if (btn_sync == state) begin
      count <= '0;                       // input agrees with output: idle
    end else if (count == W'(STABLE_CYCLES - 1)) begin
      count   <= '0;
      state   <= btn_sync;               // stable long enough: accept it
      pressed <= btn_sync;               // pulse only on the rising change
    end else begin
      count <= count + 1'b1;             // input differs: keep timing
    end
  end

  assign level = state;
endmodule
