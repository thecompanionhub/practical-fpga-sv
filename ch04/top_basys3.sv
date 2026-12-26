// top_basys3.sv - Project 4 on the Basys 3: the reaction-timer game.
//   btnC: arm / react.  btnU: reset.  Display: reaction time in ms.
module top_basys3
  import display_pkg::*;
(
  input  logic        clk,          // 100 MHz
  input  logic        btnC, btnU,
  output logic [15:0] led,
  output logic [6:0]  seg,
  output logic        dp,
  output logic [3:0]  an
);
  // ---- synchronize and debounce the buttons ----
  logic c_sync, u_sync, press, c_level, rst, u_pressed;
  sync_2ff u_sc (.clk(clk), .async_in(btnC), .sync_out(c_sync));
  sync_2ff u_su (.clk(clk), .async_in(btnU), .sync_out(u_sync));
  debounce #(.STABLE_CYCLES(1_000_000)) u_dc (
    .clk(clk), .btn_sync(c_sync), .level(c_level), .pressed(press));
  debounce #(.STABLE_CYCLES(1_000_000)) u_du (
    .clk(clk), .btn_sync(u_sync), .level(rst), .pressed(u_pressed));

  // ---- the game ----
  logic        go_light, early;
  logic [15:0] time_bcd;
  logic [2:0]  state;
  reaction_timer #(.TICKS_PER_MS(100_000)) u_game (
    .clk(clk), .rst(rst), .press(press), .go_light(go_light), .early(early),
    .time_bcd(time_bcd), .state_out(state));

  // ---- display: the time, or "EEEE" after a foul ----
  seg_t       seg_hi;
  logic       dp_hi;
  logic [3:0] en_hi;
  seg7_scan #(.CLK_HZ(100_000_000)) u_scan (
    .clk(clk), .value(early ? 16'hEEEE : time_bcd), .dp(4'b0000),
    .seg(seg_hi), .seg_dp(dp_hi), .digit_en(en_hi));
  assign seg = ~seg_hi;
  assign dp  = ~dp_hi;
  assign an  = ~en_hi;

  // LD15..LD13 show the state; LD0 is the GO light; LD1 follows btnC
  assign led = {state, 10'd0, u_pressed, c_level, go_light};
endmodule
