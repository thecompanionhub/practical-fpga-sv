// video_core.sv - Project 11: timing, sprite, frame buffer and renderer,
// everything except the clock and the output pins. Runs on the pixel
// clock. paint = 1 draws the sprite's trail into the frame buffer.
module video_core #(
  parameter bit    BOUNCE    = 1'b0,
  parameter        INIT_FILE = "picture.hex"   // a file name
) (
  input  logic       clk,            // pixel clock, about 25 MHz
  input  logic       rst,
  input  logic       mode,           // 0: color bars, 1: frame buffer
  input  logic       paint,
  input  logic       up, down, left, right,
  output logic [7:0] r, g, b,
  output logic       de, hs, vs
);
  logic [10:0] x, y;
  logic        active, hsync, vsync, frame_start;
  video_timing u_timing (.clk(clk), .rst(rst), .x(x), .y(y),
    .active(active), .hsync(hsync), .vsync(vsync),
    .frame_start(frame_start));

  logic [9:0] sx, sy;
  sprite_ctrl #(.BOUNCE(BOUNCE)) u_sprite (.clk(clk), .rst(rst),
    .frame_start(frame_start), .up(up), .down(down), .left(left),
    .right(right), .sx(sx), .sy(sy));

  // Painting: once a frame, color the frame buffer pixel under the
  // center of the sprite orange (palette entry 14).
  logic [7:0] fb_rx;
  logic [6:0] fb_ry;
  logic [3:0] fb_pixel;
  frame_buffer #(.INIT_FILE(INIT_FILE)) u_fb (.clk(clk),
    .rd_x(fb_rx), .rd_y(fb_ry), .rd_pixel(fb_pixel),
    .wr_en(paint && frame_start),
    .wr_x(8'((sx + 10'd8) >> 2)), .wr_y(7'((sy + 10'd8) >> 2)),
    .wr_pixel(4'hE));

  renderer u_render (.clk(clk), .mode(mode), .x(x), .y(y),
    .active(active), .hsync(hsync), .vsync(vsync), .sx(sx), .sy(sy),
    .fb_x(fb_rx), .fb_y(fb_ry), .fb_pixel(fb_pixel),
    .r(r), .g(g), .b(b), .de(de), .hs(hs), .vs(vs));
endmodule
