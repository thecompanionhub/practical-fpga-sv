// priority_enc.sv - unique case for a decoder, priority case for an encoder.
module priority_enc (
  input  logic [1:0] sel,
  input  logic [3:0] req,
  output logic [3:0] onehot,   // decoder output
  output logic [1:0] grant,    // index of highest-priority request
  output logic       any
);
  // Decoder: exactly one item matches, and every value of sel is listed.
  always_comb begin
    unique case (sel)
      2'd0: onehot = 4'b0001;
      2'd1: onehot = 4'b0010;
      2'd2: onehot = 4'b0100;
      2'd3: onehot = 4'b1000;
    endcase
  end

  // Encoder: several bits may be set; the first match wins (bit 3 highest).
  always_comb begin
    grant = 2'd0;
    any   = 1'b1;
    priority casez (req)
      4'b1???: grant = 2'd3;
      4'b01??: grant = 2'd2;
      4'b001?: grant = 2'd1;
      4'b0001: grant = 2'd0;
      default: any   = 1'b0;
    endcase
  end
endmodule
