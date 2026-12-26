// hex7seg.sv - Project 2: one hex digit to a 7-segment pattern.
// Output is active high, bit order {g,f,e,d,c,b,a}. Purely combinational.
module hex7seg
  import display_pkg::*;
(
  input  logic [3:0] hex,
  output seg_t       seg
);
  always_comb seg = hex_to_seg(hex);
endmodule
