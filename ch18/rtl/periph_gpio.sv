// periph_gpio.sv - Project 18: LEDs, buttons, and an exit register.
//   +0 LED    read/write, one bit per LED
//   +4 BTN    read: the buttons, synchronized in the top level
//   +8 EXIT   write: the firmware's result. A simulation testbench stops
//             on this write; on the board the value is kept, unused.
module periph_gpio (
  input  logic        clk,
  input  logic        rst,
  input  logic        valid,
  /* verilator lint_off UNUSEDSIGNAL */   // each uses only the bits it needs
  input  logic [31:0] addr,
  input  logic [31:0] wdata,
  input  logic [3:0]  wstrb,
  /* verilator lint_on UNUSEDSIGNAL */
  output logic        ready,
  output logic [31:0] rdata,
  input  logic [3:0]  btn,
  output logic [7:0]  led,
  output logic        exit_valid,
  output logic [31:0] exit_code
);
  always_ff @(posedge clk) begin
    ready      <= !rst && valid && !ready;
    exit_valid <= 1'b0;
    if (valid && !ready && wstrb[0]) begin
      if (addr[3:2] == 2'd0) led <= wdata[7:0];
      if (addr[3:2] == 2'd2) begin
        exit_code  <= wdata;
        exit_valid <= 1'b1;
      end
    end
    unique case (addr[3:2])
      2'd0:    rdata <= {24'b0, led};
      2'd1:    rdata <= {28'b0, btn};
      default: rdata <= exit_code;
    endcase
    if (rst) led <= '0;
  end
endmodule
