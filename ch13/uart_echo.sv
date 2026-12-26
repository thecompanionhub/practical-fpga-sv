// uart_echo.sv - receive bytes, buffer them in a FIFO, send them back.
// The FIFO lets the sender run back-to-back bytes without losing any,
// even though the transmitter can only take one byte at a time.
module uart_echo #(
  parameter int unsigned CLK_HZ = 100_000_000,
  parameter int unsigned BAUD   = 115_200
) (
  input  logic clk,
  input  logic rst,
  input  logic rx,
  output logic tx,
  output logic frame_err     // pulses on a bad stop bit
);
  logic tick16;
  baud_gen #(.CLK_HZ(CLK_HZ), .RATE(BAUD * 16)) u_baud (
    .clk(clk), .rst(rst), .tick(tick16));

  logic [7:0] rx_data;
  logic       rx_valid;
  uart_rx u_rx (.clk(clk), .rst(rst), .tick16(tick16), .rx(rx),
                .data(rx_data), .valid(rx_valid), .frame_err(frame_err));

  // FIFO between receiver and transmitter. rd_data is valid one clock
  // after rd_en, so a one-bit flag remembers that a byte is on its way.
  logic [7:0] q_data;
  logic       q_empty, q_rd, tx_ready, tx_valid = 1'b0;
  fifo_sync #(.DW(8), .AW(4)) u_fifo (
    .clk(clk), .rst(rst),
    .wr_en(rx_valid), .wr_data(rx_data), .full(), .almost_full(),
    .rd_en(q_rd), .rd_data(q_data), .empty(q_empty), .count());

  assign q_rd = !q_empty && tx_ready && !tx_valid;
  always_ff @(posedge clk)
    if (rst) tx_valid <= 1'b0;
    else     tx_valid <= q_rd;

  uart_tx u_tx (.clk(clk), .rst(rst), .tick16(tick16), .data(q_data),
                .valid(tx_valid), .ready(tx_ready), .tx(tx));
endmodule
