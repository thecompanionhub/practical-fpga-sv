// pll_50.sv - Gowin rPLL: 27 MHz in, about 50.14 MHz out (gowin_pll).
//   CLKOUT = 27 * (12 + 1) / (6 + 1) = 50.143 MHz
//   VCO    = 50.143 * 16 = 802 MHz (inside 500-1250 MHz)
// Not exactly 50 MHz, and it does not need to be: the two clocks only
// have to be unrelated, which is the whole point of this project.
module pll_50 (
  input  logic clock_in,     // 27 MHz
  output logic clock_out,    // 50.143 MHz
  output logic locked
);
  rPLL #(
    .FCLKIN    ("27.0"),
    .IDIV_SEL  (6),          // input divider  = 7
    .FBDIV_SEL (12),         // feedback divider = 13
    .ODIV_SEL  (16)          // VCO / 16 at the output divider
  ) u_pll (
    .CLKIN   (clock_in),
    .CLKOUT  (clock_out),
    .LOCK    (locked),
    .CLKOUTP (), .CLKOUTD (), .CLKOUTD3 (),
    .RESET   (1'b0), .RESET_P (1'b0), .CLKFB (1'b0),
    .FBDSEL  (6'b0), .IDSEL (6'b0), .ODSEL (6'b0),
    .PSDA    (4'b0), .DUTYDA (4'b0), .FDLY (4'b0)
  );
endmodule
