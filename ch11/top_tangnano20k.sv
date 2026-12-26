// top_tangnano20k.sv - Project 11 on the Tang Nano 20K: 640 x 480 DVI on
// the HDMI connector. The sprite bounces by itself. S1 switches between
// color bars and the frame buffer; S2 paints the sprite's trail.
module top_tangnano20k #(
  parameter bit BTN_ACTIVE_LOW = 1'b0  // check your board (Chapter 4)
) (
  input  logic       clk,              // 27 MHz
  input  logic       btn_s1,
  input  logic       btn_s2,
  output logic       tmds_clk_p, tmds_clk_n,
  output logic [2:0] tmds_d_p, tmds_d_n,
  output logic [5:0] led_n
);
  // ---- clocks: 126 MHz serial, and 126 / 5 = 25.2 MHz pixel ----
  logic clk_serial, clk_pixel, locked;
  video_clocks u_clk (.clock_in(clk), .clk_serial(clk_serial),
                      .clk_pixel(clk_pixel), .locked(locked));

  logic rst_n, rst;
  reset_sync u_rst (.clk(clk_pixel), .rst_n_in(locked), .rst_n_out(rst_n));
  assign rst = !rst_n;

  // ---- buttons: S1 toggles the mode, S2 held paints ----
  logic p1, p2, s1, s2, s1_press, mode = 1'b0;
  assign p1 = BTN_ACTIVE_LOW ? !btn_s1 : btn_s1;   // 1 = pressed
  assign p2 = BTN_ACTIVE_LOW ? !btn_s2 : btn_s2;
  sync_2ff u_s1 (.clk(clk_pixel), .async_in(p1), .sync_out(s1));
  sync_2ff u_s2 (.clk(clk_pixel), .async_in(p2), .sync_out(s2));
  debounce #(.STABLE_CYCLES(252_000)) u_db (.clk(clk_pixel), // 10 ms
    .btn_sync(s1), .level(), .pressed(s1_press));
  always_ff @(posedge clk_pixel) if (s1_press) mode <= !mode;

  logic [7:0] r, g, b;
  logic       de, hs, vs;
  video_core #(.BOUNCE(1'b1)) u_core (.clk(clk_pixel), .rst(rst),
    .mode(mode), .paint(s2), .up(1'b0), .down(1'b0), .left(1'b0),
    .right(1'b0), .r(r), .g(g), .b(b), .de(de), .hs(hs), .vs(vs));

  logic [9:0] sym0, sym1, sym2;
  dvi_encode u_enc (.clk_pixel(clk_pixel), .rst(rst), .r(r), .g(g),
    .b(b), .de(de), .hs(hs), .vs(vs),
    .sym0(sym0), .sym1(sym1), .sym2(sym2));
  tmds_serdes_gowin u_ser (.clk_pixel(clk_pixel), .clk_serial(clk_serial),
    .rst(rst), .sym0(sym0), .sym1(sym1), .sym2(sym2),
    .tmds_clk_p(tmds_clk_p), .tmds_clk_n(tmds_clk_n),
    .tmds_d_p(tmds_d_p), .tmds_d_n(tmds_d_n));

  assign led_n = ~{4'b0000, mode, locked};
endmodule
