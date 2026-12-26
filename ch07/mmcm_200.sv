// mmcm_200.sv - AMD 7-series MMCM: 100 MHz in, 200 MHz out (Vivado).
//   VCO    = 100 MHz * CLKFBOUT_MULT_F / DIVCLK_DIVIDE = 100 * 10 / 1
//          = 1000 MHz (Artix-7 -1 range: 600 to 1200 MHz)
//   CLKOUT0 = VCO / CLKOUT0_DIVIDE_F = 1000 / 5 = 200 MHz
module mmcm_200 (
  input  logic clk_in,      // 100 MHz from the board oscillator
  output logic clk_out,     // 200 MHz on a global clock buffer
  output logic locked
);
  logic clk_fb, clk_fb_buf, clk0;

  MMCME2_BASE #(
    .CLKIN1_PERIOD    (10.0),      // ns, so the tool knows the input
    .CLKFBOUT_MULT_F  (10.0),
    .DIVCLK_DIVIDE    (1),
    .CLKOUT0_DIVIDE_F (5.0)
  ) u_mmcm (
    .CLKIN1   (clk_in),
    .CLKFBIN  (clk_fb_buf),
    .CLKFBOUT (clk_fb),
    .CLKOUT0  (clk0),
    .LOCKED   (locked),
    .RST      (1'b0),
    .PWRDWN   (1'b0),
    .CLKFBOUTB(), .CLKOUT0B(), .CLKOUT1(), .CLKOUT1B(), .CLKOUT2(),
    .CLKOUT2B(), .CLKOUT3(), .CLKOUT3B(), .CLKOUT4(), .CLKOUT5(),
    .CLKOUT6()
  );

  BUFG u_bufg_fb  (.I(clk_fb), .O(clk_fb_buf));   // feedback path
  BUFG u_bufg_out (.I(clk0),   .O(clk_out));      // onto a clock network
endmodule
