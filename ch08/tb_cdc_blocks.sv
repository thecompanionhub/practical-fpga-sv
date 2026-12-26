// tb_cdc_blocks.sv - pulse_sync and handshake_sync between two clocks.
`timescale 1ns/1ps
module tb_cdc_blocks;
  logic clk_a = 1'b0, clk_b = 1'b0;
  always #5    clk_a = ~clk_a;      // 100 MHz
  always #3.7  clk_b = ~clk_b;      // about 135 MHz, unrelated

  // ---- pulse_sync: every pulse sent must arrive exactly once ----
  logic pulse_a = 1'b0, pulse_b;
  pulse_sync u_ps (.clk_a(clk_a), .pulse_a(pulse_a), .clk_b(clk_b),
                   .pulse_b(pulse_b));
  int unsigned sent = 0, got = 0;
  always @(posedge clk_b) if (pulse_b) got++;

  // ---- handshake_sync: every value sent must arrive, in order ----
  logic        send_a = 1'b0, busy_a, valid_b;
  logic [15:0] data_a = '0, data_b;
  handshake_sync #(.W(16)) u_hs (.clk_a(clk_a), .send_a(send_a),
    .data_a(data_a), .busy_a(busy_a), .clk_b(clk_b), .valid_b(valid_b),
    .data_b(data_b));
  logic [15:0] hs_q [$];
  int unsigned errors = 0, hs_got = 0;
  always @(posedge clk_b) if (valid_b) begin
    if (hs_q.size() == 0 || data_b !== hs_q[0]) begin
      errors++; $display("ERROR: handshake delivered %h", data_b);
    end else void'(hs_q.pop_front());
    hs_got++;
  end

  initial begin
    repeat (200) begin
      @(negedge clk_a) pulse_a = 1'b1; sent++;
      @(negedge clk_a) pulse_a = 1'b0;
      repeat ($urandom_range(6, 3)) @(negedge clk_a);   // spacing >= 3
    end
    repeat (100) begin
      @(negedge clk_a);
      while (busy_a) @(negedge clk_a);
      data_a = 16'($urandom); send_a = 1'b1; hs_q.push_back(data_a);
      @(negedge clk_a) send_a = 1'b0;
    end
    repeat (50) @(posedge clk_a);
    if (got != sent) begin
      errors++; $display("ERROR: sent %0d pulses, got %0d", sent, got);
    end
    if (hs_got != 100) begin
      errors++; $display("ERROR: %0d of 100 handshakes arrived", hs_got);
    end
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
