// tb_tmds.sv - check the TMDS encoder with an independent decoder:
// every word must decode back to its data, and the line must stay DC
// balanced. Also checks the four control words.
`timescale 1ns/1ps
module tb_tmds;
  logic clk = 1'b0, rst = 1'b1;
  always #5 clk = ~clk;

  logic       de = 1'b0;
  logic [7:0] d = '0;
  logic [1:0] c = '0;
  logic [9:0] q;
  tmds_encoder dut (.*);

  // the receiver's side, written straight from the DVI specification
  function automatic logic [7:0] decode(input logic [9:0] w);
    logic [7:0] m, o;
    m = w[9] ? ~w[7:0] : w[7:0];
    o[0] = m[0];
    for (int i = 1; i < 8; i++)
      o[i] = w[8] ? (m[i] ^ m[i-1]) : !(m[i] ^ m[i-1]);
    return o;
  endfunction

  int unsigned errors = 0, words = 0;
  int          balance = 0, worst = 0;          // ones minus zeros sent
  logic [7:0]  sent_q [$];
  logic        de_d = 1'b0;
  logic [1:0]  c_d = '0;
  logic [7:0]  want;
  logic [9:0]  ctl [4];
  initial begin                     // the four control words, c = 0..3
    ctl[0] = 10'b1101010100; ctl[1] = 10'b0010101011;
    ctl[2] = 10'b0101010100; ctl[3] = 10'b1010101011;
  end
  always @(posedge clk) if (!rst) begin
    // q is the encoding of the inputs from one clock earlier
    if (de_d) begin
      want = sent_q.pop_front();
      if (decode(q) !== want) begin
        errors++;
        if (errors < 5) $display("ERROR: %h -> %b -> %h", want, q,
                                 decode(q));
      end
      for (int i = 0; i < 10; i++) balance += q[i] ? 1 : -1;
      if (balance > worst)  worst = balance;
      if (-balance > worst) worst = -balance;
      words++;
    end else begin
      if (q !== ctl[c_d]) begin
        errors++; $display("ERROR: control %b sent as %b", c_d, q);
      end
      balance = 0;                    // control words reset the count
    end
    de_d <= de;
    c_d  <= c;
  end

  initial begin
    repeat (2) @(negedge clk);
    rst = 1'b0;
    // control words, then lines of data: all values, then random ones
    for (int k = 0; k < 4; k++) begin @(negedge clk); de = 0; c = 2'(k); end
    @(negedge clk);
    for (int line = 0; line < 200; line++) begin
      for (int i = 0; i < 640; i++) begin
        de = 1'b1;
        d  = (line == 0) ? 8'(i) : (line < 100) ? 8'($urandom)
           : 8'(((line * 37) + i / 64) * 29);  // long runs of one value
        sent_q.push_back(d);
        @(negedge clk);
      end
      de = 1'b0; c = 2'($urandom);
      repeat (16) @(negedge clk);
    end
    repeat (3) @(negedge clk);
    $display("%0d words checked, worst DC imbalance %0d bits", words,
             worst);
    if (worst > 20) begin
      errors++; $display("ERROR: the line is not DC balanced");
    end
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
