// tmds_encoder.sv - DVI / HDMI TMDS encoding of one color channel:
// 8 data bits become 10 line bits. Stage 1 picks XOR or XNOR to reduce
// the number of transitions; stage 2 inverts the word when needed to
// keep the line DC balanced. During blanking (de = 0), the two control
// bits are sent as one of four fixed words. One clock of latency.
module tmds_encoder (
  input  logic       clk,
  input  logic       rst,
  input  logic       de,            // 1: pixel data, 0: control
  input  logic [7:0] d,
  input  logic [1:0] c,             // {c1, c0}: on channel 0, {vs, hs}
  output logic [9:0] q
);
  function automatic logic [3:0] ones(input logic [7:0] v);
    logic [3:0] n = '0;
    for (int i = 0; i < 8; i++) n += 4'(v[i]);
    return n;
  endfunction

  // ---- stage 1: transition minimising ----
  // Each bit is the previous output bit XOR (or XNOR) the data bit.
  // XNOR is used when the byte has many ones, which keeps transitions few.
  function automatic logic [8:0] stage1(input logic [7:0] v);
    logic [8:0] t;
    logic       x;
    x    = (ones(v) > 4'd4) || (ones(v) == 4'd4 && !v[0]);
    t[0] = v[0];
    for (int i = 1; i < 8; i++)
      t[i] = x ? !(t[i-1] ^ v[i]) : (t[i-1] ^ v[i]);
    t[8] = !x;                        // tells the receiver which was used
    return t;
  endfunction

  logic [8:0] qm;
  assign qm = stage1(d);

  // ---- stage 2: DC balance, with a running disparity count ----
  logic signed [4:0] cnt = '0;       // ones minus zeros sent so far
  logic signed [4:0] diff;           // ones minus zeros in qm[7:0]
  assign diff = 5'(signed'({1'b0, ones(qm[7:0])})) * 2 - 5'sd8;

  always_ff @(posedge clk) begin
    if (rst) begin
      cnt <= '0;
      q   <= 10'b1101010100;           // the blanking word for c = 00
    end else if (!de) begin
      cnt <= '0;
      case (c)
        2'b00:   q <= 10'b1101010100;
        2'b01:   q <= 10'b0010101011;
        2'b10:   q <= 10'b0101010100;
        default: q <= 10'b1010101011;
      endcase
    end else if (cnt == 0 || diff == 0) begin
      q   <= {!qm[8], qm[8], qm[8] ? qm[7:0] : ~qm[7:0]};
      cnt <= qm[8] ? cnt + diff : cnt - diff;
    end else if ((cnt > 0 && diff > 0) || (cnt < 0 && diff < 0)) begin
      q   <= {1'b1, qm[8], ~qm[7:0]};
      cnt <= cnt - diff + (qm[8] ? 5'sd2 : 5'sd0);
    end else begin
      q   <= {1'b0, qm[8], qm[7:0]};
      cnt <= cnt + diff - (qm[8] ? 5'sd0 : 5'sd2);
    end
  end
endmodule
