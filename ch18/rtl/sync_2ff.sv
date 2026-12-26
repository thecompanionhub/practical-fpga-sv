// sync_2ff.sv - bring an asynchronous signal (a button, a switch) into the
// clock domain. STAGES flip-flops in series; 2 is the usual minimum.
module sync_2ff #(
  parameter int    STAGES = 2,
  parameter logic  INIT   = 1'b0
) (
  input  logic clk,
  input  logic async_in,
  output logic sync_out
);
  (* ASYNC_REG = "TRUE" *)        // Vivado: keep these flops close together
  logic [STAGES-1:0] chain = {STAGES{INIT}};

  always_ff @(posedge clk)
    chain <= {chain[STAGES-2:0], async_in};

  assign sync_out = chain[STAGES-1];
endmodule
