// tone_gen.sv - Project 17: a test signal of two sine waves, one below
// and one well above the filter's cut-off, made with phase accumulators
// (Chapter 9) and a sine table in block RAM or LUTs. One new sample on
// every clock where tick is high.
module tone_gen #(
  parameter logic [31:0] INC_LO = 32'd85_899_346,    // 0.02 x fs
  parameter logic [31:0] INC_HI = 32'd1_288_490_189  // 0.30 x fs
) (
  input  logic               clk,
  input  logic               tick,
  output logic               valid,
  output logic signed [15:0] x        // (lo + hi) at a little under half
);
  logic signed [15:0] sine [256];
  initial $readmemh("sine256.hex", sine);

  logic [31:0]        ph_lo = '0, ph_hi = '0;
  logic signed [15:0] s_lo = '0, s_hi = '0;
  logic               t1 = 1'b0;

  always_ff @(posedge clk) begin
    t1    <= tick;
    valid <= t1;
    if (tick) begin
      ph_lo <= ph_lo + INC_LO;
      ph_hi <= ph_hi + INC_HI;
      s_lo  <= sine[ph_lo[31:24]];
      s_hi  <= sine[ph_hi[31:24]];
    end
    // each tone at 7/16 of full scale, so their sum cannot overflow:
    // 7 s / 16 = (8 s - s) / 16, with shifts rather than a multiplier
    if (t1) x <= 16'(((20'(s_lo) <<< 3) - 20'(s_lo)
                    + (20'(s_hi) <<< 3) - 20'(s_hi)) >>> 4);
  end
endmodule
