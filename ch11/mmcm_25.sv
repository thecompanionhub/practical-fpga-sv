// mmcm_25.sv - AMD 7-series MMCM: 100 MHz in, 25 MHz pixel clock out.
//   VCO = 100 * 10.0 = 1000 MHz;  CLKOUT0 = 1000 / 40.0 = 25 MHz
// VESA 640 x 480 asks for 25.175 MHz; monitors accept 25.0 MHz.
module mmcm_25 (
  input  logic clk_in,
  output logic clk_out,
  output logic locked
);
  logic clk_fb, clk_fb_buf, clk0;
  MMCME2_BASE #(
    .CLKIN1_PERIOD    (10.0),
    .CLKFBOUT_MULT_F  (10.0),
    .DIVCLK_DIVIDE    (1),
    .CLKOUT0_DIVIDE_F (40.0)
  ) u_mmcm (
    .CLKIN1(clk_in), .CLKFBIN(clk_fb_buf), .CLKFBOUT(clk_fb),
    .CLKOUT0(clk0), .LOCKED(locked), .RST(1'b0), .PWRDWN(1'b0),
    .CLKFBOUTB(), .CLKOUT0B(), .CLKOUT1(), .CLKOUT1B(), .CLKOUT2(),
    .CLKOUT2B(), .CLKOUT3(), .CLKOUT3B(), .CLKOUT4(), .CLKOUT5(),
    .CLKOUT6()
  );
  BUFG u_bufg_fb  (.I(clk_fb), .O(clk_fb_buf));
  BUFG u_bufg_out (.I(clk0),   .O(clk_out));
endmodule
