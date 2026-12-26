// video_clocks.sv - the two HDMI clocks on the Tang Nano 20K. An rPLL
// makes the 126 MHz serial clock (settings from gowin_pll):
//   CLKOUT = 27 * (13 + 1) / (2 + 1) = 126 MHz;  VCO = 126 * 4 = 504 MHz
// and a CLKDIV divides it by 5 for the 25.2 MHz pixel clock, so the two
// clocks keep a fixed phase relationship, as the serializers need.
module video_clocks (
  input  logic clock_in,     // 27 MHz
  output logic clk_serial,   // 126 MHz
  output logic clk_pixel,    // 25.2 MHz
  output logic locked
);
  rPLL #(
    .FCLKIN    ("27.0"),
    .IDIV_SEL  (2),          // input divider  = 3
    .FBDIV_SEL (13),         // feedback divider = 14
    .ODIV_SEL  (4)           // VCO / 4 at the output divider
  ) u_pll (
    .CLKIN   (clock_in),
    .CLKOUT  (clk_serial),
    .LOCK    (locked),
    .CLKOUTP (), .CLKOUTD (), .CLKOUTD3 (),
    .RESET   (1'b0), .RESET_P (1'b0), .CLKFB (1'b0),
    .FBDSEL  (6'b0), .IDSEL (6'b0), .ODSEL (6'b0),
    .PSDA    (4'b0), .DUTYDA (4'b0), .FDLY (4'b0)
  );

  CLKDIV #(.DIV_MODE("5")) u_div (.HCLKIN(clk_serial), .RESETN(locked),
                                  .CALIB(1'b0), .CLKOUT(clk_pixel));
endmodule
