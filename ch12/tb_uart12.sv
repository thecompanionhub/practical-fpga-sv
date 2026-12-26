// tb_uart12.sv - Project 12: uart_tx looped back into uart_rx, with the
// properties and coverage bound in. Bytes are random unless +closure,
// which adds the directed bytes and gaps the coverage report asked for.
// A UART model can drive the receiver instead, to send bad stop bits.
`timescale 1ns/1ps
module tb_uart12;
  localparam int unsigned CLK_HZ = 100_000_000, BAUD = 1_000_000;
  logic       clk = 1'b0, rst = 1'b1;
  logic       tick16, ready, tx, rx, valid_rx, frame_err;
  logic [7:0] data = '0, data_rx;
  logic       valid = 1'b0;
  logic       use_bfm = 1'b0, bfm_line;
  always #5 clk = ~clk;

  baud_gen #(.CLK_HZ(CLK_HZ), .RATE(BAUD * 16)) u_baud (
    .clk(clk), .rst(rst), .tick(tick16));
  uart_tx u_tx (.clk(clk), .rst(rst), .tick16(tick16), .data(data),
                .valid(valid), .ready(ready), .tx(tx));
  assign rx = use_bfm ? bfm_line : tx;
  uart_rx u_rx (.clk(clk), .rst(rst), .tick16(tick16), .rx(rx),
                .data(data_rx), .valid(valid_rx), .frame_err(frame_err));
  uart_bfm #(.BAUD(BAUD)) u_bfm (.line_out(bfm_line), .line_in(1'b1));

  // ---- scoreboard: every byte sent must come back, in order
  logic [7:0] sent_q [$];
  int unsigned errors = 0, n_rx = 0, n_err = 0;
  always @(posedge clk) begin
    if (valid && ready && !use_bfm) sent_q.push_back(data);
    if (valid_rx && !use_bfm) begin
      n_rx++;
      if (sent_q.size() == 0) begin
        errors++; $display("ERROR: byte %h was never sent", data_rx);
      end else if (sent_q[0] != data_rx) begin
        errors++;
        $display("ERROR: got %h, expected %h", data_rx, sent_q[0]);
        void'(sent_q.pop_front());
      end else void'(sent_q.pop_front());
    end
    if (frame_err) n_err++;
  end

  // send one byte. gap = 0 queues it while the transmitter is busy;
  // otherwise wait for the transmitter to be idle, then gap clocks more.
  task automatic send(input logic [7:0] b, input int unsigned gap);
    if (gap > 0) begin
      while (!ready) @(negedge clk);
      repeat (gap) @(negedge clk);
    end
    data = b; valid = 1'b1;
    do @(posedge clk); while (!ready);   // taken on this clock
    @(negedge clk);
    valid = 1'b0;
  endtask

  initial begin                   // a watchdog, so a bug cannot hang it
    #20ms;
    $display("TEST FAILED: timeout with %0d bytes owed", sent_q.size());
    $finish;
  end

  initial begin
    repeat (4) @(negedge clk);
    rst = 1'b0;
    repeat (40) send(8'($urandom), $urandom_range(0, 1) * 300);
    if ($test$plusargs("closure")) begin
      send(8'h00, 0);   send(8'hFF, 0);   send(8'h55, 0);
      send(8'hAA, 0);   send(8'h07, 0);   send(8'h41, 0);
      send(8'hC3, 0);
      send(8'h00, 50);  send(8'hFF, 50);  send(8'h55, 50);
      send(8'hAA, 50);  send(8'h07, 50);  send(8'h41, 50);
      send(8'hC3, 50);
      send(8'h00, 500); send(8'hFF, 500); send(8'h55, 500);
      send(8'hAA, 500); send(8'h07, 500); send(8'h41, 500);
      send(8'hC3, 500);
      // one frame with a bad stop bit from the model, then a good one
      wait (sent_q.size() == 0 && ready);
      repeat (400) @(negedge clk);
      use_bfm = 1'b1;
      u_bfm.send(8'h3C, 0.0, 1'b0);
      u_bfm.send(8'hC3, 0.0, 1'b1);
      repeat (400) @(negedge clk);
      use_bfm = 1'b0;
    end
    wait (sent_q.size() == 0);
    repeat (400) @(negedge clk);
    if ($test$plusargs("closure") && n_err == 0) begin
      errors++; $display("ERROR: no frame error was seen");
    end
    $display("%0d bytes received, %0d frame errors", n_rx, n_err);
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
