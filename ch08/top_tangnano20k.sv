// top_tangnano20k.sv - Project 8 on the Tang Nano 20K: 27 MHz writer,
// 50.14 MHz reader. Both run all the time; S1 resets.
// LED0 = error (latched), LED1 = PLL locked, LED2-5 = bits 27:24 of the
// count of checked values, sent back to 27 MHz by a handshake.
module top_tangnano20k #(
  parameter bit BTN_ACTIVE_LOW = 1'b0  // check your board (Chapter 4)
) (
  input  logic       clk,      // 27 MHz
  input  logic       btn_s1,
  output logic [5:0] led_n
);
  logic clk_rd, locked;
  pll_50 u_pll (.clock_in(clk), .clock_out(clk_rd), .locked(locked));

  logic pressed;
  assign pressed = BTN_ACTIVE_LOW ? !btn_s1 : btn_s1;

  logic rst_wr_n, rst_rd_n;
  reset_sync u_rw (.clk(clk),    .rst_n_in(!pressed && locked),
                   .rst_n_out(rst_wr_n));
  reset_sync u_rr (.clk(clk_rd), .rst_n_in(!pressed && locked),
                   .rst_n_out(rst_rd_n));

  logic        error_rd;
  /* verilator lint_off UNUSEDSIGNAL */
  logic [31:0] count_rd;           // low half changes too fast to show
  /* verilator lint_on UNUSEDSIGNAL */
  cdc_tester #(.AW(5)) u_test (.wr_clk(clk), .rd_clk(clk_rd),
    .rst_wr(!rst_wr_n), .rst_rd(!rst_rd_n),
    .wr_go(1'b1), .rd_go(1'b1),
    .error_rd(error_rd), .count_rd(count_rd));

  logic error_27;
  sync_2ff u_se (.clk(clk), .async_in(error_rd), .sync_out(error_27));

  /* verilator lint_off UNUSEDSIGNAL */
  logic [15:0] shown;              // count bits 31:16; 11:8 are shown
  logic        valid_27;
  /* verilator lint_on UNUSEDSIGNAL */
  logic        busy_rd;
  handshake_sync #(.W(16)) u_hs (
    .clk_a(clk_rd), .send_a(!busy_rd), .data_a(count_rd[31:16]),
    .busy_a(busy_rd),
    .clk_b(clk), .valid_b(valid_27), .data_b(shown));

  assign led_n = ~{shown[11:8], locked, error_27};
endmodule
