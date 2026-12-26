// fifo_formal.sv - Project 15: the formal test harness for fifo_sync.
// Every input of this module is free: the solver may choose any value on
// any clock. The assumptions limit those choices; the assertions must
// then hold on every clock of every possible run.
module fifo_formal #(
  parameter int unsigned AW = 2,          // 4 entries: small, fast proofs
  parameter int unsigned DW = 4
) (
  input logic          clk,
  input logic          rst,
  input logic          wr_en,
  input logic          rd_en,
  input logic [DW-1:0] wr_data
);
  localparam int unsigned DEPTH = 2**AW;
  logic [DW-1:0] rd_data;
  logic          full, empty, almost_full;
  logic [AW:0]   count;

  fifo_sync #(.DW(DW), .AW(AW), .ALMOST_FULL(DEPTH - 1)) dut (.*);

  // $past() has no meaning on the first clock, so remember when it does
  logic f_past_valid = 1'b0;
  always_ff @(posedge clk) f_past_valid <= 1'b1;

  // ---- assumptions: the environment starts with a reset
  always_comb if (!f_past_valid) assume (rst);

  // ---- assertions on every clock
  always_comb begin
    a_range: assert (count <= (AW+1)'(DEPTH));
    a_full:  assert (full  == (count == (AW+1)'(DEPTH)));
    a_empty: assert (empty == (count == '0));
    a_both:  assert (!(full && empty));
  end

  // ---- assertions about what one clock does
  always_ff @(posedge clk) begin
    if (f_past_valid && !$past(rst)) begin
      // a write to a full FIFO with no read changes nothing: no overflow
      if ($past(full && wr_en && !rd_en))
        a_no_overflow: assert (count == $past(count) && full);
      // a read from an empty FIFO with no write: no underflow
      if ($past(empty && rd_en && !wr_en))
        a_no_underflow: assert (count == $past(count) && empty);
      // otherwise the count moves by what was accepted
      a_step: assert (count == $past(count)
                      + (AW+1)'($past(wr_en && !full))
                      - (AW+1)'($past(rd_en && !empty)));
    end
    if (f_past_valid && $past(rst))
      a_reset: assert (empty && count == 0);
  end

  // ---- covers: show that the interesting states can be reached at all
  logic f_was_full = 1'b0;
  always_ff @(posedge clk)
    if (rst)       f_was_full <= 1'b0;
    else if (full) f_was_full <= 1'b1;

  always_comb begin
    c_full:          cover (full);
    c_full_both:     cover (full && wr_en && rd_en && !rst);
    c_full_to_empty: cover (f_was_full && empty && !rst);
  end
endmodule
