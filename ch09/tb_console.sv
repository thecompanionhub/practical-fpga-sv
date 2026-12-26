// tb_console.sv - Project 9: type commands, check the replies and LEDs.
`timescale 1ns/1ps
module tb_console #(
  parameter int unsigned CLK_HZ = 100_000_000,
  parameter int unsigned BAUD   = 1_000_000
);
  logic clk = 1'b0, rst = 1'b1;
  always #(500.0e6 / CLK_HZ) clk = ~clk;

  logic        rx, tx;
  logic [15:0] sw = 16'hA5C3, led;
  uart_console #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) dut (.*);
  uart_bfm #(.BAUD(real'(BAUD))) bfm (.line_out(rx), .line_in(tx));

  int unsigned errors = 0;
  // Carriage return and line feed. Written in octal because Icarus
  // Verilog 12 does not understand the \r escape.
  localparam string NL = "\015\012";

  task automatic type_line(input string s);
    for (int i = 0; i < s.len(); i++) bfm.send(s[i]);
    bfm.send(8'h0D);                       // Enter
  endtask

  // Wait until the line has been quiet for 30 bit times, then compare
  // everything the console sent with what we expected.
  task automatic expect_text(input string want);
    int unsigned quiet = 0;
    bit          same;
    while (quiet < 30) begin
      #(bfm.bit_t);
      quiet = (tx === 1'b1) ? quiet + 1 : 0;
    end
    same = (bfm.got_q.size() == want.len());
    for (int i = 0; same && i < want.len(); i++)
      if (bfm.got_q[i] != want[i]) same = 1'b0;
    if (!same) begin
      errors++;
      $write("ERROR: expected \"%s\"\n       got      \"", want);
      for (int i = 0; i < bfm.got_q.size(); i++)
        $write("%c", bfm.got_q[i]);
      $write("\"\n");
    end
    bfm.got_q.delete();
  endtask

  initial begin
    repeat (10) @(posedge clk);
    rst = 1'b0;
    #(bfm.bit_t * 2);

    type_line("L 3F");
    expect_text({"L 3F", NL, "OK", NL});
    if (led !== 16'h003F) begin
      errors++; $display("ERROR: led = %h", led);
    end

    type_line("s");
    expect_text({"s", NL, "SW=A5C3", NL});

    type_line("?");
    expect_text({"?", NL, "L hhhh = LEDs, S = switches", NL});

    type_line("X");
    expect_text({"X", NL, "?", NL});

    type_line("L 12345");                  // five digits: refused
    expect_text({"L 12345", NL, "?", NL});
    if (led !== 16'h003F) begin
      errors++; $display("ERROR: led changed to %h", led);
    end

    // a typing mistake, corrected with Backspace
    type_line({"L BEZ", 8'h08, "EF"});
    expect_text({"L BEZ", 8'h08, "EF", NL, "OK", NL});
    if (led !== 16'hBEEF) begin
      errors++; $display("ERROR: led = %h", led);
    end

    type_line("");                          // empty line: no reply
    expect_text({NL});

    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
