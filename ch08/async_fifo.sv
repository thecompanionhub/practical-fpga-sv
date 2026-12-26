// async_fifo.sv - Project 8: a FIFO with a different clock on each side.
// Pointers cross between domains as Gray codes through two-flop
// synchronizers. Depth = 2**AW. rd_data follows rd_en by one rd_clk.
module async_fifo #(
  parameter int unsigned DW = 8,
  parameter int unsigned AW = 4
) (
  // write domain
  input  logic          wr_clk,
  input  logic          wr_rst,     // synchronous to wr_clk
  input  logic          wr_en,
  input  logic [DW-1:0] wr_data,
  output logic          full,
  // read domain
  input  logic          rd_clk,
  input  logic          rd_rst,     // synchronous to rd_clk
  input  logic          rd_en,
  output logic [DW-1:0] rd_data,
  output logic          empty
);
  // ---- storage: written on wr_clk, read on rd_clk ----
  logic [DW-1:0] mem [2**AW];

  // ---- pointers, AW+1 bits: binary for addressing, Gray for crossing --
  logic [AW:0] wbin = '0, wgray = '0;   // owned by wr_clk
  logic [AW:0] rbin = '0, rgray = '0;   // owned by rd_clk

  // ---- write side ----
  logic [AW:0] wbin_next, wgray_next;
  (* ASYNC_REG = "TRUE" *) logic [AW:0] rgray_w1 = '0, rgray_w2 = '0;

  assign wbin_next  = wbin + (AW+1)'(wr_en && !full);
  assign wgray_next = wbin_next ^ (wbin_next >> 1);

  always_ff @(posedge wr_clk) begin
    if (wr_en && !full) mem[wbin[AW-1:0]] <= wr_data;
    if (wr_rst) begin
      wbin  <= '0;
      wgray <= '0;
    end else begin
      wbin  <= wbin_next;
      wgray <= wgray_next;
    end
    {rgray_w2, rgray_w1} <= {rgray_w1, rgray};    // read pointer -> write
  end

  // Full: the write pointer has gone round once more than the read pointer.
  // In Gray code that means the top two bits differ and the rest are equal.
  logic full_r = 1'b0;
  always_ff @(posedge wr_clk)
    if (wr_rst) full_r <= 1'b0;
    else        full_r <= (wgray_next ==
                           {~rgray_w2[AW:AW-1], rgray_w2[AW-2:0]});
  assign full = full_r;

  // ---- read side ----
  logic [AW:0] rbin_next, rgray_next;
  (* ASYNC_REG = "TRUE" *) logic [AW:0] wgray_r1 = '0, wgray_r2 = '0;

  assign rbin_next  = rbin + (AW+1)'(rd_en && !empty);
  assign rgray_next = rbin_next ^ (rbin_next >> 1);

  always_ff @(posedge rd_clk) begin
    if (rd_en && !empty) rd_data <= mem[rbin[AW-1:0]];
    if (rd_rst) begin
      rbin  <= '0;
      rgray <= '0;
    end else begin
      rbin  <= rbin_next;
      rgray <= rgray_next;
    end
    {wgray_r2, wgray_r1} <= {wgray_r1, wgray};    // write pointer -> read
  end

  // Empty: the read pointer has caught up with the (synchronized) writer.
  logic empty_r = 1'b1;
  always_ff @(posedge rd_clk)
    if (rd_rst) empty_r <= 1'b1;
    else        empty_r <= (rgray_next == wgray_r2);
  assign empty = empty_r;
endmodule
