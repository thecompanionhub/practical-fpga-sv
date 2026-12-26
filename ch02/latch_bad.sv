// latch_bad.sv - DON'T: an incomplete if/else in combinational logic.
module latch_bad (
  input  logic       en,
  input  logic [3:0] d,
  output logic [3:0] q
);
  always @* begin      // plain Verilog style: no warning from the language
    if (en) q = d;     // when en == 0, q must hold its old value -> latch
  end
endmodule
