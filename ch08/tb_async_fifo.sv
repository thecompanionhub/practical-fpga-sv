// tb_async_fifo.sv - Project 8: random traffic across two unrelated clocks.
// Clock periods come from the command line, so one testbench covers many
// ratios:  +wper=10000 +rper=13700   (picoseconds)
`timescale 1ns/1ps
module tb_async_fifo;
  localparam int unsigned DW = 8, AW = 4;

  logic wr_clk = 1'b0, rd_clk = 1'b0;
  logic wr_rst = 1'b1, rd_rst = 1'b1;
  logic wr_en = 1'b0, rd_en = 1'b0;
  logic [DW-1:0] wr_data = '0, rd_data;
  logic full, empty;

  async_fifo #(.DW(DW), .AW(AW)) dut (.*);

  // ---- clocks with periods chosen at run time ----
  int unsigned wper = 10000, rper = 13700;   // ps
  initial begin
    void'($value$plusargs("wper=%d", wper));
    void'($value$plusargs("rper=%d", rper));
    $display("write clock %0d ps, read clock %0d ps", wper, rper);
  end
  always #(wper * 0.0005) wr_clk = ~wr_clk;   // half period, in ns
  always #(rper * 0.0005) rd_clk = ~rd_clk;

  // ---- model: values written, in order ----
  logic [DW-1:0] model_q [$];
  int unsigned errors = 0, n_wr = 0, n_rd = 0;

  always @(posedge wr_clk)
    if (!wr_rst && wr_en && !full) begin
      model_q.push_back(wr_data);
      n_wr++;
    end

  logic          pending = 1'b0;
  logic [DW-1:0] expected;
  always @(posedge rd_clk) begin
    if (pending && rd_data !== expected) begin
      errors++;
      if (errors <= 10)
        $display("ERROR: read %h, expected %h at %0t", rd_data, expected,
                 $time);
    end
    pending <= 1'b0;
    if (!rd_rst && rd_en && !empty) begin
      if (model_q.size() == 0) begin
        errors++;
        $display("ERROR: read accepted while the model is empty");
      end else begin
        expected <= model_q.pop_front();
        pending  <= 1'b1;
        n_rd++;
      end
    end
  end

  // ---- CDC checks: each Gray pointer changes by at most one bit ----
  logic [AW:0] last_wgray = '0, last_rgray = '0;
  function automatic bit one_bit_or_none(input logic [AW:0] a, b);
    logic [AW:0] d = a ^ b;
    return (d & (d - 1'b1)) == '0;       // true if d has at most one 1
  endfunction
  always @(posedge wr_clk) begin
    assert (one_bit_or_none(dut.wgray, last_wgray))
      else $error("write Gray pointer changed more than one bit");
    last_wgray <= dut.wgray;
  end
  always @(posedge rd_clk) begin
    assert (one_bit_or_none(dut.rgray, last_rgray))
      else $error("read Gray pointer changed more than one bit");
    last_rgray <= dut.rgray;
  end

  // ---- stimulus: each side has its own random process ----
  int unsigned p_wr = 50, p_rd = 50;
  always @(negedge wr_clk) begin
    wr_en   <= ($urandom_range(99) < p_wr);
    wr_data <= DW'($urandom);
  end
  always @(negedge rd_clk) rd_en <= ($urandom_range(99) < p_rd);

  initial begin
    repeat (4) @(posedge wr_clk);
    wr_rst = 1'b0;
    repeat (4) @(posedge rd_clk);
    rd_rst = 1'b0;
    p_wr = 90; p_rd = 20; #20us;      // fill: lives at full
    p_wr = 20; p_rd = 90; #20us;      // drain: lives at empty
    p_wr = 60; p_rd = 60; #40us;      // in between
    p_wr = 0;  p_rd = 100; #5us;      // empty it
    if (model_q.size() != 0) begin
      errors++; $display("ERROR: %0d values never came out", model_q.size());
    end
    if (n_wr < 100) begin
      errors++; $display("ERROR: only %0d writes", n_wr);
    end
    if (errors == 0) $display("TEST PASSED: %0d values crossed", n_rd);
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
