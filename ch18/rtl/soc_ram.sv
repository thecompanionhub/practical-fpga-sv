// soc_ram.sv - Project 18: the program and data memory. 32-bit words with
// a write enable per byte, answered one clock after a request, so it maps
// to block RAM. INIT names a $readmemh file with one 32-bit word per line.
module soc_ram #(
  parameter int unsigned WORDS = 4096,           // 16 KB
  parameter              INIT  = ""               // a file name
) (
  input  logic        clk,
  input  logic        rst,
  input  logic        valid,
  /* verilator lint_off UNUSEDSIGNAL */   // each uses only the bits it needs
  input  logic [31:0] addr,
  input  logic [31:0] wdata,
  input  logic [3:0]  wstrb,
  /* verilator lint_on UNUSEDSIGNAL */
  output logic        ready,
  output logic [31:0] rdata
);
  localparam int unsigned AW = $clog2(WORDS);
  logic [31:0]   mem [WORDS];
  logic [AW-1:0] idx;
  initial if (INIT != "") $readmemh(INIT, mem);

  assign idx = addr[AW+1:2];

  always_ff @(posedge clk) begin
    ready <= !rst && valid && !ready;
    rdata <= mem[idx];
    for (int b = 0; b < 4; b++)
      if (valid && !ready && wstrb[b]) mem[idx][8*b +: 8] <= wdata[8*b +: 8];
  end
endmodule
