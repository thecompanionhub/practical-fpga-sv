// pll_216.sv - Gowin rPLL: 27 MHz in, 216 MHz out. Settings from the
// gowin_pll tool (Project Apicula), checked against these rules:
//   CLKOUT = FCLKIN * (FBDIV_SEL + 1) / (IDIV_SEL + 1)  = 27 * 8 / 1
//   VCO    = CLKOUT * 2 * (ODIV_SEL / 2)                 = 216 * 4 = 864
//   VCO must be 500-1250 MHz; PFD = FCLKIN / (IDIV_SEL + 1) = 27 MHz
module pll_216 (
  input  logic clock_in,     // 27 MHz
  output logic clock_out,    // 216 MHz
  output logic locked
);
  rPLL #(
    .FCLKIN    ("27.0"),
    .IDIV_SEL  (0),          // input divider  = 1
    .FBDIV_SEL (7),          // feedback divider = 8
    .ODIV_SEL  (4)           // VCO / 4 at the output divider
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
