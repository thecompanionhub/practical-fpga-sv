// ram_lut.sv - asynchronous read. Block RAM cannot do this, so the tools
// build distributed (LUT) RAM. Fine for small memories such as 16 x 8.
module ram_lut #(
  parameter int unsigned DW = 8,
  parameter int unsigned AW = 4
) (
  input  logic          clk,
  input  logic          we,
  input  logic [AW-1:0] waddr,
  input  logic [DW-1:0] wdata,
  input  logic [AW-1:0] raddr,
  output logic [DW-1:0] rdata
);
  logic [DW-1:0] mem [2**AW];

  always_ff @(posedge clk) if (we) mem[waddr] <= wdata;
  assign rdata = mem[raddr];            // no clock on the read
endmodule
