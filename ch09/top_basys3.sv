// top_basys3.sv - Project 9 on the Basys 3: the console on the USB-UART.
// Open a terminal at 115200 baud, 8N1. btnC resets.
module top_basys3 (
  input  logic        clk,        // 100 MHz
  input  logic        btnC,
  input  logic        RsRx,       // from the PC (the FTDI chip's TX)
  output logic        RsTx,       // to the PC
  input  logic [15:0] sw,
  output logic [15:0] led
);
  logic rst_n;
  reset_sync u_rst (.clk(clk), .rst_n_in(!btnC), .rst_n_out(rst_n));

  // Switches change slowly, but they are still asynchronous inputs.
  logic [15:0] sw_s;
  for (genvar i = 0; i < 16; i++) begin : g_sw
    sync_2ff u_s (.clk(clk), .async_in(sw[i]), .sync_out(sw_s[i]));
  end

  uart_console #(.CLK_HZ(100_000_000), .BAUD(115_200)) u_con (
    .clk(clk), .rst(!rst_n), .rx(RsRx), .tx(RsTx), .sw(sw_s), .led(led));
endmodule
