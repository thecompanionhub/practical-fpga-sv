// top_tangnano20k.sv - Project 9 on the Tang Nano 20K: the console on the
// USB-UART of the on-board debugger. S1 resets; S2 is "switch 0".
// The six LEDs show the low six bits of the L command's value.
module top_tangnano20k #(
  parameter bit BTN_ACTIVE_LOW = 1'b0  // check your board (Chapter 4)
) (
  input  logic       clk,      // 27 MHz
  input  logic       btn_s1,
  input  logic       btn_s2,
  input  logic       uart_rx,
  output logic       uart_tx,
  output logic [5:0] led_n
);
  logic s1, s2;
  assign s1 = BTN_ACTIVE_LOW ? !btn_s1 : btn_s1;
  assign s2 = BTN_ACTIVE_LOW ? !btn_s2 : btn_s2;

  logic rst_n, s2_s;
  reset_sync u_rst (.clk(clk), .rst_n_in(!s1), .rst_n_out(rst_n));
  sync_2ff   u_s2  (.clk(clk), .async_in(s2), .sync_out(s2_s));

  /* verilator lint_off UNUSEDSIGNAL */
  logic [15:0] led;              // only six LEDs on this board
  /* verilator lint_on UNUSEDSIGNAL */
  uart_console #(.CLK_HZ(27_000_000), .BAUD(115_200)) u_con (
    .clk(clk), .rst(!rst_n), .rx(uart_rx), .tx(uart_tx),
    .sw({15'd0, s2_s}), .led(led));

  assign led_n = ~led[5:0];
endmodule
