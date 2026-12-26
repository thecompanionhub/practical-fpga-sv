// periph_timer.sv - Project 18: a 64-bit count of clock cycles, for
// measuring how long firmware takes.
//   +0 COUNT_LO   +4 COUNT_HI    (read the high word, the low word, then
//                                 the high word again; see the firmware)
module periph_timer (
  input  logic        clk,
  input  logic        rst,
  input  logic        valid,
  /* verilator lint_off UNUSEDSIGNAL */   // each uses only the bits it needs
  input  logic [31:0] addr,
  /* verilator lint_on UNUSEDSIGNAL */
  output logic        ready,
  output logic [31:0] rdata
);
  logic [63:0] count = '0;
  always_ff @(posedge clk) begin
    count <= rst ? '0 : count + 64'd1;
    ready <= !rst && valid && !ready;
    rdata <= addr[2] ? count[63:32] : count[31:0];
  end
endmodule
