// counter10.sv - Chapter 15: a counter that runs 0, 1, ... 9, 0, ...
// A first formal proof. The properties sit inside `ifdef FORMAL, which
// the formal tools define and synthesis does not.
module counter10 (
  input  logic       clk,
  input  logic       rst,
  output logic [3:0] q
);
  logic [3:0] q_r = 4'd0;
  assign q = q_r;

  always_ff @(posedge clk)
    if (rst || q_r == 4'd9) q_r <= 4'd0;
    else                    q_r <= q_r + 4'd1;

`ifdef FORMAL
  // the count never reaches 10
  always_comb assert (q_r <= 4'd9);
  // and every value from 0 to 9 can be reached: show one way to get to 9
  always_comb cover (q_r == 4'd9);
`endif
endmodule
