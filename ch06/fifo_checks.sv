// fifo_checks.sv - first assertions: rules the FIFO's flags must obey on
// every clock. Immediate assertions in a clocked block run in every
// simulator in this book. Chapter 12 rewrites them as concurrent ones.
module fifo_checks #(parameter int unsigned AW = 9) (
  input logic        clk,
  input logic        rst,
  input logic        wr_en, rd_en,
  input logic        full, empty, almost_full,
  input logic [AW:0] count
);
  localparam int unsigned DEPTH = 2**AW;
  logic [AW:0] prev_count = '0;
  logic        prev_wr = 1'b0, prev_rd = 1'b0, prev_full = 1'b0;
  logic        prev_empty = 1'b1;

  always @(posedge clk) begin
    if (!rst) begin
      // flags must agree with the count
      assert (empty == (count == 0))
        else $error("empty=%b but count=%0d", empty, count);
      assert (full == (int'(count) == DEPTH))
        else $error("full=%b but count=%0d", full, count);
      assert (int'(count) <= DEPTH)
        else $error("count=%0d is larger than the depth", count);
      assert (!(full && empty))
        else $error("full and empty at the same time");
      // the count moves by the accepted writes minus the accepted reads
      assert (int'(count) == int'(prev_count)
                       + ((prev_wr && !prev_full) ? 1 : 0)
                       - ((prev_rd && !prev_empty) ? 1 : 0))
        else $error("count went from %0d to %0d", prev_count, count);
    end
    prev_count <= rst ? '0 : count;
    prev_wr    <= wr_en && !rst;
    prev_rd    <= rd_en && !rst;
    prev_full  <= full;
    prev_empty <= empty;
  end
endmodule
