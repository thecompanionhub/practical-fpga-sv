// mod_counter.sv - counts 0 .. MODULUS-1 and wraps, with a wrap pulse.
module mod_counter #(
  parameter int unsigned MODULUS = 10
) (
  input  logic                       clk,
  input  logic                       rst,
  input  logic                       en,
  output logic [$clog2(MODULUS)-1:0] count,
  output logic                       wrap    // high on the last count
);
  localparam int unsigned W = $clog2(MODULUS);

  assign wrap = en && (count == W'(MODULUS - 1));

  always_ff @(posedge clk) begin
    if (rst || wrap) count <= '0;
    else if (en)     count <= count + 1'b1;
  end
endmodule
