// fifo_bind.sv - attach the checkers to every fifo_sync in the design.
// Names on the right are signals inside fifo_sync; AW is its parameter.
bind fifo_sync fifo_props #(.AW(AW), .ALMOST_FULL(ALMOST_FULL)) u_props (
  .clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en), .full(full),
  .empty(empty), .almost_full(almost_full), .count(count));

bind fifo_sync fifo_cov #(.AW(AW)) u_cov (
  .clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en), .full(full),
  .count(count));
