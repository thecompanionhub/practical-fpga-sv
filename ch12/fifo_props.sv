// fifo_props.sv - Project 12: concurrent assertions and cover properties
// for fifo_sync. Attached with bind (see fifo_bind.sv), so the design
// file is not touched. Every port here is an input.
module fifo_props #(
  parameter int unsigned AW = 9,
  parameter int unsigned ALMOST_FULL = 2**AW - 4
) (
  input logic        clk,
  input logic        rst,
  input logic        wr_en,
  input logic        rd_en,
  input logic        full,
  input logic        empty,
  input logic        almost_full,
  input logic [AW:0] count
);
  localparam int unsigned DEPTH = 2**AW;

  // every property below is checked on the rising edge, and none is
  // checked while reset is high
  default clocking cb @(posedge clk); endclocking
  default disable iff (rst);

  logic do_wr, do_rd;
  assign do_wr = wr_en && !full;
  assign do_rd = rd_en && !empty;

  // ---- the flags agree with the count (simple, but they catch a lot)
  a_range: assert property (count <= (AW+1)'(DEPTH))
    else $error("count %0d is above the depth", count);
  a_full:  assert property (full  == (count == (AW+1)'(DEPTH)))
    else $error("full is %b with count %0d", full, count);
  a_empty: assert property (empty == (count == '0))
    else $error("empty is %b with count %0d", empty, count);
  a_almost: assert property
    (almost_full == (count >= (AW+1)'(ALMOST_FULL)))
    else $error("almost_full is %b with count %0d", almost_full, count);

  // ---- the count moves by exactly what was accepted last clock
  a_step: assert property (##1 count == $past(count)
                           + (AW+1)'($past(do_wr)) - (AW+1)'($past(do_rd)))
    else $error("count went from %0d to %0d", $past(count), count);

  // ---- no unknown values once out of reset
  a_known: assert property (!$isunknown({full, empty, count}))
    else $error("unknown flag or count");

  // ---- a sequence with repetition: DEPTH writes into an empty FIFO,
  //      with no reads, leave it full on the next clock
  sequence s_fill;
    empty ##0 (wr_en && !rd_en)[*DEPTH];
  endsequence
  a_fills: assert property (s_fill |=> full)
    else $error("%0d writes did not fill the FIFO", DEPTH);

  // ---- after reset, the FIFO is empty (checked even during reset)
  a_reset: assert property (disable iff (1'b0) rst |=> empty && count == 0)
    else $error("not empty after reset");

  // ---- corner cases we want the tests to reach
  c_wr_full:   cover property (wr_en && full);        // write refused
  c_rd_empty:  cover property (rd_en && empty);       // read refused
  c_both_full: cover property (wr_en && rd_en && full);
  c_full_to_empty: cover property (full ##[1:$] empty);
endmodule
