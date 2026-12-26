// tb_cdc_tester.sv - run the hardware tester at the Basys 3 clock rates
// (100 and 75 MHz) and start and stop each side at random.
`timescale 1ns/1ps
module tb_cdc_tester;
  logic wr_clk = 0, rd_clk = 0;
  always #5.000 wr_clk = ~wr_clk;        // 100 MHz
  always #6.667 rd_clk = ~rd_clk;        // 75 MHz

  logic rst_wr = 1, rst_rd = 1, wr_go = 0, rd_go = 0;
  logic error_rd;
  logic [31:0] count_rd;
  cdc_tester dut (.*);

  initial begin
    repeat (4) @(posedge wr_clk);
    rst_wr = 0;
    @(posedge rd_clk) rst_rd = 0;
    for (int i = 0; i < 400; i++) begin
      @(posedge wr_clk) wr_go = ($urandom_range(0, 3) != 0);
      @(posedge rd_clk) rd_go = ($urandom_range(0, 3) != 0);
      repeat ($urandom_range(1, 30)) @(posedge wr_clk);
    end
    wr_go = 0;
    rd_go = 1;
    #2us;
    $display("checked %0d values, error = %0b", count_rd, error_rd);
    if (!error_rd && count_rd > 1000) $display("TEST PASSED");
    else                              $display("TEST FAILED");
    $finish;
  end
endmodule
