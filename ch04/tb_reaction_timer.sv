// tb_reaction_timer.sv - Project 4: directed tests plus state coverage.
`timescale 1ns/1ps
module tb_reaction_timer;
  // Small numbers so a "second" takes microseconds of simulated time.
  localparam int unsigned TICKS_PER_MS = 10;
  localparam int unsigned MIN_WAIT_MS  = 20;
  localparam int unsigned RAND_MASK    = 15;

  logic clk = 1'b0, rst = 1'b1, press = 1'b0;
  logic go_light, early;
  logic [15:0] time_bcd;
  logic [2:0]  state;

  always #5 clk = ~clk;

  reaction_timer #(.TICKS_PER_MS(TICKS_PER_MS), .MIN_WAIT_MS(MIN_WAIT_MS),
                   .RAND_MASK(RAND_MASK)) dut (
    .clk(clk), .rst(rst), .press(press), .go_light(go_light), .early(early),
    .time_bcd(time_bcd), .state_out(state));

  int unsigned n_errors = 0;

  // ---- state and transition coverage, counted by hand ----
  // ---- (Chapter 12 replaces this with covergroups)      ----
  int unsigned state_hits [5];
  int unsigned arc_hits   [5][5];
  logic [2:0]  prev_state = 3'd0;
  always @(posedge clk) begin
    if (!rst) begin
      state_hits[state]++;
      if (state != prev_state) arc_hits[prev_state][state]++;
    end
    prev_state <= state;
  end

  // ---- helpers ----
  task automatic push();       // one-clock press pulse, like debounce's
    @(negedge clk) press = 1'b1;
    @(negedge clk) press = 1'b0;
  endtask

  task automatic expect_state(input logic [2:0] exp, input string what);
    if (state !== exp) begin
      n_errors++;
      $display("ERROR %s: state=%0d, expected %0d at %0t",
               what, state, exp, $time);
    end
  endtask

  task automatic wait_ms(input int unsigned ms);
    repeat (ms * TICKS_PER_MS) @(posedge clk);
  endtask

  // Convert the four BCD digits to an integer number of milliseconds.
  function automatic int unsigned bcd_to_int(input logic [15:0] b);
    return int'(b[15:12]) * 1000 + int'(b[11:8]) * 100
         + int'(b[7:4]) * 10 + int'(b[3:0]);
  endfunction

  initial begin
    repeat (3) @(posedge clk);
    rst = 1'b0;
    @(posedge clk);
    expect_state(3'd0, "after reset");

    // Test 1: a normal round, reacting 37 ms after the light
    push();                                      // arm
    @(posedge clk) expect_state(3'd1, "armed");
    wait (go_light);
    wait_ms(37);
    push();
    @(posedge clk) expect_state(3'd3, "result shown");
    if (bcd_to_int(time_bcd) < 36 || bcd_to_int(time_bcd) > 38) begin
      n_errors++;
      $display("ERROR time: got %0d ms, expected about 37",
               bcd_to_int(time_bcd));
    end
    else $display("Test 1: measured %0d ms", bcd_to_int(time_bcd));

    // Test 2: pressing during the wait is a foul
    push();                                      // from SHOW: new round
    @(posedge clk) expect_state(3'd1, "new round");
    wait_ms(5);
    push();
    @(posedge clk) expect_state(3'd4, "early press");
    if (!early) begin n_errors++; $display("ERROR: early flag not set"); end
    push();
    @(posedge clk) expect_state(3'd0, "back to idle");

    // Test 3: no press at all saturates at 9999 and shows the result
    push();
    wait (go_light);
    wait_ms(10_000);
    @(posedge clk) expect_state(3'd3, "timeout");
    if (time_bcd !== 16'h9999) begin
      n_errors++; $display("ERROR timeout: time=%h", time_bcd);
    end

    // Test 4: reset in the middle of a round
    push();
    wait_ms(2);
    @(negedge clk) rst = 1'b1;
    @(negedge clk) rst = 1'b0;
    @(posedge clk) expect_state(3'd0, "reset mid-round");

    // ---- coverage report ----
    for (int s = 0; s < 5; s++)
      if (state_hits[s] == 0)
        $display("COVERAGE HOLE: state %0d never visited", s);
    if (arc_hits[1][2] == 0 || arc_hits[1][4] == 0 || arc_hits[2][3] == 0 ||
        arc_hits[3][1] == 0 || arc_hits[4][0] == 0 || arc_hits[0][1] == 0)
      $display("COVERAGE HOLE: a transition was never taken");
    else
      $display("All 5 states and 6 transitions covered");

    if (n_errors == 0) $display("TEST PASSED");
    else               $display("TEST FAILED: %0d errors", n_errors);
    $finish;
  end
endmodule
