// top_tangnano20k.sv - Project 16 on the Tang Nano 20K: S1 resets, S2 is
// the button being counted, the six LEDs show the low bits of the count,
// and the logic analyzer uses the on-board USB-UART.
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
  logic s1, s2, rst_n;
  assign s1 = BTN_ACTIVE_LOW ? !btn_s1 : btn_s1;
  assign s2 = BTN_ACTIVE_LOW ? !btn_s2 : btn_s2;
  reset_sync u_rst (.clk(clk), .rst_n_in(!s1), .rst_n_out(rst_n));

  /* verilator lint_off UNUSEDSIGNAL */
  logic [7:0] led;               // only six LEDs on this board
  /* verilator lint_on UNUSEDSIGNAL */
  debug_top #(.CLK_HZ(27_000_000), .BAUD(115_200)) u_top (
    .clk(clk), .rst(!rst_n), .btn(s2), .rx(uart_rx), .tx(uart_tx),
    .led(led));
  assign led_n = ~led[5:0];
endmodule
