// top_basys3.sv - Project 1 top level for the Digilent Basys 3 (100 MHz).
module top_basys3 (
  input  logic        clk,   // 100 MHz oscillator, pin W5
  output logic [15:0] led    // LD0..LD15, active high
);
  blinky #(.CLK_HZ(100_000_000), .BLINK_HZ(1)) u_blink (
    .clk (clk),
    .led (led[0])
  );
  assign led[15:1] = '0;
endmodule
