// video_timing.sv - horizontal and vertical counters for a video mode.
// Defaults: 640 x 480 at 60 Hz (VESA), 800 x 525 pixel clocks in all,
// pixel clock 25.175 MHz nominal (25.0 or 25.2 MHz is close enough).
// All outputs are registered and line up with each other.
module video_timing #(
  parameter int unsigned H_ACTIVE = 640, H_FRONT = 16, H_SYNC = 96,
                         H_BACK   = 48,
  parameter int unsigned V_ACTIVE = 480, V_FRONT = 10, V_SYNC = 2,
                         V_BACK   = 33,
  parameter bit          H_POL = 1'b0,   // sync pulse level: 0 = low
  parameter bit          V_POL = 1'b0
) (
  input  logic        clk,               // pixel clock
  input  logic        rst,
  output logic [10:0] x,                 // pixel position, 0 at the left
  output logic [10:0] y,                 // line, 0 at the top
  output logic        active,            // x and y are inside the picture
  output logic        hsync,
  output logic        vsync,
  output logic        frame_start        // one clock, at x = 0, y = 0
);
  localparam int unsigned H_TOTAL = H_ACTIVE + H_FRONT + H_SYNC + H_BACK;
  localparam int unsigned V_TOTAL = V_ACTIVE + V_FRONT + V_SYNC + V_BACK;

  logic [10:0] hc = '0, vc = '0;

  always_ff @(posedge clk) begin
    if (rst) begin
      hc <= '0;
      vc <= '0;
    end else if (hc == 11'(H_TOTAL - 1)) begin
      hc <= '0;
      vc <= (vc == 11'(V_TOTAL - 1)) ? '0 : vc + 1'b1;
    end else begin
      hc <= hc + 1'b1;
    end
  end

  always_ff @(posedge clk) begin
    x           <= hc;
    y           <= vc;
    active      <= !rst && (hc < 11'(H_ACTIVE)) && (vc < 11'(V_ACTIVE));
    hsync       <= ((hc >= 11'(H_ACTIVE + H_FRONT)) &&
                    (hc <  11'(H_ACTIVE + H_FRONT + H_SYNC))) ? H_POL
                                                              : !H_POL;
    vsync       <= ((vc >= 11'(V_ACTIVE + V_FRONT)) &&
                    (vc <  11'(V_ACTIVE + V_FRONT + V_SYNC))) ? V_POL
                                                              : !V_POL;
    frame_start <= !rst && (hc == '0) && (vc == '0);
  end
endmodule
