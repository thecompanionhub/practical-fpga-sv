// updown_counter.sv - the common counter patterns in one module.
module updown_counter #(
  parameter int unsigned W = 8
) (
  input  logic         clk,
  input  logic         rst,      // synchronous, active high
  input  logic         en,       // count only when high (a clock enable)
  input  logic         up,       // 1 = count up, 0 = count down
  input  logic         load,     // load takes priority over counting
  input  logic [W-1:0] load_val,
  output logic [W-1:0] count,
  output logic         at_max,   // terminal count going up
  output logic         at_min    // terminal count going down
);
  always_ff @(posedge clk) begin
    if (rst)       count <= '0;
    else if (load) count <= load_val;
    else if (en)   count <= up ? count + 1'b1 : count - 1'b1;
  end

  assign at_max = (count == {W{1'b1}});
  assign at_min = (count == '0);
endmodule
