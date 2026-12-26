// top_basys3.sv - Project 8 on the Basys 3: 100 MHz writer, 75 MHz
// reader. sw[0] runs the writer, sw[1] the reader, btnC resets.
// LD0 = error (latched), LD1 = MMCM locked. The display shows the top 16
// bits of the count of checked values, sent to 100 MHz by a handshake.
module top_basys3
  import display_pkg::*;
(
  input  logic        clk,          // 100 MHz
  input  logic [1:0]  sw,
  input  logic        btnC,
  output logic [15:0] led,
  output logic [6:0]  seg,
  output logic        dp,
  output logic [3:0]  an
);
  logic clk_rd, locked;
  mmcm_75 u_mmcm (.clk_in(clk), .clk_out(clk_rd), .locked(locked));

  // ---- one reset per domain, each released by its own clock ----
  logic rst_wr_n, rst_rd_n;
  reset_sync u_rw (.clk(clk),    .rst_n_in(!btnC && locked),
                   .rst_n_out(rst_wr_n));
  reset_sync u_rr (.clk(clk_rd), .rst_n_in(!btnC && locked),
                   .rst_n_out(rst_rd_n));

  // ---- each switch is synchronized into the domain that uses it ----
  logic wr_go, rd_go;
  sync_2ff u_s0 (.clk(clk),    .async_in(sw[0]), .sync_out(wr_go));
  sync_2ff u_s1 (.clk(clk_rd), .async_in(sw[1]), .sync_out(rd_go));

  logic        error_rd;
  /* verilator lint_off UNUSEDSIGNAL */
  logic [31:0] count_rd;           // low half changes too fast to show
  /* verilator lint_on UNUSEDSIGNAL */
  cdc_tester u_test (.wr_clk(clk), .rd_clk(clk_rd),
    .rst_wr(!rst_wr_n), .rst_rd(!rst_rd_n),
    .wr_go(wr_go), .rd_go(rd_go),
    .error_rd(error_rd), .count_rd(count_rd));

  // ---- back to 100 MHz: one bit by synchronizer, 16 bits by handshake --
  logic error_100;
  sync_2ff u_se (.clk(clk), .async_in(error_rd), .sync_out(error_100));

  logic [15:0] shown;
  logic        busy_rd;
  /* verilator lint_off UNUSEDSIGNAL */
  logic        valid_100;          // not needed: we show every value
  /* verilator lint_on UNUSEDSIGNAL */
  handshake_sync #(.W(16)) u_hs (
    .clk_a(clk_rd), .send_a(!busy_rd), .data_a(count_rd[31:16]),
    .busy_a(busy_rd),
    .clk_b(clk), .valid_b(valid_100), .data_b(shown));

  seg_t       seg_hi;
  logic       dp_hi;
  logic [3:0] en_hi;
  seg7_scan #(.CLK_HZ(100_000_000)) u_scan (
    .clk(clk), .value(shown), .dp(4'b0000),
    .seg(seg_hi), .seg_dp(dp_hi), .digit_en(en_hi));
  assign seg = ~seg_hi;
  assign dp  = ~dp_hi;
  assign an  = ~en_hi;
  assign led = {14'd0, locked, error_100};
endmodule
