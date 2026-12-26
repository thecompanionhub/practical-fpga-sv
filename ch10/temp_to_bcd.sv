// temp_to_bcd.sv - ADT7420 reading (13-bit mode) to four decimal digits:
// hundreds, tens, units and tenths of a degree C. Below 0 shows 000.0.
module temp_to_bcd (
  /* verilator lint_off UNUSEDSIGNAL */
  input  logic [15:0] temp_raw,     // bits 2:0 are flags, not used here
  /* verilator lint_on UNUSEDSIGNAL */
  output logic [15:0] bcd           // {hundreds, tens, units, tenths}
);
  logic signed [12:0] t16;          // degrees C x 16
  logic        [14:0] tenths;       // degrees C x 10, rounded
  assign t16    = temp_raw[15:3];
  assign tenths = t16[12] ? '0 : (15'(t16) * 15'd10 + 15'd8) >> 4;

  // double dabble: shift the binary value in from the right; before each
  // shift, add 3 to any decimal digit that is 5 or more
  always_comb begin
    logic [15:0] d;
    d = '0;
    for (int i = 14; i >= 0; i--) begin
      for (int k = 0; k < 4; k++)
        if (d[4*k +: 4] >= 4'd5) d[4*k +: 4] = d[4*k +: 4] + 4'd3;
      d = {d[14:0], tenths[i]};
    end
    bcd = d;
  end
endmodule
