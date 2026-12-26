// dvi_encode.sv - the three TMDS channels of a DVI link. Portable: the
// serializers that send the symbols are vendor-specific, and separate.
module dvi_encode (
  input  logic       clk_pixel,
  input  logic       rst,
  input  logic [7:0] r, g, b,
  input  logic       de, hs, vs,
  output logic [9:0] sym0, sym1, sym2    // blue, green, red
);
  // channel 0 is blue and carries the sync signals during blanking
  tmds_encoder u_enc0 (.clk(clk_pixel), .rst(rst), .de(de), .d(b),
                       .c({vs, hs}), .q(sym0));
  tmds_encoder u_enc1 (.clk(clk_pixel), .rst(rst), .de(de), .d(g),
                       .c(2'b00), .q(sym1));
  tmds_encoder u_enc2 (.clk(clk_pixel), .rst(rst), .de(de), .d(r),
                       .c(2'b00), .q(sym2));
endmodule
