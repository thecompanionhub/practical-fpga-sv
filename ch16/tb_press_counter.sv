// tb_press_counter.sv - Project 16: the test that press_counter passes.
// Five clean presses, five counts. Nothing is wrong with the test; it
// simply never presses the button the way a finger does.
`timescale 1ns/1ps
module tb_press_counter;
  logic       clk = 1'b0, rst = 1'b1, btn = 1'b0;
  logic [7:0] count;
  logic       btn_s, press;
  always #5 clk = ~clk;

  press_counter dut (.*);

  initial begin
    repeat (4) @(negedge clk);
    rst = 1'b0;
    repeat (5) begin
      repeat (100) @(negedge clk);
      btn = 1'b1;                    // press: a clean edge
      repeat (100) @(negedge clk);
      btn = 1'b0;                    // release
    end
    repeat (10) @(negedge clk);
    if (count == 8'd5) $display("TEST PASSED: 5 presses, count 5");
    else               $display("TEST FAILED: count %0d", count);
    $finish;
  end
endmodule
