// rom_init.sv - a ROM whose contents come from a hex file at build time.
module rom_init #(
  parameter int unsigned DW   = 8,
  parameter int unsigned AW   = 8,
  parameter string       FILE = "sine256.hex"
) (
  input  logic          clk,
  input  logic [AW-1:0] addr,
  output logic [DW-1:0] data
);
  logic [DW-1:0] rom [2**AW];
  initial $readmemh(FILE, rom);          // simulation and synthesis

  always_ff @(posedge clk) data <= rom[addr];
endmodule
