// top_basys3.sv - Project 18 on the Basys 3. btnC resets, btnU is
// button 0, the eight LEDs show GPIO LED, and the firmware talks over the
// USB-UART at 115,200 baud. The 100 MHz clock runs the whole system.
module top_basys3 (
  input  logic       clk,                  // 100 MHz
  input  logic       btnC,
  input  logic       btnU,
  input  logic       RsRx,
  output logic       RsTx,
  output logic [7:0] led
);
  logic rst_n, u;
  reset_sync u_rst (.clk(clk), .rst_n_in(!btnC), .rst_n_out(rst_n));
  sync_2ff   u_btn (.clk(clk), .async_in(btnU), .sync_out(u));

  /* verilator lint_off UNUSEDSIGNAL */      // used only in simulation
  logic        trap, exit_valid;
  logic [31:0] exit_code;
  /* verilator lint_on UNUSEDSIGNAL */
  soc #(.CLK_HZ(100_000_000), .BAUD(115_200),
        .FIRMWARE("fw/firmware.hex")) u_soc (
    .clk(clk), .rst(!rst_n), .rx(RsRx), .tx(RsTx), .btn({3'b000, u}),
    .led(led), .trap(trap), .exit_valid(exit_valid), .exit_code(exit_code));
endmodule
