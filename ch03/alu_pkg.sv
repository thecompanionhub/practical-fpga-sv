// alu_pkg.sv - operation codes and flag layout for the Project 3 ALU.
package alu_pkg;
  typedef enum logic [2:0] {
    OP_ADD = 3'd0,  // y = a + b
    OP_SUB = 3'd1,  // y = a - b
    OP_AND = 3'd2,  // y = a & b
    OP_OR  = 3'd3,  // y = a | b
    OP_XOR = 3'd4,  // y = a ^ b
    OP_SHL = 3'd5,  // y = a << b[2:0]
    OP_SHR = 3'd6,  // y = a >> b[2:0]  (logical)
    OP_SLT = 3'd7   // y = 1 if signed(a) < signed(b), else 0
  } op_e;

  typedef struct packed {
    logic zero;   // y == 0
    logic carry;  // carry out of ADD, borrow out of SUB, else 0
    logic neg;    // y[7]
    logic ovf;    // signed overflow on ADD or SUB, else 0
  } flags_t;      // as a hex digit: {Z, C, N, V}
endpackage
