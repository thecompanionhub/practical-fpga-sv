// latch_fixed.sv - default assignment first, so every path assigns q.
module latch_fixed (
  input  logic       en,
  input  logic [3:0] d,
  output logic [3:0] q
);
  always_comb begin
    q = '0;            // default: covers every path through the block
    if (en) q = d;
  end
endmodule
