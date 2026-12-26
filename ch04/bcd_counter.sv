// bcd_counter.sv - four-digit decimal counter, 0000..9999, saturating.
module bcd_counter (
  input  logic        clk,
  input  logic        clear,
  input  logic        inc,
  output logic [15:0] bcd,     // {thousands, hundreds, tens, ones}
  output logic        at_max   // all four digits are 9
);
  logic [3:0] d0 = '0, d1 = '0, d2 = '0, d3 = '0;

  function automatic logic [3:0] next(input logic [3:0] x);
    return (x == 4'd9) ? 4'd0 : x + 4'd1;
  endfunction

  // A digit steps when every digit below it is about to wrap from 9 to 0.
  logic c1, c2, c3;
  assign c1     = (d0 == 4'd9);
  assign c2     = c1 && (d1 == 4'd9);
  assign c3     = c2 && (d2 == 4'd9);
  assign at_max = c3 && (d3 == 4'd9);

  always_ff @(posedge clk) begin
    if (clear) begin
      {d3, d2, d1, d0} <= '0;
    end else if (inc && !at_max) begin
      d0 <= next(d0);
      if (c1) d1 <= next(d1);
      if (c2) d2 <= next(d2);
      if (c3) d3 <= next(d3);
    end
  end

  assign bcd = {d3, d2, d1, d0};
endmodule
