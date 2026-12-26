// top_tangnano20k.sv - Project 2 on the Tang Nano 20K.
// The board has no display, so one external common-cathode digit is wired
// to seven header pins through resistors. It counts 0..F, one step a second.
module top_tangnano20k
  import display_pkg::*;
(
  input  logic       clk,     // 27 MHz
  output logic [6:0] seg,     // to segments a..g, active high
  output logic [5:0] led_n    // on-board LEDs, active low
);
  localparam int unsigned CLK_HZ = 27_000_000;
  localparam int unsigned W      = $clog2(CLK_HZ);

  logic [W-1:0] tick_count = '0;
  logic [3:0]   value      = '0;

  always_ff @(posedge clk) begin
    if (tick_count == W'(CLK_HZ - 1)) begin
      tick_count <= '0;
      value      <= value + 4'd1;
    end else begin
      tick_count <= tick_count + 1'b1;
    end
  end

  hex7seg u_dec (.hex(value), .seg(seg));
  assign led_n = ~{2'b00, value};   // also show the value in binary
endmodule
