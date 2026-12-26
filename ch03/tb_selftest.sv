`timescale 1ns/1ps
module tb_selftest;
  logic clk = 0; always #5 clk = ~clk;
  logic done, pass;
  alu_selftest dut(.clk(clk), .done(done), .pass(pass));
  initial begin
    wait (done); @(posedge clk);
    $display("selftest done pass=%b at %0t", pass, $time);
    $finish;
  end
endmodule
