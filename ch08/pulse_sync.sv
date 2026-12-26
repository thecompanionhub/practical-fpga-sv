// pulse_sync.sv - move a single-clock pulse from clk_a to clk_b.
// A toggles a level on each pulse; B synchronizes the level and turns each
// change back into a one-clock pulse. Pulses in A must be at least a few B
// clocks apart, or two of them merge into one.
module pulse_sync (
  input  logic clk_a,
  input  logic pulse_a,
  input  logic clk_b,
  output logic pulse_b
);
  logic toggle_a = 1'b0;
  always_ff @(posedge clk_a) if (pulse_a) toggle_a <= !toggle_a;

  (* ASYNC_REG = "TRUE" *)
  logic [1:0] sync_b = '0;
  logic       last_b = 1'b0;
  always_ff @(posedge clk_b) begin
    sync_b <= {sync_b[0], toggle_a};
    last_b <= sync_b[1];
  end
  assign pulse_b = sync_b[1] ^ last_b;
endmodule
