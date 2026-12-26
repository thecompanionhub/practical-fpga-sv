// seg7_scan.sv - Project 2: drive a 4-digit multiplexed display.
// Shows one digit at a time, fast enough that the eye sees all four.
module seg7_scan
  import display_pkg::*;
#(
  parameter int unsigned CLK_HZ  = 100_000_000,
  parameter int unsigned SCAN_HZ = 1_000          // digit changes per second
) (
  input  logic        clk,
  input  logic [15:0] value,    // four hex digits, digit 3 on the left
  input  logic [3:0]  dp,       // decimal points, 1 = lit
  output seg_t        seg,      // active high, {g,f,e,d,c,b,a}
  output logic        seg_dp,   // active high
  output logic [3:0]  digit_en  // one-hot, 1 = this digit is on
);
  localparam int unsigned DIV = CLK_HZ / SCAN_HZ;
  localparam int unsigned W   = $clog2(DIV);

  logic [W-1:0] div_count = '0;
  digit_e       sel       = DIGIT0;

  // Step to the next digit every DIV clocks.
  always_ff @(posedge clk) begin
    if (div_count == W'(DIV - 1)) begin
      div_count <= '0;
      sel       <= digit_e'(sel + 2'd1);   // wraps from 3 back to 0
    end else begin
      div_count <= div_count + 1'b1;
    end
  end

  // Pick the 4-bit slice for the selected digit: bits [4*sel +: 4].
  logic [3:0] nibble;
  assign nibble = value[4*sel +: 4];

  assign seg      = hex_to_seg(nibble);
  assign seg_dp   = dp[sel];
  assign digit_en = 4'b0001 << sel;
endmodule
