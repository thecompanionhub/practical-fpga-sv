// tb_top.sv - Project 13: the top of the class-based testbench. It holds
// the only module-level parts: the clock, the interface and the design.
// Choose a test with +UART_TEST=random|burst|errors|skew|fastburst.
`timescale 1ns/1ps
module tb_top;
  import uart_pkg::*;
  localparam int unsigned CLK_HZ = 100_000_000, BAUD = 1_000_000;
  localparam realtime     BIT_T  = 1.0e9 / BAUD;   // ns

  logic clk = 1'b0;
  always #5 clk = ~clk;

  uart_if u (.clk(clk));
  uart_echo #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) dut (
    .clk(clk), .rst(u.rst), .rx(u.rx), .tx(u.tx),
    .frame_err(u.frame_err));

  initial begin
    uart_test      t;
    test_burst     tb;
    test_errors    te;
    test_skew      ts;
    test_fastburst tf;
    string         which;
    int unsigned   errors;
    if (!$value$plusargs("UART_TEST=%s", which)) which = "random";
    case (which)                         // a small factory
      "burst":     begin tb = new(u, BIT_T); t = tb; end
      "errors":    begin te = new(u, BIT_T); t = te; end
      "skew":      begin ts = new(u, BIT_T); t = ts; end
      "fastburst": begin tf = new(u, BIT_T); t = tf; end
      default:     t = new(u, BIT_T);
    endcase
    u.rst = 1'b1;
    u.rx  = 1'b1;
    repeat (5) @(posedge clk);
    u.rst = 1'b0;
    t.run_test(errors);
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
