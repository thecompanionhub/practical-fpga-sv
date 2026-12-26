// pkg_demo.sv - using a package, an enum and a packed struct.
module pkg_demo
  import display_pkg::*;
(
  input  digit_t digit,        // one 5-bit port carries dp and value
  output seg_t   seg,
  output logic   dp
);
  assign seg = hex_to_seg(digit.value);
  assign dp  = digit.dp;
endmodule
