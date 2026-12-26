// frame_buffer.sv - 160 x 120 pixels of 4 bits (16 colors) in block RAM,
// with one read port for the display and one write port for drawing.
// Read data appears one clock after the address. Starts with a picture.
module frame_buffer #(
  parameter        INIT_FILE = "picture.hex"   // a file name
) (
  input  logic        clk,
  // display side
  input  logic [7:0]  rd_x,        // 0..159
  input  logic [6:0]  rd_y,        // 0..119
  output logic [3:0]  rd_pixel,
  // drawing side
  input  logic        wr_en,
  input  logic [7:0]  wr_x,
  input  logic [6:0]  wr_y,
  input  logic [3:0]  wr_pixel
);
  localparam int unsigned W = 160, H = 120;
  logic [3:0] mem [W * H];
  initial $readmemh(INIT_FILE, mem);

  // address = y * 160 + x = y * 128 + y * 32 + x: shifts and adds
  function automatic logic [14:0] addr(input logic [7:0] x,
                                       input logic [6:0] y);
    return {y, 7'b0} + {2'b0, y, 5'b0} + 15'(x);
  endfunction

  always_ff @(posedge clk) begin
    rd_pixel <= mem[addr(rd_x, rd_y)];
    if (wr_en) mem[addr(wr_x, wr_y)] <= wr_pixel;
  end
endmodule
