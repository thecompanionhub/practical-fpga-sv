// top_basys3.sv - Project 11 on the Basys 3: 640 x 480 VGA.
//   btnU, btnD, btnL, btnR move the sprite; btnC resets.
//   sw[0] = 0: color bars, 1: the frame buffer. sw[1]: paint the trail.
module top_basys3 (
  input  logic       clk,            // 100 MHz
  input  logic       btnC, btnU, btnD, btnL, btnR,
  input  logic [1:0] sw,
  output logic [3:0] vgaRed, vgaGreen, vgaBlue,
  output logic       Hsync, Vsync,
  output logic [1:0] led
);
  logic clk_pixel, locked;
  mmcm_25 u_mmcm (.clk_in(clk), .clk_out(clk_pixel), .locked(locked));

  logic rst_n;
  reset_sync u_rst (.clk(clk_pixel), .rst_n_in(locked && !btnC),
                    .rst_n_out(rst_n));

  // Buttons are read once a frame, so they need no debouncing: a bounce
  // lasts far less than the 16.7 ms between frames.
  logic [5:0] in_s;
  logic [5:0] in_raw;
  assign in_raw = {sw[1], sw[0], btnR, btnL, btnD, btnU};
  for (genvar i = 0; i < 6; i++) begin : g_sync
    sync_2ff u_s (.clk(clk_pixel), .async_in(in_raw[i]),
                  .sync_out(in_s[i]));
  end

  logic [7:0] r, g, b;
  /* verilator lint_off UNUSEDSIGNAL */
  logic       de;                    // VGA has no data enable pin
  /* verilator lint_on UNUSEDSIGNAL */
  video_core u_core (.clk(clk_pixel), .rst(!rst_n), .mode(in_s[4]),
    .paint(in_s[5]), .up(in_s[0]), .down(in_s[1]), .left(in_s[2]),
    .right(in_s[3]), .r(r), .g(g), .b(b), .de(de), .hs(Hsync),
    .vs(Vsync));

  // The Basys 3 has a 4-bit resistor ladder per color: keep the top
  // four bits of each 8-bit value.
  /* verilator lint_off UNUSEDSIGNAL */
  logic [23:0] rgb;
  /* verilator lint_on UNUSEDSIGNAL */
  assign rgb = {r, g, b};
  assign vgaRed   = rgb[23:20];
  assign vgaGreen = rgb[15:12];
  assign vgaBlue  = rgb[7:4];
  assign led      = {in_s[4], locked};
endmodule
