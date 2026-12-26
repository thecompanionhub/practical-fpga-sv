// mux_assign.sv - a 2:1 multiplexer with a continuous assignment.
module mux_assign #(parameter int W = 8) (
  input  logic         sel,
  input  logic [W-1:0] a, b,
  output logic [W-1:0] y
);
  assign y = sel ? b : a;
endmodule
