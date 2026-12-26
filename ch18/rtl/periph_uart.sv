// periph_uart.sv - Project 18: the UART of Chapter 9 as a bus peripheral.
//   +0 DATA    write: send a byte (when TX_BUSY is 0)
//              read:  the last byte received, and clear RX_FULL
//   +4 STATUS  bit 0 TX_BUSY, bit 1 RX_FULL
module periph_uart #(
  parameter int unsigned CLK_HZ = 100_000_000,
  parameter int unsigned BAUD   = 115_200
) (
  input  logic        clk,
  input  logic        rst,
  input  logic        valid,
  /* verilator lint_off UNUSEDSIGNAL */   // each uses only the bits it needs
  input  logic [31:0] addr,
  input  logic [31:0] wdata,
  input  logic [3:0]  wstrb,
  /* verilator lint_on UNUSEDSIGNAL */
  output logic        ready,
  output logic [31:0] rdata,
  input  logic        rx,
  output logic        tx
);
  logic       tick16, rx_s, tx_ready, tx_valid = 1'b0, rx_valid;
  logic       rx_full = 1'b0;
  logic [7:0] tx_data = '0, rx_byte, rx_buf = '0;
  logic       access;

  baud_gen #(.CLK_HZ(CLK_HZ), .RATE(BAUD * 16)) u_baud (
    .clk(clk), .rst(rst), .tick(tick16));
  sync_2ff #(.INIT(1'b1)) u_sync (.clk(clk), .async_in(rx), .sync_out(rx_s));
  uart_tx u_tx (.clk(clk), .rst(rst), .tick16(tick16), .data(tx_data),
    .valid(tx_valid), .ready(tx_ready), .tx(tx));
  /* verilator lint_off PINCONNECTEMPTY */
  uart_rx u_rx (.clk(clk), .rst(rst), .tick16(tick16), .rx(rx_s),
    .data(rx_byte), .valid(rx_valid), .frame_err());
  /* verilator lint_on PINCONNECTEMPTY */

  assign access = valid && !ready;          // first clock of a request

  always_ff @(posedge clk) begin
    ready <= !rst && access;
    if (tx_valid && tx_ready) tx_valid <= 1'b0;
    if (rx_valid) begin rx_buf <= rx_byte; rx_full <= 1'b1; end
    if (access) begin
      if (addr[2] == 1'b0) begin                          // DATA
        if (|wstrb) begin tx_data <= wdata[7:0]; tx_valid <= 1'b1; end
        else        rx_full <= 1'b0;
        rdata <= {24'b0, rx_buf};
      end else begin                                      // STATUS
        rdata <= {30'b0, rx_full, tx_valid || !tx_ready};
      end
    end
    if (rst) begin tx_valid <= 1'b0; rx_full <= 1'b0; end
  end
endmodule
