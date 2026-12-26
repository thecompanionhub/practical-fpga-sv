// matmul_accel.sv - Project 18: an 8 x 8 matrix-multiply accelerator,
// C = A x B, with signed 8-bit elements and 32-bit results: the int8
// arithmetic of machine-learning inference. Eight multiply-accumulate
// units work on one row of C at a time, so the multiply takes 64 clocks.
//
//   +0x000..0x03C  A   16 words. Word 2i+h holds A[i][4h..4h+3], byte 0
//                      first. B the same, from +0x040.
//   +0x080..0x17C  C   64 words, C[i][j] at 0x080 + 4 * (8i + j), read only
//   +0x180         CTRL  write 1: start. Read: bit 0 BUSY
module matmul_accel (
  input  logic        clk,
  input  logic        rst,
  input  logic        valid,
  /* verilator lint_off UNUSEDSIGNAL */   // uses only the bits it needs
  input  logic [31:0] addr,
  input  logic [31:0] wdata,
  input  logic [3:0]  wstrb,
  /* verilator lint_on UNUSEDSIGNAL */
  output logic        ready,
  output logic [31:0] rdata
);
  localparam int N = 8;

  logic [31:0]        a_mem  [2*N];         // A, four elements per word
  logic [31:0]        b_mem  [2*N];         // B, the same
  logic signed [31:0] c_mem  [N][N];        // C, one element per word
  logic [8:0]         word;                 // word offset on the bus
  logic               access, wr;
  logic               v1 = 1'b0, v2 = 1'b0, v3 = 1'b0;   // stage valid
  logic               first1, last1, first2, last2, last3;
  logic [2:0]         i1, i2, i3;           // the row each stage works on

  assign word   = addr[10:2];
  assign access = valid && !ready;
  assign wr     = access && (|wstrb);

  // ------------------------------------------------ control
  logic       busy = 1'b0, issue = 1'b0;
  logic [2:0] i = '0, k = '0;               // row of C, step of the sum

  always_ff @(posedge clk) begin
    if (wr && word == 9'h060 && wdata[0] && !busy) begin
      busy <= 1'b1; issue <= 1'b1; i <= '0; k <= '0;
    end else if (issue) begin
      k <= k + 3'd1;
      if (k == 3'd7) begin
        i <= i + 3'd1;
        if (i == 3'd7) issue <= 1'b0;       // the last step is issued
      end
    end
    if (v3 && last3 && i3 == 3'd7) busy <= 1'b0;   // the last row is in C
    if (rst) begin busy <= 1'b0; issue <= 1'b0; end
  end

  // ------------------------------------------------ stage 1: read A and B
  logic [31:0] a_word, b_lo, b_hi;
  logic [1:0]  kb1;
  always_ff @(posedge clk) begin
    a_word <= a_mem[{i, k[2]}];             // the word with A[i][k]
    b_lo   <= b_mem[{k, 1'b0}];             // B[k][0..3]
    b_hi   <= b_mem[{k, 1'b1}];             // B[k][4..7]
    v1     <= issue;
    kb1    <= k[1:0];
    first1 <= k == 3'd0;
    last1  <= k == 3'd7;
    i1     <= i;
  end

  // ------------------------------------------------ stage 2: multiply
  logic signed [7:0]  a_e;
  logic signed [7:0]  b_e   [N];
  logic signed [15:0] prod  [N];
  assign a_e = a_word[8*kb1 +: 8];
  always_comb
    for (int j = 0; j < N; j++)
      b_e[j] = (j < 4) ? b_lo[8*j +: 8] : b_hi[8*(j-4) +: 8];

  always_ff @(posedge clk) begin
    for (int j = 0; j < N; j++) prod[j] <= a_e * b_e[j];
    v2 <= v1; first2 <= first1; last2 <= last1; i2 <= i1;
  end

  // ------------------------------------------------ stage 3: accumulate
  logic signed [31:0] acc [N];
  logic signed [31:0] sum [N];
  always_comb
    for (int j = 0; j < N; j++)
      sum[j] = (first2 ? 32'sd0 : acc[j]) + 32'(prod[j]);

  always_ff @(posedge clk) begin
    v3 <= v2; last3 <= last2; i3 <= i2;
    if (v2) begin
      for (int j = 0; j < N; j++) acc[j] <= sum[j];
      if (last2)
        for (int j = 0; j < N; j++) c_mem[i2][j] <= sum[j];
    end
  end

  // ------------------------------------------------ the bus
  always_ff @(posedge clk) begin
    ready <= !rst && access;
    if (wr && word < 9'h010) a_mem[word[3:0]] <= wdata;
    if (wr && word >= 9'h010 && word < 9'h020) b_mem[word[3:0]] <= wdata;
    if (word >= 9'h020 && word < 9'h060)
      rdata <= c_mem[3'((word - 9'h020) >> 3)][word[2:0]];
    else
      rdata <= {31'b0, busy};
  end
endmodule
