// renderer.sv - Project 11: what to draw at each pixel.
//   mode 0: eight color bars;  mode 1: the frame buffer, 4x enlarged
//   and in both: a round 16 x 16 sprite at (sx, sy).
// Two pipeline stages: the outputs are two clocks behind the inputs, so
// the sync signals are delayed by two clocks to match.
module renderer (
  input  logic        clk,
  input  logic        mode,
  // from video_timing
  input  logic [10:0] x,
  /* verilator lint_off UNUSEDSIGNAL */
  input  logic [10:0] y,              // never above 524: bit 10 unused
  /* verilator lint_on UNUSEDSIGNAL */
  input  logic        active,
  input  logic        hsync,
  input  logic        vsync,
  // the sprite
  input  logic [9:0]  sx,
  input  logic [9:0]  sy,
  // frame buffer read port (one clock of latency)
  output logic [7:0]  fb_x,
  output logic [6:0]  fb_y,
  input  logic [3:0]  fb_pixel,
  // to the screen
  output logic [7:0]  r, g, b,
  output logic        de,             // data enable: inside the picture
  output logic        hs, vs
);
  // 16 colors, the same as in gen_picture.py
  function automatic logic [23:0] palette(input logic [3:0] i);
    case (i)
      4'h0: return 24'h000000;  4'h1: return 24'hFFFFFF;
      4'h2: return 24'hFF0000;  4'h3: return 24'h00FF00;
      4'h4: return 24'h0000FF;  4'h5: return 24'hFFFF00;
      4'h6: return 24'h00FFFF;  4'h7: return 24'hFF00FF;
      4'h8: return 24'h808080;  4'h9: return 24'h1B4F72;
      4'hA: return 24'h117A65;  4'hB: return 24'hB9770E;
      4'hC: return 24'h282828;  4'hD: return 24'hD4E6F1;
      4'hE: return 24'hFF8000;  default: return 24'h600080;
    endcase
  endfunction

  // Inside a circle of radius 7.5 centered in the 16 x 16 box? With
  // u = 2x - 15 and v = 2y - 15, the test is u*u + v*v < 15*15.
  function automatic logic in_ball(input logic [3:0] px, py);
    logic signed [5:0] u, v;
    u = 6'(signed'({2'b00, px}) * 2 - 15);
    v = 6'(signed'({2'b00, py}) * 2 - 15);
    return (u * u + v * v) < 12'sd225;
  endfunction

  // ---- stage 0 -> 1: frame buffer address, bar color, sprite test ----
  assign fb_x = x[9:2];               // 640 / 4 = 160
  assign fb_y = y[8:2];               // 480 / 4 = 120

  logic [3:0] bar1;
  logic       in_sprite1, active1, hs1, vs1;
  logic [9:0] dx, dy;                 // position inside the sprite box
  assign dx = x[9:0] - sx;
  assign dy = y[9:0] - sy;

  always_ff @(posedge clk) begin
    // eight bars, 80 pixels wide
    if      (x < 11'd80)  bar1 <= 4'h1;   // white
    else if (x < 11'd160) bar1 <= 4'h5;   // yellow
    else if (x < 11'd240) bar1 <= 4'h6;   // cyan
    else if (x < 11'd320) bar1 <= 4'h3;   // green
    else if (x < 11'd400) bar1 <= 4'h7;   // magenta
    else if (x < 11'd480) bar1 <= 4'h2;   // red
    else if (x < 11'd560) bar1 <= 4'h4;   // blue
    else                  bar1 <= 4'h0;   // black
    in_sprite1 <= (dx < 10'd16) && (dy < 10'd16)
                  && in_ball(dx[3:0], dy[3:0]);
    active1 <= active;
    hs1     <= hsync;
    vs1     <= vsync;
  end

  // ---- stage 1 -> 2: choose the color ----
  always_ff @(posedge clk) begin
    logic [23:0] c;
    if (in_sprite1)  c = 24'hFF8000;          // orange
    else if (mode)   c = palette(fb_pixel);
    else             c = palette(bar1);
    {r, g, b} <= active1 ? c : 24'h000000;    // black outside the picture
    de <= active1;
    hs <= hs1;
    vs <= vs1;
  end
endmodule
