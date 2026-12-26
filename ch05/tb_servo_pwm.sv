// tb_servo_pwm.sv - measure the pulse width for several positions.
// CLK_HZ = 2 MHz keeps the simulation short: 2 clocks per microsecond.
`timescale 1ns/1ps
module tb_servo_pwm;
  localparam int unsigned CLK_HZ = 2_000_000;
  logic clk = 1'b0, rst = 1'b1;
  logic [7:0] pos = 8'd0;
  logic pulse;

  always #250 clk = ~clk;     // 500 ns period = 2 MHz

  servo_pwm #(.CLK_HZ(CLK_HZ)) dut (.clk(clk), .rst(rst), .pos(pos),
                                    .pulse(pulse));
  int unsigned errors = 0;

  // Measure one whole pulse, in microseconds.
  task automatic measure_us(output int unsigned width);
    realtime t_rise;
    @(posedge pulse); t_rise = $realtime;
    @(negedge pulse); width = int'(($realtime - t_rise) / 1000.0);
  endtask

  task automatic check(input logic [7:0] p, input int unsigned exp_us);
    int unsigned w;
    pos = p;
    @(posedge pulse);              // the frame in progress uses the old pos
    measure_us(w);
    if (w != exp_us) begin
      errors++;
      $display("ERROR pos=%0d: pulse %0d us, expected %0d", p, w, exp_us);
    end else $display("pos=%3d -> %0d us", p, w);
  endtask

  initial begin
    repeat (4) @(posedge clk);
    rst = 1'b0;
    check(8'd0,   1000);
    check(8'd125, 1500);
    check(8'd250, 2000);
    check(8'd255, 2000);           // capped
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
