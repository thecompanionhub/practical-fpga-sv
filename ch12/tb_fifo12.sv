// tb_fifo12.sv - Project 12: a FIFO test with the assertions and the
// coverage attached by bind. Without +closure it runs a typical directed
// test: fill, then drain. With +closure it adds random traffic and the
// tests that the first coverage report showed were missing.
`timescale 1ns/1ps
module tb_fifo12;
  localparam int unsigned DW = 8, AW = 4, DEPTH = 2**AW;
  logic          clk = 1'b0, rst = 1'b1;
  logic          wr_en = 1'b0, rd_en = 1'b0;
  logic [DW-1:0] wr_data = '0, rd_data;
  logic          full, almost_full, empty;
  logic [AW:0]   count;
  always #5 clk = ~clk;

  fifo_sync #(.DW(DW), .AW(AW), .ALMOST_FULL(DEPTH - 2)) dut (.*);

  // ---- reference model: a queue, checked one clock after each read
  logic [DW-1:0] model_q [$];
  logic [DW-1:0] expected;
  logic          check_next = 1'b0;
  int unsigned   errors = 0;
  always @(posedge clk) begin
    if (rst) begin
      model_q.delete();
      check_next <= 1'b0;
    end else begin
      if (check_next && rd_data !== expected) begin
        errors++;
        $display("ERROR: read %h, expected %h", rd_data, expected);
      end
      check_next <= 1'b0;
      if (rd_en && !empty) begin
        expected   <= model_q.pop_front();
        check_next <= 1'b1;
      end
      if (wr_en && !full) model_q.push_back(wr_data);
    end
  end

  // ---- stimulus: random enables with a given chance, in percent
  task automatic traffic(input int unsigned n, p_wr, p_rd);
    repeat (n) begin
      @(negedge clk);
      wr_en   = ($urandom_range(99) < p_wr);
      rd_en   = ($urandom_range(99) < p_rd);
      wr_data = DW'($urandom);
    end
  endtask

  // hold one pattern of enables for n clocks
  task automatic hold(input int unsigned n, input logic w, r);
    repeat (n) begin
      @(negedge clk);
      wr_en = w; rd_en = r; wr_data = DW'($urandom);
    end
  endtask

  initial begin
    repeat (3) @(negedge clk);
    rst = 1'b0;
    // the directed test: fill it up, then read everything back
    hold(DEPTH, 1, 0);
    hold(DEPTH, 0, 1);
    if ($test$plusargs("closure")) begin
      traffic(400, 90, 20);        // random: mostly full
      traffic(400, 20, 90);        // random: mostly empty
      traffic(800, 60, 60);        // random: in between
      hold(DEPTH + 2, 1, 0);       // fill, and a write refused when full
      hold(4, 1, 1);               // read and write together while full
      hold(DEPTH + 2, 0, 1);       // drain, and a read refused when empty
      hold(4, 1, 1);               // read and write together at empty
      hold(DEPTH / 2, 1, 0);       // to the middle
      hold(6, 0, 0);               // and wait there
    end
    hold(DEPTH + 2, 0, 1);         // empty it before the end
    hold(2, 0, 0);
    if (model_q.size() != 0) begin
      errors++; $display("ERROR: %0d values left", model_q.size());
    end
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
