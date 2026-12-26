// tb_uart.sv - Project 9 tests: uart_echo against the bus model.
// Run at any rate:  -P tb_uart.BAUD=115200 (Icarus) / -GBAUD=... (Verilator)
`timescale 1ns/1ps
module tb_uart #(
  parameter int unsigned CLK_HZ = 100_000_000,
  parameter int unsigned BAUD   = 1_000_000
);
  logic clk = 1'b0, rst = 1'b1;
  always #(500.0e6 / CLK_HZ) clk = ~clk;     // half period in ns

  logic rx, tx, frame_err;
  uart_echo #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) dut (.*);
  uart_bfm  #(.BAUD(real'(BAUD))) bfm (.line_out(rx), .line_in(tx));

  int unsigned errors = 0, n_frame_err = 0;
  always @(posedge clk) if (frame_err) n_frame_err++;

  byte sent_q [$];
  task automatic send(input byte b, input real skew = 0.0);
    bfm.send(b, skew);
    sent_q.push_back(b);
  endtask

  // wait for the echo to finish, then compare everything sent so far
  task automatic wait_echo();
    int unsigned waited = 0;               // give up after 40 byte times
    #(bfm.bit_t * 12);
    while (bfm.got_q.size() < sent_q.size() && waited < 40) begin
      #(bfm.bit_t * 10);
      waited++;
    end
  endtask

  task automatic check(input string name);
    wait_echo();
    if (bfm.got_q.size() != sent_q.size()) begin
      errors++;
      $display("ERROR: %s: sent %0d bytes, %0d came back", name,
               sent_q.size(), bfm.got_q.size());
    end
    foreach (sent_q[i])
      if (i >= bfm.got_q.size() || bfm.got_q[i] !== sent_q[i]) begin
        errors++;
        if (errors < 10) $display("ERROR: %s byte %0d: sent %h, got %h",
                                  name, i, sent_q[i],
                                  (i < bfm.got_q.size()) ? bfm.got_q[i] : 0);
      end
    $display("%-28s %0d bytes checked", name, sent_q.size());
    sent_q.delete();
    bfm.got_q.delete();
  endtask

  // write everything received so far to a file, for comparing outside
  task automatic save(input string fname);
    int fd;
    wait_echo();
    fd = $fopen(fname, "w");
    for (int i = 0; i < bfm.got_q.size(); i++)
      $fwrite(fd, "%c", bfm.got_q[i]);
    $fclose(fd);
  endtask

  initial begin
    int fd, c;
    repeat (10) @(posedge clk);
    rst = 1'b0;
    #(bfm.bit_t * 2);

    // 1. every byte value, back to back
    for (int i = 0; i < 256; i++) send(byte'(i));
    check("all 256 values");

    // 2. the sender's clock 3 % fast and 3 % slow
    for (int i = 0; i < 64; i++) send(byte'($urandom), -0.03);
    check("sender 3% fast");
    for (int i = 0; i < 64; i++) send(byte'($urandom), +0.03);
    check("sender 3% slow");

    // 3. glitches shorter than half a bit are ignored
    bfm.glitch(0.25);
    bfm.glitch(0.40);
    send(8'h5A);
    check("glitches ignored");

    // 4. a bad stop bit is reported and the byte dropped
    bfm.send(8'hC3, 0.0, 1'b0);
    #(bfm.bit_t * 4);
    if (n_frame_err != 1) begin
      errors++; $display("ERROR: %0d frame errors, expected 1", n_frame_err);
    end
    send(8'h3C);
    check("frame error, then recovery");

    // 5. bytes from a file
    fd = $fopen("message.txt", "r");
    if (fd == 0) begin
      errors++; $display("ERROR: cannot open message.txt");
    end else begin
      c = $fgetc(fd);
      while (c != -1) begin
        send(byte'(c));
        c = $fgetc(fd);
      end
      $fclose(fd);
    end
    save("received.txt");
    check("message.txt");

    if (bfm.bit_errors != 0) errors += bfm.bit_errors;
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
