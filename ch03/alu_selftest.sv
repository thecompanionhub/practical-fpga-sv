// alu_selftest.sv - Project 3 on the Tang Nano 20K: run the golden vectors
// on the board. The board has no switches, so the hardware checks itself.
module alu_selftest
  import alu_pkg::*;
#(
  parameter int unsigned N_VECTORS = 512,
  parameter string       ROM_FILE  = "vectors_rom.hex"
) (
  input  logic clk,
  output logic done,      // all vectors applied
  output logic pass       // done, and no vector failed
);
  // Each word: {1'b0, op[2:0], a[7:0], b[7:0], y[7:0], flags[3:0]}
  logic [31:0] rom [N_VECTORS];
  initial $readmemh(ROM_FILE, rom);

  localparam int unsigned AW = $clog2(N_VECTORS);

  logic [AW-1:0] idx     = '0;
  logic          running = 1'b1;  // still stepping through the ROM
  logic          fail    = 1'b0;
  logic [30:0]   word;            // bit 31 of every ROM word is 0
  logic [7:0]    y;
  flags_t        flags;

  // Asynchronous read: the tool builds this small ROM from LUTs.
  // (Chapter 6 shows how to get block RAM instead.)
  assign word = rom[idx][30:0];

  alu u_alu (.a(word[27:20]), .b(word[19:12]), .op(op_e'(word[30:28])),
             .y(y), .flags(flags));

  always_ff @(posedge clk) begin
    if (running) begin
      if (y != word[11:4] || flags != flags_t'(word[3:0]))
        fail <= 1'b1;
      if (idx == AW'(N_VECTORS - 1)) running <= 1'b0;
      else                           idx     <= idx + 1'b1;
    end
  end

  assign done = !running;
  assign pass = done && !fail;
endmodule
