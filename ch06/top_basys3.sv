// top_basys3.sv - Project 6 on the Basys 3: a 256-entry FIFO by hand.
//   sw[7:0] data to write   btnU write   btnD read   btnC reset
//   display: count (hex) | last value read     LD15 full  LD14 almost full
//   LD13 empty   LD7..LD0 echo the switches
module top_basys3
  import display_pkg::*;
(
  input  logic        clk,
  input  logic [7:0]  sw,
  input  logic        btnU, btnD, btnC,
  output logic [15:0] led,
  output logic [6:0]  seg,
  output logic        dp,
  output logic [3:0]  an
);
  localparam int unsigned AW = 8;

  logic u_s, d_s, c_s, wr, rd, rst;
  sync_2ff u_su (.clk(clk), .async_in(btnU), .sync_out(u_s));
  sync_2ff u_sd (.clk(clk), .async_in(btnD), .sync_out(d_s));
  sync_2ff u_sc (.clk(clk), .async_in(btnC), .sync_out(c_s));
  debounce u_du (.clk(clk), .btn_sync(u_s), .level(),    .pressed(wr));
  debounce u_dd (.clk(clk), .btn_sync(d_s), .level(),    .pressed(rd));
  debounce u_dc (.clk(clk), .btn_sync(c_s), .level(rst), .pressed());

  logic [7:0]  rd_data;
  logic        full, afull, empty;
  logic [AW:0] count;
  fifo_sync #(.DW(8), .AW(AW)) u_fifo (
    .clk(clk), .rst(rst),
    .wr_en(wr), .wr_data(sw), .full(full), .almost_full(afull),
    .rd_en(rd), .rd_data(rd_data), .empty(empty), .count(count));

  seg_t       seg_hi;
  logic       dp_hi;
  logic [3:0] en_hi;
  seg7_scan #(.CLK_HZ(100_000_000)) u_scan (
    .clk(clk), .value({count[7:0], rd_data}), .dp({count[8], 3'b000}),
    .seg(seg_hi), .seg_dp(dp_hi), .digit_en(en_hi));
  assign seg = ~seg_hi;
  assign dp  = ~dp_hi;
  assign an  = ~en_hi;
  assign led = {full, afull, empty, 5'b00000, sw};
endmodule
