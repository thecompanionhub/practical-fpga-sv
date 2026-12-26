// debug_top.sv - Project 16: the design under test with the logic
// analyzer attached. The probes are 16 bits: the button as it arrives,
// the synchronized button, the press pulse and the count.
module debug_top #(
  parameter int unsigned CLK_HZ = 100_000_000,
  parameter int unsigned BAUD   = 115_200
) (
  input  logic       clk,
  input  logic       rst,
  input  logic       btn,
  input  logic       rx,
  output logic       tx,
  output logic [7:0] led
);
  logic       btn_s, press, btn_raw;
  logic [7:0] count;

  press_counter u_dut (.clk(clk), .rst(rst), .btn(btn), .count(count),
                       .btn_s(btn_s), .press(press));
  assign led = count;

  // the raw pin is synchronized separately for the analyzer, so that
  // the analyzer never sees a metastable value
  sync_2ff u_sync_raw (.clk(clk), .async_in(btn), .sync_out(btn_raw));

  uart_la #(.CLK_HZ(CLK_HZ), .BAUD(BAUD), .W(16), .AW(10)) u_la (
    .clk(clk), .rst(rst), .rx(rx), .tx(tx),
    .probes({count, 5'd0, press, btn_s, btn_raw}));
endmodule
