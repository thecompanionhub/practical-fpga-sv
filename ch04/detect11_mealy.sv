// detect11_mealy.sv - "two 1s in a row" detector, Mealy style.
module detect11_mealy (
  input  logic clk, rst, din,
  output logic hit             // depends on the state and the input
);
  typedef enum logic {ZERO, ONE} state_e;
  state_e state;

  always_ff @(posedge clk)
    if (rst) state <= ZERO;
    else     state <= din ? ONE : ZERO;

  assign hit = (state == ONE) && din;   // in the same clock as the second 1
endmodule
