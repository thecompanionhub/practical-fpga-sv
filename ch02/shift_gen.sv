// shift_gen.sv - N delay stages: a generate loop of reg_en instances.
module shift_gen #(
  parameter int W      = 8,  // data width
  parameter int STAGES = 4   // number of register stages, at least 1
) (
  input  logic         clk,
  input  logic [W-1:0] d,
  output logic [W-1:0] q
);
  logic [W-1:0] pipe [STAGES+1];   // pipe[0] = input, pipe[STAGES] = output
  assign pipe[0] = d;

  for (genvar i = 0; i < STAGES; i++) begin : g_stage
    reg_en #(.W(W)) u_reg (
      .clk (clk),
      .rst (1'b0),
      .en  (1'b1),
      .d   (pipe[i]),
      .q   (pipe[i+1])
    );
  end

  assign q = pipe[STAGES];
endmodule
