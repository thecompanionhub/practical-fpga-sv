// tb_sum8.sv - all three modes must give the same sums, at their latency.
`timescale 1ns/1ps
module tb_sum8;
  logic clk = 1'b0;
  always #5 clk = ~clk;

  logic [15:0] x [8];
  logic [18:0] y0, y1, y2;
  sum8 #(.MODE(0)) u0 (.clk(clk), .x(x), .y(y0));
  sum8 #(.MODE(1)) u1 (.clk(clk), .x(x), .y(y1));
  sum8 #(.MODE(2)) u2 (.clk(clk), .x(x), .y(y2));

  // expected sums, delayed to match each latency
  logic [18:0] exp_hist [6];
  int unsigned errors = 0;

  initial begin
    for (int i = 0; i < 6; i++) exp_hist[i] = '0;
    for (int n = 0; n < 1000; n++) begin
      @(negedge clk);
      for (int i = 0; i < 8; i++)
        x[i] = (n % 50 == 0) ? 16'hFFFF : 16'($urandom);   // include max
      for (int i = 5; i > 0; i--) exp_hist[i] = exp_hist[i-1];
      exp_hist[0] = '0;
      for (int i = 0; i < 8; i++) exp_hist[0] += 19'(x[i]);
      if (n >= 6) begin
        if (y0 !== exp_hist[2] || y1 !== exp_hist[2] || y2 !== exp_hist[4])
        begin
          errors++;
          $display("ERROR n=%0d: y0=%h y1=%h y2=%h, expected %h / %h",
                   n, y0, y1, y2, exp_hist[2], exp_hist[4]);
        end
      end
    end
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
