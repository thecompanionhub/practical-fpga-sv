// reset_styles.sv - the same 8-bit register with each kind of reset.
module reset_styles (
  input  logic       clk,
  input  logic       rst,       // active-high synchronous reset
  input  logic       arst_n,    // active-low asynchronous reset
  input  logic [7:0] d,
  output logic [7:0] q_sync, q_async, q_none
);
  // Synchronous: the reset is just another input, sampled on the edge.
  always_ff @(posedge clk)
    if (rst) q_sync <= '0;
    else     q_sync <= d;

  // Asynchronous: the reset is in the sensitivity list and acts at once.
  always_ff @(posedge clk or negedge arst_n)
    if (!arst_n) q_async <= '0;
    else         q_async <= d;

  // No reset: relies on the power-up value stored in the bitstream.
  logic [7:0] r_none = 8'h00;
  always_ff @(posedge clk) r_none <= d;
  assign q_none = r_none;
endmodule
