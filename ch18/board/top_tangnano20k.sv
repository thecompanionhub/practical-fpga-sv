// top_tangnano20k.sv - Project 18 on the Tang Nano 20K. S1 resets, S2 is
// button 0, the six LEDs show the low bits of GPIO LED, and the firmware
// talks over the on-board USB-UART at 115,200 baud.
module top_tangnano20k #(
  parameter bit BTN_ACTIVE_LOW = 1'b0      // check your board (Chapter 4)
) (
  input  logic       clk,                  // 27 MHz
  input  logic       btn_s1,
  input  logic       btn_s2,
  input  logic       uart_rx,
  output logic       uart_tx,
  output logic [5:0] led_n
);
  logic rst_n, s2;
  reset_sync u_rst (.clk(clk), .rst_n_in(BTN_ACTIVE_LOW ? btn_s1 : !btn_s1),
                    .rst_n_out(rst_n));
  sync_2ff u_btn (.clk(clk), .async_in(BTN_ACTIVE_LOW ? !btn_s2 : btn_s2),
                  .sync_out(s2));

  /* verilator lint_off UNUSEDSIGNAL */      // used only in simulation
  logic [7:0]  led;
  logic        trap, exit_valid;
  logic [31:0] exit_code;
  /* verilator lint_on UNUSEDSIGNAL */
  soc #(.CLK_HZ(27_000_000), .BAUD(115_200),
        .FIRMWARE("fw/firmware.hex")) u_soc (
    .clk(clk), .rst(!rst_n), .rx(uart_rx), .tx(uart_tx),
    .btn({3'b000, s2}), .led(led), .trap(trap), .exit_valid(exit_valid),
    .exit_code(exit_code));
  assign led_n = ~led[5:0];
endmodule
