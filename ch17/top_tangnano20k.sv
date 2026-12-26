// top_tangnano20k.sv - Project 17 on the Tang Nano 20K. S1 resets. The
// six LEDs show bits of the filter's output; the analyzer uses the USB
// UART. PIPE = 0 builds the direct-form filter instead.
module top_tangnano20k #(
  parameter bit BTN_ACTIVE_LOW = 1'b0,
  parameter bit PIPE           = 1'b1
) (
  input  logic       clk,      // 27 MHz
  input  logic       btn_s1,
  input  logic       uart_rx,
  output logic       uart_tx,
  output logic [5:0] led_n
);
  logic rst_n;
  reset_sync u_rst (.clk(clk), .rst_n_in(BTN_ACTIVE_LOW ? btn_s1 : !btn_s1),
                    .rst_n_out(rst_n));
  /* verilator lint_off UNUSEDSIGNAL */
  logic [7:0] led;
  /* verilator lint_on UNUSEDSIGNAL */
  fir_demo #(.CLK_HZ(27_000_000), .BAUD(115_200), .PIPE(PIPE)) u_demo (
    .clk(clk), .rst(!rst_n), .rx(uart_rx), .tx(uart_tx), .led(led));
  assign led_n = ~led[7:2];
endmodule
