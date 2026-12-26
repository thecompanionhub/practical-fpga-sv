// detect11_moore.sv - "two 1s in a row" detector, Moore style.
module detect11_moore (
  input  logic clk, rst, din,
  output logic hit             // depends on the state only
);
  typedef enum logic [1:0] {ZERO, ONE, TWO} state_e;
  state_e state, next;

  always_ff @(posedge clk)
    if (rst) state <= ZERO;
    else     state <= next;

  always_comb begin
    unique case (state)
      ZERO:    next = din ? ONE : ZERO;
      ONE:     next = din ? TWO : ZERO;
      TWO:     next = din ? TWO : ZERO;
      default: next = ZERO;
    endcase
  end

  assign hit = (state == TWO);   // one clock after the second 1
endmodule
