// uart_if.sv - Project 13: the signals between the testbench and the
// UART echo design, gathered into one interface. Classes reach it
// through a virtual interface handle. The modports say who drives what.
interface uart_if (input logic clk);
  logic rst;
  logic rx;              // into the design: driven by the testbench
  logic tx;              // out of the design: watched by the testbench
  logic frame_err;       // pulses when the design sees a bad stop bit

  modport dut (input clk, rst, rx, output tx, frame_err);
  modport tb  (input clk, tx, frame_err, output rst, rx);
endinterface
