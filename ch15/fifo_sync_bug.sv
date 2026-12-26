// fifo_sync_bug.sv - Chapter 15: fifo_sync with its overflow check removed.
// One clock. Data read with rd_en appears on rd_data one clock later.
module fifo_sync #(
  parameter int unsigned DW          = 8,
  parameter int unsigned AW          = 9,          // depth = 2**AW
  parameter int unsigned ALMOST_FULL = 2**AW - 4   // almost_full level
) (
  input  logic          clk,
  input  logic          rst,
  // write side
  input  logic          wr_en,
  input  logic [DW-1:0] wr_data,
  output logic          full,
  output logic          almost_full,
  // read side
  input  logic          rd_en,
  output logic [DW-1:0] rd_data,
  output logic          empty,
  // status
  output logic [AW:0]   count      // 0 .. 2**AW, so one bit wider
);
  // Pointers carry one extra bit. The low AW bits address the RAM; the top
  // bit tells "full" (same address, different lap) from "empty" (same).
  logic [AW:0] wptr = '0, rptr = '0;

  logic do_wr, do_rd;
  assign do_wr = wr_en;              // BUG: writes when full overwrite
  assign do_rd = rd_en && !empty;    // reads when empty are ignored

  ram_sdp #(.DW(DW), .AW(AW)) u_ram (
    .clk   (clk),
    .we    (do_wr), .waddr(wptr[AW-1:0]), .wdata(wr_data),
    .re    (do_rd), .raddr(rptr[AW-1:0]), .rdata(rd_data)
  );

  always_ff @(posedge clk) begin
    if (rst) begin
      wptr <= '0;
      rptr <= '0;
    end else begin
      if (do_wr) wptr <= wptr + 1'b1;
      if (do_rd) rptr <= rptr + 1'b1;
    end
  end

  assign count       = wptr - rptr;
  assign empty       = (wptr == rptr);
  assign full        = (wptr[AW-1:0] == rptr[AW-1:0])
                    && (wptr[AW] != rptr[AW]);
  assign almost_full = (count >= (AW+1)'(ALMOST_FULL));
endmodule
