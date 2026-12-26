// tmds_serdes_gowin.sv - send three TMDS channels and the TMDS clock on
// Gowin GW2A parts: four 10:1 serializers (OSER10) and four differential
// output buffers. clk_serial must be 5x clk_pixel, from the same PLL:
// OSER10 sends 10 bits per pixel clock on both edges of clk_serial.
// The Tang Nano 20K's HDMI pins are true LVDS pins, so they take the
// TLVDS_OBUF buffer; gowin_pack refuses the emulated ELVDS_OBUF there.
module tmds_serdes_gowin (
  input  logic       clk_pixel,     // 25.2 MHz
  input  logic       clk_serial,    // 126 MHz
  input  logic       rst,
  input  logic [9:0] sym0, sym1, sym2,
  output logic       tmds_clk_p, tmds_clk_n,
  output logic [2:0] tmds_d_p, tmds_d_n
);
  // The clock lane sends 1111100000 every pixel: one clock period.
  logic [9:0] lane [4];
  assign lane[0] = sym0;
  assign lane[1] = sym1;
  assign lane[2] = sym2;
  assign lane[3] = 10'b1111100000;

  logic [3:0] ser;
  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin : g_lane
      OSER10 u_ser (                 // D0 goes out first
        .Q(ser[i]),
        .D0(lane[i][0]), .D1(lane[i][1]), .D2(lane[i][2]),
        .D3(lane[i][3]), .D4(lane[i][4]), .D5(lane[i][5]),
        .D6(lane[i][6]), .D7(lane[i][7]), .D8(lane[i][8]),
        .D9(lane[i][9]),
        .PCLK(clk_pixel), .FCLK(clk_serial), .RESET(rst));
    end
    for (i = 0; i < 3; i = i + 1) begin : g_obuf
      TLVDS_OBUF u_obuf (.I(ser[i]), .O(tmds_d_p[i]), .OB(tmds_d_n[i]));
    end
  endgenerate
  TLVDS_OBUF u_obuf_c (.I(ser[3]), .O(tmds_clk_p), .OB(tmds_clk_n));
endmodule
