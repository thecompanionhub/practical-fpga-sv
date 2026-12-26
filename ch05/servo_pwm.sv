// servo_pwm.sv - hobby servo signal: a 20 ms frame with a 1.0 to 2.0 ms
// pulse. pos = 0 gives 1.000 ms, each step adds 4 us, capped at 2.000 ms.
module servo_pwm #(
  parameter int unsigned CLK_HZ = 100_000_000
) (
  input  logic       clk,
  input  logic       rst,
  input  logic [7:0] pos,
  output logic       pulse
);
  localparam int unsigned FRAME_US = 20_000;

  // 1 us time base
  logic us_tick;
  tick_gen #(.CLK_HZ(CLK_HZ), .TICK_HZ(1_000_000)) u_us (
    .clk(clk), .rst(rst), .tick(us_tick));

  logic [14:0] us = '0;            // position in the frame, 0 .. 19999
  logic [10:0] width_us = 11'd1500;

  always_ff @(posedge clk) begin
    if (rst) begin
      us <= '0;
    end else if (us_tick) begin
      if (us == 15'(FRAME_US - 1)) begin
        us       <= '0;
        // latch a new width once per frame, so a pulse is never cut short
        width_us <= (pos > 8'd250) ? 11'd2000
                                   : 11'd1000 + {1'b0, pos, 2'b00};
      end else begin
        us <= us + 1'b1;
      end
    end
  end

  always_ff @(posedge clk) pulse <= (us < 15'(width_us));
endmodule
