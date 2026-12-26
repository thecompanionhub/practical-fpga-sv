// cdc_tester.sv - Project 8 on hardware: stream a counting sequence
// through the async FIFO and check it on the far side, forever.
module cdc_tester #(parameter int unsigned AW = 4) (
  input  logic        wr_clk,
  input  logic        rd_clk,
  input  logic        rst_wr,      // already synchronous to wr_clk
  input  logic        rst_rd,      // already synchronous to rd_clk
  input  logic        wr_go,       // write domain: produce data
  input  logic        rd_go,       // read domain: consume data
  output logic        error_rd,    // sticky, in the read domain
  output logic [31:0] count_rd     // values checked, in the read domain
);
  // ---- write domain: an incrementing byte, written whenever possible ----
  logic [7:0] next_val = '0;
  logic       full, wr_en;
  assign wr_en = wr_go && !full;
  always_ff @(posedge wr_clk)
    if (rst_wr)     next_val <= '0;
    else if (wr_en) next_val <= next_val + 1'b1;

  // ---- the crossing ----
  logic [7:0] rd_data;
  logic       empty, rd_en;
  async_fifo #(.DW(8), .AW(AW)) u_fifo (
    .wr_clk(wr_clk), .wr_rst(rst_wr), .wr_en(wr_en), .wr_data(next_val),
    .full(full),
    .rd_clk(rd_clk), .rd_rst(rst_rd), .rd_en(rd_en), .rd_data(rd_data),
    .empty(empty));

  // ---- read domain: every value must be one more than the last ----
  assign rd_en = rd_go && !empty;
  logic       got = 1'b0;          // rd_data is valid this cycle
  logic [7:0] expect_val = '0;
  always_ff @(posedge rd_clk) begin
    got <= rd_en;
    if (rst_rd) begin
      expect_val <= '0;
      error_rd   <= 1'b0;
      count_rd   <= '0;
    end else if (got) begin
      if (rd_data != expect_val) error_rd <= 1'b1;
      expect_val <= rd_data + 1'b1;
      count_rd   <= count_rd + 1'b1;
    end
  end
endmodule
