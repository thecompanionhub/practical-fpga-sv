// top_basys3.sv - Project 5 on the Basys 3: LED dimmer and servo driver.
//   sw[7:0]  brightness of all 16 LEDs     sw[15:8]  servo position
//   btnC     toggles "breathing" mode      JA1       servo signal
//   display  servo position | brightness, in hex
module top_basys3
  import display_pkg::*;
  import gamma_pkg::*;
(
  input  logic        clk,
  input  logic [15:0] sw,
  input  logic        btnC,
  output logic [15:0] led,
  output logic [6:0]  seg,
  output logic        dp,
  output logic [3:0]  an,
  output logic [0:0]  ja          // Pmod JA pin 1
);
  localparam int unsigned CLK_HZ = 100_000_000;

  // ---- breathing-mode toggle ----
  logic c_sync, toggle, breathing = 1'b0;
  sync_2ff u_sync (.clk(clk), .async_in(btnC), .sync_out(c_sync));
  debounce #(.STABLE_CYCLES(1_000_000)) u_deb (
    .clk(clk), .btn_sync(c_sync), .level(), .pressed(toggle));
  always_ff @(posedge clk) if (toggle) breathing <= !breathing;

  // ---- brightness: switches or the breathing ramp, then gamma ----
  logic [7:0] ramp, level;
  breathe #(.CLK_HZ(CLK_HZ)) u_breathe (.clk(clk), .rst(1'b0), .level(ramp));
  assign level = gamma2(breathing ? ramp : sw[7:0]);

  // ---- one PWM for all LEDs, at 100 MHz / 256 / 16 = about 24 kHz ----
  logic pwm_en, pwm_out;
  logic [3:0] pre = '0;
  always_ff @(posedge clk) pre <= pre + 1'b1;
  assign pwm_en = (pre == 4'd0);
  pwm #(.W(8)) u_pwm (.clk(clk), .en(pwm_en), .duty(level), .out(pwm_out),
                      .period_start());
  assign led = {16{pwm_out}};

  // ---- servo ----
  servo_pwm #(.CLK_HZ(CLK_HZ)) u_servo (
    .clk(clk), .rst(1'b0), .pos(sw[15:8]), .pulse(ja[0]));

  // ---- display ----
  seg_t       seg_hi;
  logic       dp_hi;
  logic [3:0] en_hi;
  seg7_scan #(.CLK_HZ(CLK_HZ)) u_scan (
    .clk(clk), .value({sw[15:8], level}), .dp({2'b00, breathing, 1'b0}),
    .seg(seg_hi), .seg_dp(dp_hi), .digit_en(en_hi));
  assign seg = ~seg_hi;
  assign dp  = ~dp_hi;
  assign an  = ~en_hi;
endmodule
