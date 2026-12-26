// sum8.sv - Project 7: add eight 16-bit values, three ways.
//   MODE 0: a linear chain of seven adders   (long path: breaks timing)
//   MODE 1: a balanced tree of adders         (shorter path)
//   MODE 2: the tree with a register after each level (pipelined)
// Inputs and output are registered. Latency from x to y: 2 clocks for
// MODE 0 and 1, 4 clocks for MODE 2.
module sum8 #(
  parameter int MODE = 0
) (
  input  logic        clk,
  input  logic [15:0] x [8],
  output logic [18:0] y
);

  logic [15:0] xr [8];
  always_ff @(posedge clk)
    for (int i = 0; i < 8; i++) xr[i] <= x[i];

  logic [18:0] sum;
  generate
    if (MODE == 0) begin : g_chain
      always_comb begin
        sum = 19'(xr[0]);
        for (int i = 1; i < 8; i++) sum = sum + 19'(xr[i]);
      end
    end else if (MODE == 1) begin : g_tree
      logic [16:0] l1 [4];
      logic [17:0] l2 [2];
      always_comb begin
        for (int i = 0; i < 4; i++) l1[i] = 17'(xr[2*i]) + 17'(xr[2*i+1]);
        for (int i = 0; i < 2; i++) l2[i] = 18'(l1[2*i]) + 18'(l1[2*i+1]);
        sum = 19'(l2[0]) + 19'(l2[1]);
      end
    end else begin : g_pipe
      logic [16:0] l1 [4];
      logic [17:0] l2 [2];
      always_ff @(posedge clk) begin
        for (int i = 0; i < 4; i++) l1[i] <= 17'(xr[2*i]) + 17'(xr[2*i+1]);
        for (int i = 0; i < 2; i++) l2[i] <= 18'(l1[2*i]) + 18'(l1[2*i+1]);
      end
      assign sum = 19'(l2[0]) + 19'(l2[1]);
    end
  endgenerate

  always_ff @(posedge clk) y <= sum;
endmodule
