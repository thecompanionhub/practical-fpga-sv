// top_basys3.sv - Project 17 on the Basys 3. btnC resets; eight LEDs show
// the top bits of the filter's output; the analyzer uses the USB-UART.
module top_basys3 #(
  parameter bit PIPE = 1'b1
) (
  input  logic       clk,      // 100 MHz
  input  logic       btnC,
  input  logic       RsRx,
  output logic       RsTx,
  output logic [7:0] led
);
  logic rst_n;
  reset_sync u_rst (.clk(clk), .rst_n_in(!btnC), .rst_n_out(rst_n));
  fir_demo #(.CLK_HZ(100_000_000), .BAUD(115_200), .PIPE(PIPE)) u_demo (
    .clk(clk), .rst(!rst_n), .rx(RsRx), .tx(RsTx), .led(led));
endmodule
