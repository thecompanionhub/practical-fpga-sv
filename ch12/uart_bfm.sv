`timescale 1ns/1ps
// uart_bfm.sv - a UART model for testbenches, written with delays instead
// of a clock, so it is independent of the design it checks.
//   drive(): sends bytes on a line at any baud rate, with optional errors
//   watch(): decodes a line, checks every bit edge, queues the bytes
module uart_bfm #(
  parameter real BAUD = 115_200.0
) (
  output logic line_out,          // to the design's rx
  input  logic line_in            // from the design's tx
);
  initial line_out = 1'b1;
  realtime bit_t = 1.0e9 / BAUD;  // ns, when timescale is 1ns

  // ---------------------------------------------------------- sender
  // skew: +0.02 sends 2 % slow. stop_ok = 0 sends a bad stop bit.
  task automatic send(input byte b, input real skew = 0.0,
                      input bit stop_ok = 1'b1);
    realtime t = bit_t * (1.0 + skew);
    line_out = 1'b0;                 #(t);
    for (int i = 0; i < 8; i++) begin
      line_out = b[i];               #(t);
    end
    line_out = stop_ok;              #(t);
    line_out = 1'b1;
    if (!stop_ok) #(t);              // let the line recover
  endtask

  // a low pulse shorter than half a bit: the receiver must ignore it
  task automatic glitch(input real frac);
    line_out = 1'b0; #(bit_t * frac);
    line_out = 1'b1; #(bit_t * 2);
  endtask

  // --------------------------------------------------------- monitor
  byte         got_q [$];         // decoded bytes, oldest first
  int unsigned bit_errors = 0;
  real         tol = 0.08;        // allowed edge error, fraction of a bit

  realtime t0       = 0;          // when the current frame started
  bit      in_frame = 1'b0;
  byte     b;

  // Every edge inside a frame must fall within tol of a bit boundary.
  always @(line_in) if (in_frame) begin
    real pos, off;
    pos = ($realtime - t0) / bit_t;
    off = pos - $floor(pos + 0.5);
    if (off > tol || off < -tol) begin
      bit_errors++;
      $display("ERROR: tx edge %.3f bits into the frame at %0t", pos,
               $realtime);
    end
  end

  // Decode frames: sample each bit at its center.
  initial forever begin
    @(negedge line_in);
    t0 = $realtime;
    in_frame = 1'b1;
    #(bit_t * 0.5);
    if (line_in !== 1'b0) begin
      bit_errors++; $display("ERROR: start bit not low at its center");
    end
    for (int i = 0; i < 8; i++) begin
      #(bit_t);
      b[i] = line_in;
    end
    #(bit_t);
    if (line_in !== 1'b1) begin
      bit_errors++; $display("ERROR: stop bit not high");
    end
    in_frame = 1'b0;
    got_q.push_back(b);
  end
endmodule
