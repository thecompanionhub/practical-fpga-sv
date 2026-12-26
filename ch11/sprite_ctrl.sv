// sprite_ctrl.sv - move a 16 x 16 sprite once per frame: with four
// buttons, or bouncing off the edges by itself when BOUNCE = 1.
module sprite_ctrl #(
  parameter int unsigned SCREEN_W = 640, SCREEN_H = 480,
  parameter int unsigned SIZE = 16, STEP = 2,
  parameter bit          BOUNCE = 1'b0
) (
  input  logic       clk,
  input  logic       rst,
  input  logic       frame_start,     // move once per frame
  input  logic       up, down, left, right,
  output logic [9:0] sx,              // top left corner
  output logic [9:0] sy
);
  localparam logic [9:0] MAX_X = 10'(SCREEN_W - SIZE);
  localparam logic [9:0] MAX_Y = 10'(SCREEN_H - SIZE);
  logic dir_x = 1'b1, dir_y = 1'b1;     // 1 = right / down

  always_ff @(posedge clk) begin
    if (rst) begin
      sx <= 10'(SCREEN_W / 2 - SIZE / 2);
      sy <= 10'(SCREEN_H / 2 - SIZE / 2);
    end else if (frame_start) begin
      if (BOUNCE) begin
        if (dir_x) begin
          if (sx >= MAX_X - 10'(STEP)) dir_x <= 1'b0;
          sx <= (sx >= MAX_X - 10'(STEP)) ? MAX_X : sx + 10'(STEP);
        end else begin
          if (sx <= 10'(STEP)) dir_x <= 1'b1;
          sx <= (sx <= 10'(STEP)) ? '0 : sx - 10'(STEP);
        end
        if (dir_y) begin
          if (sy >= MAX_Y - 10'(STEP)) dir_y <= 1'b0;
          sy <= (sy >= MAX_Y - 10'(STEP)) ? MAX_Y : sy + 10'(STEP);
        end else begin
          if (sy <= 10'(STEP)) dir_y <= 1'b1;
          sy <= (sy <= 10'(STEP)) ? '0 : sy - 10'(STEP);
        end
      end else begin
        if (right && sx < MAX_X - 10'(STEP)) sx <= sx + 10'(STEP);
        if (left  && sx >= 10'(STEP))        sx <= sx - 10'(STEP);
        if (down  && sy < MAX_Y - 10'(STEP)) sy <= sy + 10'(STEP);
        if (up    && sy >= 10'(STEP))        sy <= sy - 10'(STEP);
      end
    end
  end
endmodule
