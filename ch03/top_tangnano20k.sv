// top_tangnano20k.sv - Project 3 on the Tang Nano 20K: ALU self-test.
//   LED0 blinks while the test runs, then: LED1 on = pass, LED2 on = fail.
module top_tangnano20k (
  input  logic       clk,     // 27 MHz
  output logic [5:0] led_n    // active low
);
  logic done, pass;
  alu_selftest u_test (.clk(clk), .done(done), .pass(pass));

  logic [23:0] slow = '0;     // about 1.6 Hz on bit 23 at 27 MHz
  always_ff @(posedge clk) slow <= slow + 1'b1;

  logic [5:0] led;
  assign led   = {3'b000, done && !pass, pass, done ? 1'b0 : slow[23]};
  assign led_n = ~led;
endmodule
