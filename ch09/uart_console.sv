// uart_console.sv - Project 9: receiver -> console -> FIFO -> transmitter.
module uart_console #(
  parameter int unsigned CLK_HZ = 100_000_000,
  parameter int unsigned BAUD   = 115_200
) (
  input  logic        clk,
  input  logic        rst,
  input  logic        rx,
  output logic        tx,
  input  logic [15:0] sw,
  output logic [15:0] led
);
  logic tick16;
  baud_gen #(.CLK_HZ(CLK_HZ), .RATE(BAUD * 16)) u_baud (
    .clk(clk), .rst(rst), .tick(tick16));

  logic [7:0] rx_data;
  logic       rx_valid;
  uart_rx u_rx (.clk(clk), .rst(rst), .tick16(tick16), .rx(rx),
                .data(rx_data), .valid(rx_valid), .frame_err());

  logic [7:0] c_data;
  logic       c_write, q_full;
  console u_con (.clk(clk), .rst(rst), .rx_data(rx_data),
                 .rx_valid(rx_valid), .tx_data(c_data), .tx_write(c_write),
                 .tx_full(q_full), .sw(sw), .led(led));

  // A reply is produced much faster than it can be sent: buffer it.
  logic [7:0] q_data;
  logic       q_empty, q_rd, tx_ready, tx_valid = 1'b0;
  fifo_sync #(.DW(8), .AW(6)) u_fifo (
    .clk(clk), .rst(rst),
    .wr_en(c_write), .wr_data(c_data), .full(q_full), .almost_full(),
    .rd_en(q_rd), .rd_data(q_data), .empty(q_empty), .count());

  assign q_rd = !q_empty && tx_ready && !tx_valid;
  always_ff @(posedge clk)
    if (rst) tx_valid <= 1'b0;
    else     tx_valid <= q_rd;

  uart_tx u_tx (.clk(clk), .rst(rst), .tick16(tick16), .data(q_data),
                .valid(tx_valid), .ready(tx_ready), .tx(tx));
endmodule
