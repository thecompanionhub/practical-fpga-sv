// fifo_cov.sv - Project 12: functional coverage for fifo_sync. Records
// how full the FIFO was and what was asked of it, on every clock.
module fifo_cov #(
  parameter int unsigned AW = 9
) (
  input logic        clk,
  input logic        rst,
  input logic        wr_en,
  input logic        rd_en,
  input logic        full,
  input logic [AW:0] count
);
  localparam int unsigned D = 2**AW;

  covergroup cg_fifo @(posedge clk iff !rst);
    option.per_instance = 1;
    cp_level: coverpoint count {
      bins empty   = {0};
      bins low     = {[1 : D/4]};
      bins middle  = {[D/4 + 1 : 3*D/4 - 1]};
      bins high    = {[3*D/4 : D-1]};
      bins full    = {D};
    }
    cp_op: coverpoint {wr_en, rd_en} {
      bins idle  = {2'b00};
      bins read  = {2'b01};
      bins write = {2'b10};
      bins both  = {2'b11};
    }
    // every operation at every level: 20 combinations
    x_level_op: cross cp_level, cp_op;
    // the FIFO filled up, and then drained again
    cp_full_edge: coverpoint full {
      bins becomes_full  = (0 => 1);
      bins leaves_full   = (1 => 0);
    }
  endgroup

  cg_fifo cg = new();
endmodule
