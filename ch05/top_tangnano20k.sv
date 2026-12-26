// top_tangnano20k.sv - Project 5 on the Tang Nano 20K.
//   All six LEDs breathe; S1 freezes them at half brightness.
//   The servo on a header pin sweeps slowly from end to end.
module top_tangnano20k
  import gamma_pkg::*;
#(
  parameter logic BTN_ACTIVE_LOW = 1'b0
) (
  input  logic       clk,      // 27 MHz
  input  logic       s1,
  output logic [5:0] led_n,
  output logic       servo
);
  localparam int unsigned CLK_HZ = 27_000_000;

  logic s1_sync, hold;
  sync_2ff u_sync (.clk(clk), .async_in(s1 ^ BTN_ACTIVE_LOW),
                   .sync_out(s1_sync));
  debounce #(.STABLE_CYCLES(270_000)) u_deb (
    .clk(clk), .btn_sync(s1_sync), .level(hold), .pressed());

  logic [7:0] ramp, level;
  breathe #(.CLK_HZ(CLK_HZ)) u_breathe (.clk(clk), .rst(1'b0), .level(ramp));
  assign level = gamma2(hold ? 8'd128 : ramp);

  // 27 MHz / 256 / 4 = about 26 kHz PWM
  logic [1:0] pre = '0;
  always_ff @(posedge clk) pre <= pre + 1'b1;
  logic pwm_out;
  pwm #(.W(8)) u_pwm (.clk(clk), .en(pre == 2'd0), .duty(level),
                      .out(pwm_out), .period_start());
  assign led_n = ~{6{pwm_out}};

  servo_pwm #(.CLK_HZ(CLK_HZ)) u_servo (.clk(clk), .rst(1'b0), .pos(ramp),
                                        .pulse(servo));
endmodule
