// top_tangnano20k.sv - Project 1 top level for the Sipeed Tang Nano 20K.
module top_tangnano20k (
  input  logic       clk,   // 27 MHz crystal oscillator
  output logic [5:0] led_n  // six user LEDs, active low
);
  logic blink;

  blinky #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u_blink (
    .clk (clk),
    .led (blink)
  );
  // A 0 lights an LED on this board, so invert. LEDs 1..5 stay off.
  assign led_n = {5'b11111, ~blink};
endmodule
