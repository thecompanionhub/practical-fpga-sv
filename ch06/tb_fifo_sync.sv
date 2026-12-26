// tb_fifo_sync.sv - Project 6 test harness: random traffic against a
// queue model, with the flag assertions bound alongside.
`timescale 1ns/1ps
module tb_fifo_sync;
  localparam int unsigned DW = 8, AW = 4;    // small depth: 16 entries
  localparam int unsigned DEPTH = 2**AW;

  logic          clk = 1'b0, rst = 1'b1;
  logic          wr_en = 1'b0, rd_en = 1'b0;
  logic [DW-1:0] wr_data = '0, rd_data;
  logic          full, almost_full, empty;
  logic [AW:0]   count;

  always #5 clk = ~clk;

  fifo_sync #(.DW(DW), .AW(AW), .ALMOST_FULL(DEPTH - 2)) dut (.*);
  fifo_checks #(.AW(AW)) u_checks (.*);

  // ---- reference model: a SystemVerilog queue ----
  logic [DW-1:0] model_q [$];
  logic [DW-1:0] expected;
  logic          check_next = 1'b0;      // a read happened last cycle
  int unsigned   errors = 0, n_reads = 0, n_writes = 0;
  int unsigned   max_seen = 0;

  always @(posedge clk) begin
    if (rst) begin
      model_q.delete();
      check_next <= 1'b0;
    end else begin
      // rd_data is valid one clock after an accepted read
      if (check_next && rd_data !== expected) begin
        errors++;
        $display("ERROR at %0t: read %h, expected %h",
                 $time, rd_data, expected);
      end
      check_next <= 1'b0;
      if (rd_en && !empty) begin
        expected   <= model_q.pop_front();
        check_next <= 1'b1;
        n_reads++;
      end
      if (wr_en && !full) begin
        model_q.push_back(wr_data);
        n_writes++;
      end
      if (int'(count) > max_seen) max_seen = int'(count);
    end
  end

  // ---- traffic: phases with different write/read probabilities ----
  task automatic traffic(input int unsigned cycles, input int unsigned p_wr,
                         input int unsigned p_rd);
    repeat (cycles) begin
      @(negedge clk);
      wr_en   = ($urandom_range(99) < p_wr);
      rd_en   = ($urandom_range(99) < p_rd);
      wr_data = DW'($urandom);
    end
    @(negedge clk) begin wr_en = 1'b0; rd_en = 1'b0; end
  endtask

  initial begin
    repeat (3) @(posedge clk);
    @(negedge clk) rst = 1'b0;
    traffic(200, 90, 10);    // fill: hits full, writes are refused
    traffic(200, 10, 90);    // drain: hits empty, reads are refused
    traffic(2000, 50, 50);   // balanced
    traffic(300, 100, 100);  // a write and a read on every cycle
    traffic(100, 0, 100);    // empty it completely
    repeat (2) @(posedge clk);
    if (max_seen != DEPTH) begin
      errors++; $display("ERROR: never reached full (max %0d)", max_seen);
    end
    if (errors == 0)
      $display("TEST PASSED: %0d writes, %0d reads", n_writes, n_reads);
    else
      $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
