// top_tangnano20k.sv - Project 4 on the Tang Nano 20K.
//   S1: arm / react.  S2: reset.  LED5 = GO light.
//   LED4..LED0: reaction time / 64 ms in binary (0..31, about 2 s).
module top_tangnano20k #(
  parameter logic BTN_ACTIVE_LOW = 1'b0  // match your board's buttons
) (
  input  logic       clk,      // 27 MHz
  input  logic       s1, s2,
  output logic [5:0] led_n     // active low
);
  logic s1_sync, s2_sync, press, rst;
  sync_2ff u_s1 (.clk(clk), .async_in(s1 ^ BTN_ACTIVE_LOW),
                 .sync_out(s1_sync));
  sync_2ff u_s2 (.clk(clk), .async_in(s2 ^ BTN_ACTIVE_LOW),
                 .sync_out(s2_sync));
  debounce #(.STABLE_CYCLES(270_000)) u_d1 (      // 10 ms at 27 MHz
    .clk(clk), .btn_sync(s1_sync), .level(), .pressed(press));
  debounce #(.STABLE_CYCLES(270_000)) u_d2 (
    .clk(clk), .btn_sync(s2_sync), .level(rst), .pressed());

  logic        go_light, early;
  logic [15:0] time_bcd;
  reaction_timer #(.TICKS_PER_MS(27_000)) u_game (
    .clk(clk), .rst(rst), .press(press), .go_light(go_light), .early(early),
    .time_bcd(time_bcd), .state_out());

  // BCD -> binary milliseconds, then keep bits [10:6] (units of 64 ms)
  logic [13:0] ms;
  assign ms = 14'(time_bcd[15:12]) * 14'd1000
            + 14'(time_bcd[11:8])  * 14'd100
            + 14'(time_bcd[7:4])   * 14'd10
            + 14'(time_bcd[3:0]);

  logic [4:0] bar;
  assign bar = (ms > 14'd2047) ? 5'h1F : ms[10:6];

  logic [21:0] blink = '0;                 // fast flash after a foul
  always_ff @(posedge clk) blink <= blink + 1'b1;

  logic [5:0] led;
  assign led   = early ? {6{blink[21]}} : {go_light, bar};
  assign led_n = ~led;
endmodule
