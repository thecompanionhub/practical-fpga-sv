// alu.sv - Project 3: an 8-bit ALU. Purely combinational, synthesizable.
module alu
  import alu_pkg::*;
(
  input  logic [7:0] a,
  input  logic [7:0] b,
  input  op_e        op,
  output logic [7:0] y,
  output flags_t     flags
);
  logic [8:0] wide;   // one extra bit to catch carry and borrow

  always_comb begin
    wide      = '0;
    flags.ovf = 1'b0;

    unique case (op)
      OP_ADD: begin
        wide      = {1'b0, a} + {1'b0, b};
        flags.ovf = (a[7] == b[7]) && (wide[7] != a[7]);
      end
      OP_SUB: begin
        wide      = {1'b0, a} - {1'b0, b};
        flags.ovf = (a[7] != b[7]) && (wide[7] != a[7]);
      end
      OP_AND: wide[7:0] = a & b;
      OP_OR:  wide[7:0] = a | b;
      OP_XOR: wide[7:0] = a ^ b;
      OP_SHL: wide[7:0] = a << b[2:0];
      OP_SHR: wide[7:0] = a >> b[2:0];
      OP_SLT: wide[7:0] = {7'd0, $signed(a) < $signed(b)};
    endcase

    y           = wide[7:0];
    flags.carry = wide[8];
    flags.zero  = (y == 8'd0);
    flags.neg   = y[7];
  end
endmodule
