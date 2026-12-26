// ram_sp.sv - single-port RAM with a synchronous read. Infers block RAM.
module ram_sp #(
  parameter int unsigned DW = 8,     // data width
  parameter int unsigned AW = 10     // address width: 2**AW words
) (
  input  logic          clk,
  input  logic          we,
  input  logic [AW-1:0] addr,
  input  logic [DW-1:0] wdata,
  output logic [DW-1:0] rdata
);
  logic [DW-1:0] mem [2**AW];

  always_ff @(posedge clk) begin
    if (we) mem[addr] <= wdata;
    rdata <= mem[addr];     // read-first: returns the old value on a write
  end
endmodule
