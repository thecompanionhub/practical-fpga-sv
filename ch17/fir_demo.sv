// fir_demo.sv - Project 17 on the board: tone generator -> FIR filter,
// with the logic analyzer from Chapter 16 watching the top 8 bits of the
// filter's input and output. PIPE selects the pipelined filter.
module fir_demo #(
  parameter int unsigned CLK_HZ = 100_000_000,
  parameter int unsigned BAUD   = 115_200,
  parameter bit          PIPE   = 1'b1
) (
  input  logic       clk,
  input  logic       rst,
  input  logic       rx,
  output logic       tx,
  output logic [7:0] led
);
  logic               x_valid, y_valid;
  /* verilator lint_off UNUSEDSIGNAL */   // only the top bits are watched
  logic signed [15:0] x, y;
  /* verilator lint_on UNUSEDSIGNAL */

  // one sample on every clock: the hardest case for timing
  tone_gen u_tone (.clk(clk), .tick(!rst), .valid(x_valid), .x(x));

  if (PIPE) begin : g_pipe
    fir_pipe u_fir (.clk(clk), .rst(rst), .in_valid(x_valid), .x(x),
                    .out_valid(y_valid), .y(y));
  end else begin : g_direct
    fir_direct u_fir (.clk(clk), .rst(rst), .in_valid(x_valid), .x(x),
                      .out_valid(y_valid), .y(y));
  end

  // a sign that the output is alive: its top bits on the LEDs
  always_ff @(posedge clk) if (y_valid) led <= y[15:8];

  uart_la #(.CLK_HZ(CLK_HZ), .BAUD(BAUD), .W(16), .AW(10)) u_la (
    .clk(clk), .rst(rst), .rx(rx), .tx(tx),
    .probes({y[15:8], x[15:8]}));
endmodule
