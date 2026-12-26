// top_tangnano20k.sv - Project 6 on the Tang Nano 20K: a 512-entry FIFO.
//   S1 writes the next value of an LFSR, S2 reads one entry.
//   LED5 full, LED4 empty, LED3..LED0 low four bits of the last value read.
module top_tangnano20k #(
  parameter logic BTN_ACTIVE_LOW = 1'b0
) (
  input  logic       clk,
  input  logic       s1, s2,
  output logic [5:0] led_n
);
  logic s1_s, s2_s, wr, rd;
  sync_2ff u_s1 (.clk(clk), .async_in(s1 ^ BTN_ACTIVE_LOW),
                 .sync_out(s1_s));
  sync_2ff u_s2 (.clk(clk), .async_in(s2 ^ BTN_ACTIVE_LOW),
                 .sync_out(s2_s));
  debounce #(.STABLE_CYCLES(270_000)) u_d1 (
    .clk(clk), .btn_sync(s1_s), .level(), .pressed(wr));
  debounce #(.STABLE_CYCLES(270_000)) u_d2 (
    .clk(clk), .btn_sync(s2_s), .level(), .pressed(rd));

  /* verilator lint_off UNUSEDSIGNAL */   // only some bits are shown
  logic [15:0] rnd;
  lfsr16 u_lfsr (.clk(clk), .step(wr), .value(rnd));

  logic [7:0] rd_data;
  /* verilator lint_on UNUSEDSIGNAL */
  logic       full, empty;
  fifo_sync #(.DW(8), .AW(9)) u_fifo (
    .clk(clk), .rst(1'b0),
    .wr_en(wr), .wr_data(rnd[7:0]), .full(full), .almost_full(),
    .rd_en(rd), .rd_data(rd_data), .empty(empty), .count());

  logic [5:0] led;
  assign led   = {full, empty, rd_data[3:0]};
  assign led_n = ~led;
endmodule
