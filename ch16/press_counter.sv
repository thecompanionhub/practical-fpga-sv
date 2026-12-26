// press_counter.sv - Project 16: counts button presses and shows the count
// on the LEDs. It passes its simulation test, and on the board it counts
// some presses twice or more. Find out why before you read Section 16.5.
module press_counter (
  input  logic       clk,
  input  logic       rst,
  input  logic       btn,          // straight from the pin
  output logic [7:0] count,
  output logic       btn_s,        // for the logic analyzer
  output logic       press         // for the logic analyzer
);
  logic btn_prev = 1'b0;

  sync_2ff u_sync (.clk(clk), .async_in(btn), .sync_out(btn_s));

  always_ff @(posedge clk) begin
    btn_prev <= btn_s;
    if (rst) count <= '0;
    else if (press) count <= count + 1'b1;
  end

  assign press = btn_s && !btn_prev;   // a rising edge of the button
endmodule
