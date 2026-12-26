// reaction_timer.sv - Project 4: the game's state machine and timers.
// Press once to arm. After a random wait the GO light comes on; press as
// fast as you can. The time in milliseconds is shown until the next press.
module reaction_timer #(
  parameter int unsigned TICKS_PER_MS = 100_000,  // clock cycles per ms
  parameter int unsigned MIN_WAIT_MS  = 1000,     // shortest random wait
  parameter int unsigned RAND_MASK    = 2047      // adds 0..2047 ms
) (
  input  logic        clk,
  input  logic        rst,        // synchronous, active high
  input  logic        press,      // one-clock pulse from debounce
  output logic        go_light,   // the "press now" LED
  output logic        early,      // pressed before the light: foul
  output logic [15:0] time_bcd,   // reaction time, four BCD digits
  output logic [2:0]  state_out   // for LEDs and for the testbench
);
  typedef enum logic [2:0] {
    S_IDLE  = 3'd0,   // waiting for the player to arm the game
    S_WAIT  = 3'd1,   // random delay running, light off
    S_GO    = 3'd2,   // light on, counting milliseconds
    S_SHOW  = 3'd3,   // showing the result
    S_EARLY = 3'd4    // pressed during the wait
  } state_e;

  state_e state = S_IDLE, next;

  // ---- 1 ms tick: a clock enable, not a divided clock ----
  localparam int unsigned TW = $clog2(TICKS_PER_MS);
  logic [TW-1:0] tick_count = '0;
  logic          ms_tick;
  always_ff @(posedge clk) begin
    if (tick_count == TW'(TICKS_PER_MS - 1)) tick_count <= '0;
    else tick_count <= tick_count + 1'b1;
  end
  assign ms_tick = (tick_count == TW'(TICKS_PER_MS - 1));

  // ---- random wait length, taken from a free-running LFSR ----
  logic [15:0] rnd;
  lfsr16 u_lfsr (.clk(clk), .step(1'b1), .value(rnd));

  logic [15:0] wait_left = '0;
  logic        wait_done;
  assign wait_done = (wait_left == 16'd0);

  // ---- millisecond counter in BCD ----
  logic bcd_clear, bcd_max;
  bcd_counter u_bcd (.clk(clk), .clear(bcd_clear),
                     .inc(ms_tick && state == S_GO),
                     .bcd(time_bcd), .at_max(bcd_max));

  // ---- next-state logic (combinational) ----
  always_comb begin
    next = state;                       // default: stay put
    unique case (state)
      S_IDLE:  if (press)          next = S_WAIT;
      S_WAIT:  if (press)          next = S_EARLY;
               else if (wait_done) next = S_GO;
      S_GO:    if (press || bcd_max) next = S_SHOW;
      S_SHOW:  if (press)          next = S_WAIT;
      S_EARLY: if (press)          next = S_IDLE;
      default:                     next = S_IDLE;
    endcase
  end

  // ---- state register and the actions on each transition ----
  always_ff @(posedge clk) begin
    if (rst) begin
      state     <= S_IDLE;
      wait_left <= '0;
    end else begin
      state <= next;
      if (next == S_WAIT && state != S_WAIT)
        wait_left <= 16'(MIN_WAIT_MS) + (rnd & 16'(RAND_MASK));
      else if (state == S_WAIT && ms_tick && !wait_done)
        wait_left <= wait_left - 16'd1;
    end
  end

  assign bcd_clear = rst || (state == S_WAIT);   // start each try from 0000

  // ---- Moore outputs: depend only on the state ----
  assign go_light  = (state == S_GO);
  assign early     = (state == S_EARLY);
  assign state_out = state;
endmodule
