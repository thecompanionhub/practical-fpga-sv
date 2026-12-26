// press_counter_fixed.sv - Project 16, after the fix: the synchronized
// button goes through the debouncer from Chapter 4 before it is counted.
module press_counter #(
  parameter int unsigned STABLE_CYCLES = 1_000_000  // 10 ms at 100 MHz
) (
  input  logic       clk,
  input  logic       rst,
  input  logic       btn,
  output logic [7:0] count,
  output logic       btn_s,
  output logic       press
);
  sync_2ff u_sync (.clk(clk), .async_in(btn), .sync_out(btn_s));
  debounce #(.STABLE_CYCLES(STABLE_CYCLES)) u_deb (
    .clk(clk), .btn_sync(btn_s), .level(), .pressed(press));

  always_ff @(posedge clk)
    if (rst)        count <= '0;
    else if (press) count <= count + 1'b1;
endmodule
