// tb_pwm.sv - parameterized testbench: one source, run for several widths.
//   Override W with -GW=4 (Verilator) or -Ptb_pwm.W=4 (Icarus).
`timescale 1ns/1ps
module tb_pwm #(parameter int unsigned W = 8);
  logic         clk = 1'b0;
  logic [W-1:0] duty = '0;
  logic         out, period_start;

  always #5 clk = ~clk;

  pwm #(.W(W)) dut (.clk(clk), .en(1'b1), .duty(duty), .out(out),
                    .period_start(period_start));

  localparam int unsigned PERIOD = 2 ** W;
  int unsigned errors = 0;

  task automatic wait_period_start();
    do @(posedge clk); while (!period_start);
  endtask

  // Count high cycles over one whole period, from one period_start to the
  // next. out is registered, so it lags the counter by one clock.
  task automatic measure(output int unsigned highs);
    highs = 0;
    wait_period_start();
    @(posedge clk);                           // skip the register delay
    repeat (PERIOD) begin
      @(negedge clk);
      if (out) highs++;
      @(posedge clk);
    end
  endtask

  task automatic check_duty(input int unsigned d);
    int unsigned highs;
    duty = W'(d);
    wait_period_start();                      // new duty takes effect here
    measure(highs);
    if (highs != d) begin
      errors++;
      $display("ERROR W=%0d duty=%0d: high for %0d of %0d",
               W, d, highs, PERIOD);
    end
  endtask

  initial begin
    // edges, a few interior values, then random ones
    check_duty(0);
    check_duty(1);
    check_duty(PERIOD / 2);
    check_duty(PERIOD - 2);
    check_duty(PERIOD - 1);
    repeat (20) check_duty($urandom_range(PERIOD - 1));
    if (errors == 0) $display("TEST PASSED: W=%0d", W);
    else             $display("TEST FAILED: W=%0d, %0d errors", W, errors);
    $finish;
  end
endmodule
