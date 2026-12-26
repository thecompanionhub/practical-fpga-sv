// uart_props.sv - Project 12: properties for uart_tx and uart_rx.
// Bound into each design by uart_bind.sv. Time in a UART is counted in
// ticks of tick16, so the properties count ticks with goto repetition
// (tick16[->n] means "until the n-th tick, however many clocks apart").
module uart_tx_props (
  input logic       clk,
  input logic       rst,
  input logic       tick16,
  input logic [7:0] data,
  input logic       valid,
  input logic       ready,
  input logic       tx
);
  default clocking cb @(posedge clk); endclocking
  default disable iff (rst);

  // the line is high whenever the transmitter is idle
  a_idle_high: assert property (ready |-> tx)
    else $error("tx is low while idle");

  // a frame is 10 bits of 16 ticks: ready stays low for all 160 ticks,
  // then comes back on the next clock
  a_frame_len: assert property (valid && ready |=>
                                (!ready throughout tick16[->160]) ##1 ready)
    else $error("frame was not 160 ticks long");

  // the start bit: the line goes low on the second clock and stays low
  // until the 16th tick
  a_start: assert property (valid && ready |=> ##1
                            (!tx throughout tick16[->16]))
    else $error("bad start bit");

  // each data bit carries the byte that was accepted, LSB first. The
  // checker keeps its own copy of that byte. (The standard also allows
  // a local variable in the property for this; Verilator 5.054 does not
  // support one across ##, so a register does the same job.)
  logic [7:0] taken;
  always_ff @(posedge clk) if (valid && ready) taken <= data;

  // Each bit is checked in its middle, 8 ticks in, as a receiver would.
  for (genvar i = 0; i < 8; i++) begin : g_bit
    localparam int unsigned N = 16 * (i + 1) + 8;   // middle of bit i
    a_bit: assert property (valid && ready |=> tick16[->N] ##0
                            tx == taken[i])
      else $error("data bit %0d is wrong", i);
  end

  // the stop bit is high in its middle
  a_stop: assert property (valid && ready |=> tick16[->152] ##0 tx)
    else $error("bad stop bit");

  c_back_to_back: cover property (ready && !valid ##1 valid && ready
                                  ##1 !ready [*1:$] ##1 ready && valid);
endmodule

module uart_rx_props (
  input logic       clk,
  input logic       rst,
  input logic [7:0] data,
  input logic       valid,
  input logic       frame_err
);
  default clocking cb @(posedge clk); endclocking
  default disable iff (rst);

  // valid and frame_err are one-clock pulses, never both at once
  a_valid_pulse: assert property (valid |=> !valid);
  a_err_pulse:   assert property (frame_err |=> !frame_err);
  a_exclusive:   assert property (!(valid && frame_err));
  a_data_known:  assert property (valid |-> !$isunknown(data));

  c_frame_err: cover property (frame_err);
  c_recover:   cover property (frame_err ##[1:$] valid);
endmodule
