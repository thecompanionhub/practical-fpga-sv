// top_basys3.sv - Project 16 on the Basys 3: btnC resets, btnU is the
// button being counted, the LEDs show the count, and the logic analyzer
// talks over the USB-UART at 115200 baud.
module top_basys3 (
  input  logic       clk,      // 100 MHz
  input  logic       btnC,
  input  logic       btnU,
  input  logic       RsRx,
  output logic       RsTx,
  output logic [7:0] led
);
  logic rst_n;
  reset_sync u_rst (.clk(clk), .rst_n_in(!btnC), .rst_n_out(rst_n));
  debug_top #(.CLK_HZ(100_000_000), .BAUD(115_200)) u_top (
    .clk(clk), .rst(!rst_n), .btn(btnU), .rx(RsRx), .tx(RsTx),
    .led(led));
endmodule
