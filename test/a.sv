module blinky #(parameter int unsigned CLK_HZ = 100_000_000) (
  input  logic clk,
  output logic led
);
  logic [$clog2(CLK_HZ)-1:0] count = '0;
  always_ff @(posedge clk) begin
    if (count == CLK_HZ/2 - 1) begin
      count <= '0;
      led   <= ~led;
    end else count <= count + 1'b1;
  end
endmodule
