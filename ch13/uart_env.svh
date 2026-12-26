// uart_env.svh - builds the components, connects them and runs them.
//
//   generator -> driver -> rx line -> DESIGN -> tx line
//                  |          |                    |
//               coverage   in_mon -> scoreboard <- out_mon
class uart_env;
  virtual uart_if  vif;
  uart_generator   gen;
  uart_driver      drv;
  uart_monitor     in_mon, out_mon;
  uart_scoreboard  sb;
  uart_coverage    cov;
  int unsigned     n_frame_err = 0;  // pulses seen on frame_err

  function new(virtual uart_if vif, realtime bit_t);
    mailbox #(uart_item) gen2drv = new(1);
    this.vif = vif;
    gen     = new();
    drv     = new(vif, bit_t);
    in_mon  = new(vif, bit_t, 1'b0);
    out_mon = new(vif, bit_t, 1'b1);
    sb      = new();
    cov     = new();
    gen.out = gen2drv;
    drv.in  = gen2drv;
    drv.driven.connect(cov.in);
    in_mon.seen.connect(sb.expected);
    out_mon.seen.connect(sb.actual);
  endfunction

  task run();
    fork
      drv.run();
      in_mon.run();
      out_mon.run();
      sb.run();
      cov.run();
      forever begin
        @(posedge vif.clk);
        if (vif.frame_err) n_frame_err++;
      end
    join_none
    gen.run();
    wait (drv.n_driven == gen.n);        // the last frame is on the line
    #(drv.bit_t * 40);                   // let the echo finish
  endtask

  // returns the number of problems found
  function int unsigned report(string name);
    int unsigned errors = sb.n_mismatch;
    if (sb.exp_q.size() != 0) begin
      $display("ERROR: %0d frames were never echoed", sb.exp_q.size());
      errors += sb.exp_q.size();
    end
    if (n_frame_err != sb.n_bad_in) begin
      $display("ERROR: %0d bad frames sent, %0d frame errors seen",
               sb.n_bad_in, n_frame_err);
      errors++;
    end
    if (in_mon.n_seen != drv.n_driven) begin
      $display("ERROR: drove %0d frames, the monitor saw %0d",
               drv.n_driven, in_mon.n_seen);
      errors++;
    end
    $display("%s: %0d frames, %0d echoed, %0d bad, coverage %0.1f%%",
             name, drv.n_driven, sb.n_match, sb.n_bad_in,
             cov.cg.get_coverage());
    return errors;
  endfunction
endclass
