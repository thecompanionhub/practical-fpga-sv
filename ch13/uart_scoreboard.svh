// uart_scoreboard.svh - the design echoes every good frame and drops
// every bad one. Frames seen going in are the expected values; frames
// coming out must match them, in order.
class uart_scoreboard;
  mailbox #(uart_item) expected = new();
  mailbox #(uart_item) actual   = new();
  uart_item            exp_q [$];
  int unsigned         n_match = 0, n_mismatch = 0, n_bad_in = 0;

  task run();
    fork
      forever begin : collect
        uart_item e;
        expected.get(e);
        if (e.bad_stop) n_bad_in++;      // the design must drop it
        else            exp_q.push_back(e);
      end
      forever begin : check
        uart_item a, e;
        actual.get(a);
        if (exp_q.size() == 0) begin
          n_mismatch++;
          $error("scoreboard: unexpected %s", a.convert2string());
        end else begin
          e = exp_q.pop_front();
          if (a.data === e.data && !a.bad_stop) n_match++;
          else begin
            n_mismatch++;
            $error("scoreboard: got %02h, expected %02h",
                   a.data, e.data);
          end
        end
      end
    join_none
  endtask
endclass
