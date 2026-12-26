// pwm.sv - pulse-width modulation. The output is high for duty out of
// 2**W counts of each period. duty = 0 is always off; duty = 2**W - 1 is
// on for all but one count.
module pwm #(
  parameter int unsigned W = 8
) (
  input  logic         clk,
  input  logic         en,        // advance the period counter
  input  logic [W-1:0] duty,
  output logic         out,
  output logic         period_start
);
  logic [W-1:0] count = '0;
  logic [W-1:0] duty_r = '0;      // duty is sampled once per period

  always_ff @(posedge clk) begin
    if (en) begin
      count <= count + 1'b1;
      if (count == {W{1'b1}}) duty_r <= duty;
    end
  end

  assign period_start = en && (count == {W{1'b1}});
  always_ff @(posedge clk) out <= (count < duty_r);
endmodule
