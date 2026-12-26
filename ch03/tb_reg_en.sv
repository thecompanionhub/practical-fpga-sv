// tb_reg_en.sv - the anatomy of a self-checking testbench, on reg_en.
`timescale 1ns/1ps
module tb_reg_en;
  // 1. Signals for every DUT port
  logic       clk = 1'b0;
  logic       rst = 1'b1;
  logic       en  = 1'b0;
  logic [7:0] d   = '0;
  logic [7:0] q;

  // 2. The design under test
  reg_en #(.W(8)) dut (.clk(clk), .rst(rst), .en(en), .d(d), .q(q));

  // 3. Clock: 100 MHz
  always #5 clk = ~clk;

  // 4. A model of what q should be, updated on the same edge
  logic [7:0] expected = '0;
  always @(posedge clk) begin
    if (rst)     expected <= '0;
    else if (en) expected <= d;
  end

  // 5. Check after every edge, once the flip-flops have settled
  int unsigned errors = 0;
  always @(negedge clk) begin
    if (q !== expected) begin
      errors++;
      $display("ERROR at %0t: q=%h expected=%h", $time, q, expected);
    end
  end

  // 6. Stimulus: reset, then random data with the enable toggling
  initial begin
    repeat (2) @(posedge clk);
    @(negedge clk) rst = 1'b0;
    repeat (200) begin
      @(negedge clk);
      en = 1'($urandom);
      d  = 8'($urandom);
    end
    // 7. Report a single, unmistakable result
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
