// reset_sync.sv - asynchronous assert, synchronous de-assert.
// rst_n_in may go low at any time; rst_n_out goes high only on a clock edge.
module reset_sync #(parameter int STAGES = 2) (
  input  logic clk,
  input  logic rst_n_in,    // from a button or a PLL "locked" pin
  output logic rst_n_out    // safe to use as a reset in this clock domain
);
  (* ASYNC_REG = "TRUE" *)
  logic [STAGES-1:0] chain;

  always_ff @(posedge clk or negedge rst_n_in) begin
    if (!rst_n_in) chain <= '0;                         // assert at once
    else           chain <= {chain[STAGES-2:0], 1'b1};  // release in steps
  end

  assign rst_n_out = chain[STAGES-1];
endmodule
