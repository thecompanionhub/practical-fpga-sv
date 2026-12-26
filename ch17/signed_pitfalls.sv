// signed_pitfalls.sv - Chapter 17: five ways signed arithmetic goes wrong
// in SystemVerilog, and the fix for each. Run it: every line prints what
// the expression gives, and what you probably wanted.
module signed_pitfalls;
  logic signed [7:0]  a = -8'sd3;        // 0xFD
  logic        [7:0]  u = 8'd2;          // unsigned
  logic signed [15:0] w;
  logic signed [7:0]  n = -8'sd128;      // the most negative 8-bit value
  logic signed [8:0]  neg9;

  initial begin
    // 1. one unsigned operand makes the whole expression unsigned
    w = a * u;
    $display("1. a * u           = %0d   (wanted -6)", w);
    w = a * $signed({1'b0, u});
    $display("   with $signed    = %0d", w);

    // 2. a part-select or concatenation is unsigned, even of a signed
    //    variable, so it is zero-extended
    w = a[7:0];
    $display("2. a[7:0]          = %0d   (wanted -3)", w);
    w = $signed(a[7:0]);
    $display("   with $signed    = %0d", w);

    // 3. >> is a logical shift; >>> keeps the sign, but only for a
    //    signed operand
    w = 16'(a) >> 1;
    $display("3. a >> 1          = %0d   (wanted -2)", w);
    w = 16'(a) >>> 1;
    $display("   a >>> 1         = %0d   (rounds towards minus infinity)",
             w);

    // 4. the width comes from the context. In an assignment the
    //    product is worked out at 16 bits; inside a concatenation each
    //    part keeps its own width, so the product is cut to 8 bits
    w = a * 8'sd100;
    $display("4. a * 100         = %0d", w);
    w = {a * 8'sd100};
    $display("   {a * 100}       = %0d   (wanted -300)", w);

    // 5. negating the most negative value gives itself back
    w = 16'(8'(-n));
    $display("5. -(-128), 8 bits = %0d   (wanted 128)", w);
    neg9 = -9'(n);
    $display("   in 9 bits       = %0d", neg9);
    $finish;
  end
endmodule
